import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// Handing a piece of text to the system's share sheet: WhatsApp, a message,
/// an email, whatever the person has.
///
/// It is a function behind a provider for the same reason as `openLink`: a
/// test can check that something was shared without the platform channel.
typedef ShareText = Future<void> Function(String text, {String? subject});

final shareTextProvider = Provider<ShareText>(
  (ref) => (text, {subject}) async {
    await SharePlus.instance.share(ShareParams(text: text, subject: subject));
  },
);
