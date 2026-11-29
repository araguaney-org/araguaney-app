import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/api/generated/models/center_invite_created_out.dart';
import '../../../core/i18n/l10n_extension.dart';
import '../../../core/platform/share_text.dart';

/// The link that was just made, as a QR and as text.
///
/// **This is the only time it can be seen.** The server keeps a hash of the
/// token and no list returns it, so the screen says so and offers the two
/// things somebody does with it right away: share it, or show the code to be
/// printed. Leaving it is not undoable, and that is why it does not close by
/// itself.
///
/// The QR carries the web address, not something only this application reads:
/// whoever scans it usually does not have the application yet, and the phone's
/// own camera opens it in the browser, where the sign-up and its anti-bot check
/// live.
class InviteCreatedView extends ConsumerWidget {
  const InviteCreatedView({required this.invite, super.key});

  final CenterInviteCreatedOut invite;

  static Route<void> route(CenterInviteCreatedOut invite) =>
      MaterialPageRoute<void>(
        builder: (_) => InviteCreatedView(invite: invite),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.inviteCreatedTitle)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            invite.label ?? invite.centerName,
            style: text.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Center(
            // White behind the code whatever the theme: a scanner reads dark
            // on light, and a dark-mode screen photographed for printing
            // should still scan.
            child: ColoredBox(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: QrImageView(
                  data: invite.joinUrl,
                  size: 240,
                  semanticsLabel: invite.joinUrl,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SelectableText(
            invite.joinUrl,
            style: text.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(Icons.info_outline),
                  const SizedBox(width: 12),
                  Expanded(child: Text(context.l10n.inviteCreatedOnce)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () async {
              try {
                await ref.read(shareTextProvider)(
                  context.l10n.inviteShareMessage(
                    invite.centerName,
                    invite.joinUrl,
                  ),
                  subject: invite.centerName,
                );
              } on Object {
                // A share sheet that fails to open loses nothing: the link and
                // its copy button are still on this screen.
              }
            },
            icon: const Icon(Icons.share_outlined),
            label: Text(context.l10n.inviteShareAction),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final copied = context.l10n.inviteCopied;
              await Clipboard.setData(ClipboardData(text: invite.joinUrl));
              messenger.showSnackBar(SnackBar(content: Text(copied)));
            },
            icon: const Icon(Icons.copy_outlined),
            label: Text(context.l10n.inviteCopyAction),
          ),
        ],
      ),
    );
  }
}
