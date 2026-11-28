import 'package:araguaney_app/features/scanning/domain/camera_read.dart';
import 'package:araguaney_app/features/scanning/ui/scanner_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_zxing/scanner.dart' as zxing;

// The zxing engine's format mapping. `tool/foss/apply.sh` copies it over
// `test/features/scanning/scanner_engine_test.dart` and the `foss` workflow
// runs it.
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
    expect(scanFormatOf(zxing.BarcodeFormat.upcE), ScanFormat.upcE);
  });

  test('every QR variant is a QR, as it is with ML Kit', () {
    // Otherwise a Micro QR on a package would be looked up as a GTIN.
    for (final variant in [
      zxing.BarcodeFormat.qrCodeModel1,
      zxing.BarcodeFormat.qrCodeModel2,
      zxing.BarcodeFormat.microQrCode,
      zxing.BarcodeFormat.rmqrCode,
    ]) {
      expect(scanFormatOf(variant), ScanFormat.qrCode, reason: '$variant');
    }
  });

  test('a format no screen asks for is other, never a guess', () {
    expect(engineFormatOf(ScanFormat.other), isNull);
    expect(scanFormatOf(zxing.BarcodeFormat.dataMatrix), ScanFormat.other);
    expect(scanFormatOf(zxing.BarcodeFormat.code128), ScanFormat.other);
  });
}
