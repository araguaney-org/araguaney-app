import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_error_mapper.dart';
import '../../../core/api/generated/models/center_invite_out.dart';
import '../../../core/api/generated/models/center_join_request_out.dart';
import '../../../core/api/refusal_copy.dart';
import '../../../core/center/center_providers.dart';
import '../../../core/i18n/generated/app_localizations.dart';
import '../../../core/i18n/l10n_extension.dart';
import '../../../core/ui/relative_time.dart';
import '../../team/data/team_providers.dart';
import '../data/center_invites_providers.dart';
import '../data/center_invites_repository.dart';
import 'create_invite_sheet.dart';
import 'invite_created_view.dart';

/// How a link's state reads. The ARB descriptions carry the grammatical gender.
String inviteStatusLabel(AppLocalizations l10n, String status) =>
    switch (status) {
      'ACTIVE' => l10n.inviteStatusActive,
      'EXPIRED' => l10n.inviteStatusExpired,
      'REVOKED' => l10n.inviteStatusRevoked,
      'EXHAUSTED' => l10n.inviteStatusExhausted,
      _ => status,
    };

/// A centre's invitation links, and the people they brought.
///
/// **The requests go first.** They are what is waiting on somebody; the links
/// are the tool that produced them. A coordinator who opens this with three
/// people at the door wants to let them in, not to read a list of posters.
///
/// Only coordination of the centre reaches it — the team directory offers it
/// to nobody else — and the server checks the same on every call.
class CenterInvitesView extends ConsumerStatefulWidget {
  const CenterInvitesView({super.key});

  static Route<void> route() =>
      MaterialPageRoute<void>(builder: (_) => const CenterInvitesView());

  @override
  ConsumerState<CenterInvitesView> createState() => _CenterInvitesViewState();
}

class _CenterInvitesViewState extends ConsumerState<CenterInvitesView> {
  /// The id of the link or request being acted on, so only its row waits.
  String? _busy;

  CenterInvitesRepository get _repository =>
      ref.read(centerInvitesRepositoryProvider);

  void _refresh() {
    ref
      ..invalidate(centerInvitesProvider)
      ..invalidate(pendingJoinRequestsProvider);
  }

  Future<void> _create() async {
    final centerId = ref.read(actingCenterIdProvider);
    if (centerId == null) return;
    final draft = await CreateInviteSheet.show(context);
    if (draft == null || !mounted) return;

    final navigator = Navigator.of(context);
    final outcome = await _run(
      'new',
      () => _repository.create(centerId, draft),
    );
    if (!mounted) return;
    if (outcome case InvitesRead(:final value)) {
      ref.invalidate(centerInvitesProvider);
      await navigator.push(InviteCreatedView.route(value));
    }
  }

  Future<void> _pause(CenterInviteOut invite) async {
    final centerId = ref.read(actingCenterIdProvider);
    if (centerId == null) return;
    final l10n = context.l10n;
    final confirmed = await _confirm(
      title: l10n.invitePauseConfirmTitle,
      body: l10n.invitePauseExplanation,
      action: l10n.invitePauseAction,
    );
    if (!confirmed || !mounted) return;

    final outcome = await _run(
      invite.id,
      () => _repository.pause(centerId, invite.id),
    );
    if (!mounted) return;
    if (outcome is InvitesRead) {
      ref.invalidate(centerInvitesProvider);
      _say(l10n.invitePaused);
    }
  }

  Future<void> _reactivate(CenterInviteOut invite) async {
    final centerId = ref.read(actingCenterIdProvider);
    if (centerId == null) return;
    final l10n = context.l10n;
    final outcome = await _run(
      invite.id,
      () => _repository.reactivate(centerId, invite.id),
    );
    if (!mounted) return;
    if (outcome is InvitesRead) {
      ref.invalidate(centerInvitesProvider);
      _say(l10n.inviteReactivated);
    }
  }

  Future<void> _approve(CenterJoinRequestOut request) async {
    final centerId = ref.read(actingCenterIdProvider);
    if (centerId == null) return;
    final l10n = context.l10n;
    final outcome = await _run(
      request.id,
      () => _repository.approve(centerId, request.id),
    );
    if (!mounted) return;
    if (outcome is InvitesRead) {
      // The new account belongs to the team now.
      ref
        ..invalidate(pendingJoinRequestsProvider)
        ..invalidate(centerInvitesProvider)
        ..invalidate(centerUsersProvider);
      _say(l10n.joinRequestApproved(request.fullName));
    }
  }

  Future<void> _reject(CenterJoinRequestOut request) async {
    final centerId = ref.read(actingCenterIdProvider);
    if (centerId == null) return;
    final l10n = context.l10n;
    final confirmed = await _confirm(
      title: l10n.joinRequestRejectConfirmTitle(request.fullName),
      body: l10n.joinRequestRejectExplanation,
      action: l10n.actionReject,
    );
    if (!confirmed || !mounted) return;

    final outcome = await _run(
      request.id,
      () => _repository.reject(centerId, request.id),
    );
    if (!mounted) return;
    if (outcome is InvitesRead) {
      ref.invalidate(pendingJoinRequestsProvider);
      _say(l10n.joinRequestRejected);
    }
  }

  /// Runs one action with its row waiting, and says the refusal if there is
  /// one. Success is each caller's to word.
  Future<InvitesOutcome<T>> _run<T>(
    String id,
    Future<InvitesOutcome<T>> Function() action,
  ) async {
    setState(() => _busy = id);
    final outcome = await action();
    if (!mounted) return outcome;
    setState(() => _busy = null);
    if (outcome case InvitesRefused(:final failure)) {
      // A link or request that vanished comes back as a 404 with a code, and
      // the generic «not found» would hide that it was answered elsewhere.
      _say(
        refusalCopyFor(context.l10n, failure.code) ??
            failure.operatorMessage(context.l10n),
      );
      // What the screen shows may be what made it fail: a request answered
      // from another phone, a link paused by another coordinator.
      _refresh();
    }
    return outcome;
  }

  Future<bool> _confirm({
    required String title,
    required String body,
    required String action,
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(context.l10n.actionCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;

  void _say(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final requests = ref.watch(pendingJoinRequestsProvider);
    final invites = ref.watch(centerInvitesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.invitesTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _busy == 'new' ? null : _create,
        icon: const Icon(Icons.qr_code_2),
        label: Text(context.l10n.invitesNewAction),
      ),
      body: RefreshIndicator(
        onRefresh: () async => _refresh(),
        child: ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Text(
                context.l10n.invitesExplanation,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            _Heading(context.l10n.invitesRequestsHeading),
            ..._section(
              requests,
              empty: context.l10n.invitesNoRequests,
              row: (CenterJoinRequestOut request) => _RequestCard(
                request: request,
                busy: _busy == request.id,
                onApprove: () => _approve(request),
                onReject: () => _reject(request),
              ),
            ),
            _Heading(context.l10n.invitesLinksHeading),
            ..._section(
              invites,
              empty: context.l10n.invitesEmpty,
              row: (CenterInviteOut invite) => _InviteTile(
                invite: invite,
                busy: _busy == invite.id,
                onPause: invite.status == 'ACTIVE'
                    ? () => _pause(invite)
                    : null,
                // Offered on every deactivated link: whether a higher rank
                // deactivated it is not in the list, and the refusal says so.
                onReactivate: invite.status == 'REVOKED'
                    ? () => _reactivate(invite)
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// One section's rows. A reload keeps showing what was there — Riverpod
  /// keeps the previous value while an invalidated provider loads — instead of
  /// collapsing the list into a spinner after every decision.
  List<Widget> _section<T>(
    AsyncValue<InvitesOutcome<List<T>>> value, {
    required String empty,
    required Widget Function(T) row,
  }) => switch (value.value) {
    InvitesRead(:final value) when value.isEmpty => [_Note(empty)],
    InvitesRead(:final value) => [for (final item in value) row(item)],
    InvitesRefused(:final failure) => [
      _Note(failure.operatorMessage(context.l10n)),
    ],
    null when value.hasError => [
      _Note(ApiErrorMapper.fromAny(value.error!).operatorMessage(context.l10n)),
    ],
    null => [
      const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      ),
    ],
  };
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.request,
    required this.busy,
    required this.onApprove,
    required this.onReject,
  });

  final CenterJoinRequestOut request;
  final bool busy;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(request.fullName, style: text.titleMedium),
                ),
                Text(
                  describeAge(context.l10n, request.createdAt, DateTime.now()),
                  style: text.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              context.l10n.joinRequestEmail(request.email),
              style: text.bodyMedium,
            ),
            const SizedBox(height: 16),
            if (busy)
              const Center(child: CircularProgressIndicator())
            else
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: onApprove,
                      child: Text(context.l10n.actionApprove),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onReject,
                      child: Text(context.l10n.actionReject),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _InviteTile extends StatelessWidget {
  const _InviteTile({
    required this.invite,
    required this.busy,
    this.onPause,
    this.onReactivate,
  });

  final CenterInviteOut invite;
  final bool busy;
  final VoidCallback? onPause;
  final VoidCallback? onReactivate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final uses = switch (invite.maxUses) {
      final max? => l10n.inviteUsesOfMax(invite.useCount, max),
      null => l10n.inviteUses(invite.useCount),
    };
    final active = invite.status == 'ACTIVE';

    return ListTile(
      leading: Icon(active ? Icons.qr_code_2 : Icons.link_off),
      title: Text(invite.label ?? l10n.inviteUnnamed),
      subtitle: Text(
        [
          inviteStatusLabel(l10n, invite.status),
          uses,
          if (invite.requiresApproval)
            l10n.inviteNeedsApproval
          else
            l10n.inviteDirect,
          // Only links without approval expire; the others last until
          // somebody deactivates them, so there is nothing to say.
          if (invite.expiresAt case final expires? when active)
            l10n.inviteExpiresOn(
              MaterialLocalizations.of(
                context,
              ).formatMediumDate(expires.toLocal()),
            ),
        ].join(' · '),
      ),
      trailing: busy
          ? const SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : onPause != null
          ? TextButton(onPressed: onPause, child: Text(l10n.invitePauseAction))
          : onReactivate != null
          ? TextButton(
              onPressed: onReactivate,
              child: Text(l10n.inviteReactivateAction),
            )
          : null,
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall),
  );
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
  );
}
