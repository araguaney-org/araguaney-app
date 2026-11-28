import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/generated/models/email_failure_out.dart';
import '../../../core/i18n/generated/app_localizations.dart';
import '../../../core/i18n/l10n_extension.dart';
import '../../../core/ui/record_field.dart';
import '../../../core/ui/relative_time.dart';
import '../data/email_failures_providers.dart';
import '../data/email_failures_repository.dart';

/// Emails that did not reach somebody, and resending them.
///
/// It is the one studio screen with a case for a phone: an invitation that
/// bounced is somebody who cannot get in right now, and resending is one tap.
/// The rest of the studio stays on the web.
class EmailFailuresView extends ConsumerStatefulWidget {
  const EmailFailuresView({super.key});

  static Route<void> route() =>
      MaterialPageRoute<void>(builder: (_) => const EmailFailuresView());

  @override
  ConsumerState<EmailFailuresView> createState() => _EmailFailuresViewState();
}

class _EmailFailuresViewState extends ConsumerState<EmailFailuresView> {
  String? _resending;

  Future<void> _resend(EmailFailureOut failure) async {
    final l10n = context.l10n;
    // Resending an invitation does more than send an email: the server issues
    // a new temporary password and the old one stops working. That is said
    // before, not discovered after.
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.emailResendConfirmTitle(failure.toEmail)),
        content: Text(_consequence(context.l10n, failure)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.emailResendAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _resending = failure.id);
    final outcome = await ref
        .read(emailFailuresRepositoryProvider)
        .resend(failure.id);
    if (!mounted) return;
    setState(() => _resending = null);

    final message = switch (outcome) {
      EmailFailuresRead() => l10n.emailResent(failure.toEmail),
      EmailFailuresRefused(:final failure) => failure.operatorMessage(l10n),
    };
    if (outcome is EmailFailuresRead) ref.invalidate(emailFailuresProvider);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  static String _consequence(AppLocalizations l10n, EmailFailureOut failure) =>
      switch (failure.emailType) {
        'invitation' => l10n.emailResendInvitationExplanation(failure.toEmail),
        _ => l10n.emailResendExplanation(failure.toEmail),
      };

  @override
  Widget build(BuildContext context) {
    final failures = ref.watch(emailFailuresProvider);

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.emailFailuresTitle)),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(emailFailuresProvider),
        child: switch (failures) {
          AsyncData(value: EmailFailuresRead(:final value))
              when value.isEmpty =>
            _Message(context.l10n.emailFailuresEmpty),
          AsyncData(value: EmailFailuresRead(:final value)) => ListView(
            children: [
              for (final failure in value)
                _FailureCard(
                  failure: failure,
                  busy: _resending == failure.id,
                  onResend: () => _resend(failure),
                ),
            ],
          ),
          AsyncData(
            value: EmailFailuresRefused(:final isForbidden, :final failure),
          ) =>
            _Message(
              isForbidden
                  ? context.l10n.emailFailuresForbidden
                  : failure.operatorMessage(context.l10n),
            ),
          AsyncError(:final error) => _Message('$error'),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}

class _FailureCard extends StatelessWidget {
  const _FailureCard({
    required this.failure,
    required this.busy,
    required this.onResend,
  });

  final EmailFailureOut failure;
  final bool busy;
  final VoidCallback onResend;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final when = failure.occurredAt ?? failure.createdAt;
    final resolved = failure.resolvedAt;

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
                Expanded(child: Text(failure.toEmail, style: text.titleMedium)),
                Text(
                  describeAge(l10n, when, DateTime.now()),
                  style: text.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 8),
            RecordField(
              label: l10n.emailTypeLabel,
              value: _emailType(l10n, failure.emailType),
            ),
            RecordField(
              label: l10n.emailEventLabel,
              value: _event(l10n, failure.eventType),
            ),
            // The provider's own words: evidence, so they are not reworded.
            if (failure.reason case final reason? when reason.isNotEmpty)
              RecordField(label: l10n.emailReasonLabel, value: reason),
            const SizedBox(height: 12),
            if (resolved != null)
              Text(
                l10n.emailResolved(describeAge(l10n, resolved, DateTime.now())),
                style: text.bodyMedium,
              )
            else if (busy)
              const Center(child: CircularProgressIndicator())
            else
              FilledButton(
                onPressed: onResend,
                child: Text(l10n.emailResendAction),
              ),
          ],
        ),
      ),
    );
  }

  /// A type this build does not know is shown as the server names it: the
  /// contract is additive, and guessing a label would be worse than the key.
  static String _emailType(AppLocalizations l10n, String type) =>
      switch (type) {
        'invitation' => l10n.emailTypeInvitation,
        'center_application_confirm' => l10n.emailTypeApplicationConfirm,
        _ => type,
      };

  static String _event(AppLocalizations l10n, String event) => switch (event) {
    'bounced' => l10n.emailEventBounced,
    'complained' => l10n.emailEventComplained,
    'delivery_delayed' => l10n.emailEventDelayed,
    _ => event,
  };
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 64),
    children: [Text(text, textAlign: TextAlign.center)],
  );
}
