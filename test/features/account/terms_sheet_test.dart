import 'package:araguaney_app/features/account/ui/terms_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Spanish reads the documents at their unprefixed slugs', () {
    final urls = TermsSheet.urlsFor('es');
    expect(urls.terms, endsWith('/terminos'));
    expect(urls.privacy, endsWith('/aviso-de-privacidad'));
  });

  test('English carries a prefix and its own slugs', () {
    // The web translates the slug, not only the page: `/en/terminos` does not
    // exist.
    final urls = TermsSheet.urlsFor('en');
    expect(urls.terms, endsWith('/en/terms'));
    expect(urls.privacy, endsWith('/en/privacy'));
  });

  test('Portuguese carries its prefix and its own slugs', () {
    final urls = TermsSheet.urlsFor('pt');
    expect(urls.terms, endsWith('/pt/termos'));
    expect(urls.privacy, endsWith('/pt/privacidade'));
  });

  test('any other language falls back to the web default', () {
    expect(TermsSheet.urlsFor('fr').terms, endsWith('/terminos'));
  });
}
