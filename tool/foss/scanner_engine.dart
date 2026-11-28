// The `foss` variant's scanner engine. `tool/foss/apply.sh` copies it over
// `lib/features/scanning/ui/scanner_engine.dart`, whose API it keeps, so no
// screen changes. It decodes with zxing-cpp through `flutter_zxing`: no
// Google ML Kit and no Google Play services.
//
// It is excluded from analysis on `main`, where `flutter_zxing` is not a
// dependency; the `foss` workflow analyses and builds it after applying.
import 'package:flutter/material.dart';
import 'package:flutter_zxing/scanner.dart' as zxing;

import '../domain/camera_read.dart';

/// The camera behind a scanning screen: which formats it decodes, and its
/// torch.
///
/// Each screen declares what it expects to read, and the decoder tries nothing
/// else. It is not a check made afterwards: a format that is not on the list
/// does not produce a wrong read, it produces none. That is why the box and
/// pallet scanner stays on QR. A cardboard box also carries the manufacturer's
/// barcode, and accepting it would mean pointing at our label could return the
/// laboratory's — a false hit, which is worse than a clear failure.
///
/// A code is reported once while the phone stays over it, and again only after
/// a different code was read.
class ScannerController {
  ScannerController({Set<ScanFormat> formats = const {ScanFormat.qrCode}})
    : _inner = zxing.ScannerController(
        formats: {for (final format in formats) ?engineFormatOf(format)},
        // zxing reports a code again after it leaves view for a moment and
        // after a resume; [_isRepeat] narrows that to what the other engine's
        // `noDuplicates` does.
        detection: zxing.DetectionMode.distinct,
        // The whole frame, as in the other engine: the viewfinder guides, it
        // does not crop.
        scanWindow: const zxing.ScanWindow.full(),
      );

  final zxing.ScannerController _inner;
  String? _last;

  /// Whether this read only repeats the last one reported. As with
  /// `noDuplicates` in the other engine, the same code is reported again only
  /// after a different one was read: coming back to a screen with the label
  /// still in view must not open its sheet again.
  bool _isRepeat(String value) {
    if (value == _last) return true;
    _last = value;
    return false;
  }

  Future<void> toggleTorch() => _inner.toggleTorch();

  Future<void> start() => _inner.start();

  Future<void> dispose() async => _inner.dispose();
}

/// The live image, reporting what it reads.
class ScannerPreview extends StatelessWidget {
  const ScannerPreview({
    super.key,
    required this.controller,
    required this.onDetect,
    required this.errorBuilder,
  });

  final ScannerController controller;
  final void Function(List<CameraRead> codes) onDetect;
  final Widget Function(BuildContext context, ScannerFailure failure)
  errorBuilder;

  @override
  Widget build(BuildContext context) => zxing.BarcodeScanner(
    controller: controller._inner,
    onDetect: (capture) {
      final reads = [
        for (final barcode in capture.barcodes)
          if (!controller._isRepeat(barcode.text))
            CameraRead(barcode.text, scanFormatOf(barcode.format)),
      ];
      if (reads.isNotEmpty) onDetect(reads);
    },
    // The screens draw their own hint and viewfinder.
    overlayBuilder: (context, layout) => const SizedBox.shrink(),
    errorBuilder: (context, error) => errorBuilder(context, switch (error) {
      zxing.CameraPermissionException() => ScannerFailure.permissionDenied,
      zxing.CameraUnsupportedException() ||
      zxing.CameraNotFoundException() => ScannerFailure.unsupported,
      _ => ScannerFailure.other,
    }),
  );
}

/// The engine's format for one of ours; null for [ScanFormat.other].
@visibleForTesting
zxing.BarcodeFormat? engineFormatOf(ScanFormat format) => switch (format) {
  ScanFormat.qrCode => zxing.BarcodeFormat.qrCode,
  ScanFormat.ean13 => zxing.BarcodeFormat.ean13,
  ScanFormat.ean8 => zxing.BarcodeFormat.ean8,
  ScanFormat.upcA => zxing.BarcodeFormat.upcA,
  ScanFormat.upcE => zxing.BarcodeFormat.upcE,
  ScanFormat.other => null,
};

/// Our format for one the engine reported.
///
/// zxing names the QR variants apart, and a filter on [zxing.BarcodeFormat.qrCode]
/// lets all of them through. They are all QR to the screens, as they are in
/// the other engine, or a Micro QR on a package would be looked up as a GTIN.
@visibleForTesting
ScanFormat scanFormatOf(zxing.BarcodeFormat format) => switch (format) {
  zxing.BarcodeFormat.qrCode ||
  zxing.BarcodeFormat.qrCodeModel1 ||
  zxing.BarcodeFormat.qrCodeModel2 ||
  zxing.BarcodeFormat.microQrCode ||
  zxing.BarcodeFormat.rmqrCode => ScanFormat.qrCode,
  zxing.BarcodeFormat.ean13 => ScanFormat.ean13,
  zxing.BarcodeFormat.ean8 => ScanFormat.ean8,
  zxing.BarcodeFormat.upcA => ScanFormat.upcA,
  zxing.BarcodeFormat.upcE => ScanFormat.upcE,
  _ => ScanFormat.other,
};
