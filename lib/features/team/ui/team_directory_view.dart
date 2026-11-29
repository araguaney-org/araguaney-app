import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_error_mapper.dart';
import '../../../core/api/generated/models/user_out.dart';
import '../../../core/auth/auth_providers.dart';
import '../../../core/center/center_providers.dart';
import '../../../core/i18n/l10n_extension.dart';
import '../../center_invites/data/center_invites_providers.dart';
import '../../center_invites/ui/center_invites_view.dart';
import '../data/team_providers.dart';
import '../data/team_repository.dart';
import 'campaign_members_view.dart';
import 'invite_person_sheet.dart';

/// The centre's team.
///
/// Anybody who belongs to the centre reads it — knowing who you work with is
/// not a privilege — and only coordination adds people or resends an access.
/// The server requires that role and goes on deciding; here all that is avoided
/// is offering a button that will answer 403.
class TeamDirectoryView extends ConsumerWidget {
  const TeamDirectoryView({super.key});

  static Route<void> route() =>
      MaterialPageRoute<void>(builder: (_) => const TeamDirectoryView());

  Future<void> _invite(BuildContext context, WidgetRef ref) async {
    final centerId = ref.read(actingCenterIdProvider);
    if (centerId == null) return;

    final draft = await InvitePersonSheet.show(context);
    if (draft == null || !context.mounted) return;

    final outcome = await ref
        .read(teamRepositoryProvider)
        .invite(
          centerId: centerId,
          email: draft.email,
          username: draft.username,
          fullName: draft.fullName,
          centerRole: draft.centerRole,
        );
    if (!context.mounted) return;

    _report(context, ref, outcome);
  }

  Future<void> _reinvite(
    BuildContext context,
    WidgetRef ref,
    UserOut person,
  ) async {
    final centerId = ref.read(actingCenterIdProvider);
    if (centerId == null) return;

    final outcome = await ref
        .read(teamRepositoryProvider)
        .reinvite(centerId: centerId, userId: person.id);
    if (!context.mounted) return;

    _report(context, ref, outcome);
  }

  Future<void> _deactivate(
    BuildContext context,
    WidgetRef ref,
    UserOut person,
  ) async {
    final centerId = ref.read(actingCenterIdProvider);
    if (centerId == null) return;
    final name = person.fullName ?? person.username;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.memberDeactivateConfirmTitle(name)),
        content: Text(context.l10n.memberDeactivateExplanation),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.memberDeactivateAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final outcome = await ref
        .read(teamRepositoryProvider)
        .deactivate(centerId: centerId, userId: person.id);
    if (!context.mounted) return;
    _report(context, ref, outcome, name: name);
  }

  Future<void> _activate(
    BuildContext context,
    WidgetRef ref,
    UserOut person,
  ) async {
    final centerId = ref.read(actingCenterIdProvider);
    if (centerId == null) return;
    final outcome = await ref
        .read(teamRepositoryProvider)
        .activate(centerId: centerId, userId: person.id);
    if (!context.mounted) return;
    _report(context, ref, outcome, name: person.fullName ?? person.username);
  }

  /// Whether this session may turn somebody's access off or on. It copies the
  /// server's rule only to avoid offering what it would refuse: coordination
  /// over volunteers, a national administration over coordination too, and
  /// never over oneself. The server still decides, including the case a list
  /// cannot see — somebody a higher rank deactivated.
  static bool _canChangeAccess(
    UserOut person, {
    required String? me,
    required bool national,
  }) =>
      person.id != me &&
      (person.centerRole == 'volunteer' ||
          (national && person.centerRole == 'coordinator'));

  void _report(
    BuildContext context,
    WidgetRef ref,
    TeamOutcome outcome, {
    String name = '',
  }) {
    switch (outcome) {
      case TeamChanged(:final notice):
        final text = switch (notice) {
          TeamNotice.invited => context.l10n.invitationSent,
          TeamNotice.accessResent => context.l10n.accessResent,
          TeamNotice.deactivated => context.l10n.memberDeactivated(name),
          TeamNotice.activated => context.l10n.memberActivated(name),
          null => null,
        };
        ref.invalidate(centerUsersProvider);
        if (text != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(text)));
        }
      case TeamRefused(:final reason):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(reason.operatorMessage(context.l10n))),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final people = ref.watch(centerUsersProvider);
    final canManage = ref.watch(isCenterCoordinatorProvider);
    final hasCenter = ref.watch(actingCenterIdProvider) != null;
    // Read only for whoever manages: the session is not needed to read a team.
    final me = canManage ? ref.watch(sessionUserIdProvider) : null;
    final national = canManage && ref.watch(isNationalAdminProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.navTeam),
        actions: [
          // Links and the people they bring belong with the team: it is where
          // a coordinator already goes to add somebody.
          if (ref.watch(canManageInvitesProvider))
            IconButton(
              tooltip: context.l10n.invitesTitle,
              icon: const Icon(Icons.qr_code_2),
              onPressed: () =>
                  Navigator.of(context).push(CenterInvitesView.route()),
            ),
          IconButton(
            tooltip: context.l10n.campaignsLabel,
            icon: const Icon(Icons.groups_outlined),
            onPressed: () =>
                Navigator.of(context).push(CampaignMembersView.route()),
          ),
        ],
      ),
      floatingActionButton: canManage && hasCenter
          ? FloatingActionButton.extended(
              onPressed: () => _invite(context, ref),
              icon: const Icon(Icons.person_add_alt),
              label: Text(context.l10n.addMemberAction),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(centerUsersProvider),
        child: switch (people) {
          AsyncData() when !hasCenter => _Message(context.l10n.teamNoCenter),
          AsyncData(:final value) when value.isEmpty => _Message(
            context.l10n.teamEmpty,
          ),
          AsyncData(:final value) => ListView.separated(
            itemCount: value.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final person = value[index];
              final changesAccess =
                  canManage &&
                  _canChangeAccess(person, me: me, national: national);
              return _Person(
                person: person,
                onReinvite: canManage
                    ? () => _reinvite(context, ref, person)
                    : null,
                onDeactivate: changesAccess && person.isActive
                    ? () => _deactivate(context, ref, person)
                    : null,
                onActivate: changesAccess && !person.isActive
                    ? () => _activate(context, ref, person)
                    : null,
              );
            },
          ),
          AsyncError(:final error) => _Message(
            ApiErrorMapper.fromAny(error).operatorMessage(context.l10n),
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}

class _Person extends StatelessWidget {
  const _Person({
    required this.person,
    this.onReinvite,
    this.onDeactivate,
    this.onActivate,
  });

  final UserOut person;
  final VoidCallback? onReinvite;
  final VoidCallback? onDeactivate;
  final VoidCallback? onActivate;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(
      person.isActive ? Icons.person_outline : Icons.person_off_outlined,
    ),
    title: Text(person.fullName ?? person.username),
    subtitle: Text(
      [
        centerRoleLabel(context.l10n, person.centerRole),
        person.username,
        if (!person.isActive) context.l10n.accountDisabledTag,
      ].join(' · '),
    ),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Resending the access is not offered on a deactivated account: the
        // server refuses it until the account is active again.
        if (onReinvite != null && person.isActive)
          IconButton(
            tooltip: context.l10n.resendAccessAction,
            icon: const Icon(Icons.mail_outline),
            onPressed: onReinvite,
          ),
        if (onDeactivate != null || onActivate != null)
          PopupMenuButton<VoidCallback>(
            tooltip: context.l10n.memberActionsTooltip,
            onSelected: (action) => action(),
            itemBuilder: (context) => [
              if (onDeactivate case final deactivate?)
                PopupMenuItem(
                  value: deactivate,
                  child: Text(context.l10n.memberDeactivateAction),
                ),
              if (onActivate case final activate?)
                PopupMenuItem(
                  value: activate,
                  child: Text(context.l10n.memberActivateAction),
                ),
            ],
          ),
      ],
    ),
  );
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => ListView(
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 64),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    ],
  );
}
