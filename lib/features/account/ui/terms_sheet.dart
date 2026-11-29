import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/i18n/l10n_extension.dart';
import '../../../core/platform/open_link.dart';
import '../../../core/ui/sheet_insets.dart';

/// What somebody is about to accept, shown before they accept it.
///
/// The acceptance is recorded by the server against a version of the legal
/// documents, so the person has to be able to read that version first: the
/// same two links the panel's `/accept-terms` page offers. The sheet decides
/// nothing — it answers whether the person chose to accept, and the caller
/// sends it.
///
/// It names the version being accepted, so what the person reads on the web
/// can be matched to what gets recorded.
class TermsSheet extends StatelessWidget {
  const TermsSheet({super.key, required this.version});

  final String version;

  /// Resolves to `true` only when the person taps accept. Dismissing the sheet
  /// is not an answer, and the server does not block over it either.
  static Future<bool> show(
    BuildContext context, {
    required String version,
  }) async =>
      await showModalBottomSheet<bool>(
        context: context,
        useSafeArea: true,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (_) => TermsSheet(version: version),
      ) ??
      false;

  /// Spanish is the web's default language and goes with no prefix; English
  /// carries a prefix **and another slug**.
  ///
  /// It follows the interface's language rather than the phone's: whoever
  /// reads this sheet in one language should read the documents in it too.
  /// The base is the build's own web, as for a box's QR, so a fork or the
  /// development build sends people to its own pages.
  ///
  /// Portuguese has its own prefix and slugs too. The web marks those texts as
  /// a courtesy translation in which the Spanish prevails; the version being
  /// accepted is the same in every language.
  static ({String terms, String privacy}) urlsFor(String languageCode) {
    final base = AppConfig.webBaseUrl.replaceAll(RegExp(r'/+$'), '');
    return switch (languageCode) {
      'en' => (terms: '$base/en/terms', privacy: '$base/en/privacy'),
      'pt' => (terms: '$base/pt/termos', privacy: '$base/pt/privacidade'),
      _ => (terms: '$base/terminos', privacy: '$base/aviso-de-privacidad'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final urls = urlsFor(Localizations.localeOf(context).languageCode);

    return ListView(
      shrinkWrap: true,
      padding: EdgeInsets.fromLTRB(16, 0, 16, sheetBottomInset(context)),
      children: [
        Text(
          l10n.termsSheetTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        Text(
          l10n.termsVersionLabel(version),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        Text(l10n.termsSheetBody),
        const SizedBox(height: 8),
        _DocumentLink(label: l10n.termsLinkTerms, url: urls.terms),
        _DocumentLink(label: l10n.termsLinkPrivacy, url: urls.privacy),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.termsAccept),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.termsNotNow),
        ),
      ],
    );
  }
}

/// A public page that asks for no password, so it opens in the in-app browser:
/// the back button returns to the sheet, which is where the decision is made.
class _DocumentLink extends ConsumerWidget {
  const _DocumentLink({required this.label, required this.url});

  final String label;
  final String url;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: const Icon(Icons.description_outlined),
    title: Text(label),
    trailing: const Icon(Icons.open_in_new),
    onTap: () async {
      final opened = await ref.read(openLinkProvider)(
        url,
        target: LinkTarget.inAppBrowser,
      );
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.browserOpenFailed)));
      }
    },
  );
}
