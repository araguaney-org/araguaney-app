import 'package:araguaney_app/features/scanning/domain/camera_read.dart';
import 'package:araguaney_app/features/scanning/ui/scanner_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

// The ML Kit engine's format mapping. The `foss` variant replaces this file
// with `tool/foss/scanner_engine_test.dart`, which checks the zxing engine the
// same way.
void main() {
  test('every format a screen can ask for survives the round trip', () {
    for (final format in ScanFormat.values) {
      if (format == ScanFormat.other) continue;
      final engine = engineFormatOf(format);
      expect(engine, isNotNull, reason: '$format');
      expect(scanFormatOf(engine!), format, reason: '$format');
    }
  });

  test('UPC-E stays UPC-E, so its GTIN is expanded before the lookup', () {
    expect(scanFormatOf(BarcodeFormat.upcE), ScanFormat.upcE);
  });

  test('a format no screen asks for is other, never a guess', () {
    expect(engineFormatOf(ScanFormat.other), isNull);
    expect(scanFormatOf(BarcodeFormat.dataMatrix), ScanFormat.other);
    expect(scanFormatOf(BarcodeFormat.code128), ScanFormat.other);
  });
}
