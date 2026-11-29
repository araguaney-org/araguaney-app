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

  void _report(BuildContext context, WidgetRef ref, TeamOutcome outcome) {
    switch (outcome) {
      case TeamChanged(:final notice):
        final text = switch (notice) {
          TeamNotice.invited => context.l10n.invitationSent,
          TeamNotice.accessResent => context.l10n.accessResent,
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
            itemBuilder: (context, index) => _Person(
              person: value[index],
              onReinvite: canManage
                  ? () => _reinvite(context, ref, value[index])
                  : null,
            ),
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
  const _Person({required this.person, this.onReinvite});

  final UserOut person;
  final VoidCallback? onReinvite;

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
    // Resending the access is not offered on a deactivated account: the server
    // refuses it, and activating it is desk work.
    trailing: onReinvite != null && person.isActive
        ? IconButton(
            tooltip: context.l10n.resendAccessAction,
            icon: const Icon(Icons.mail_outline),
            onPressed: onReinvite,
          )
        : null,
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
