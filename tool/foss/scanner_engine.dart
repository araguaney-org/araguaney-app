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
class ScannerController {
  ScannerController({Set<ScanFormat> formats = const {ScanFormat.qrCode}})
    : _inner = zxing.ScannerController(
        formats: {for (final format in formats) ?_toLibrary(format)},
        // Each code once while it stays in view, as `noDuplicates` does in
        // the other engine.
        detection: zxing.DetectionMode.distinct,
        // The whole frame, as in the other engine: the viewfinder guides, it
        // does not crop.
        scanWindow: const zxing.ScanWindow.full(),
      );

  final zxing.ScannerController _inner;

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
    onDetect: (capture) => onDetect([
      for (final barcode in capture.barcodes)
        CameraRead(barcode.text, _fromLibrary(barcode.format)),
    ]),
    // The screens draw their own hint and viewfinder.
    overlayBuilder: (context, layout) => const SizedBox.shrink(),
    errorBuilder: (context, error) => errorBuilder(
      context,
      switch (error) {
        zxing.CameraPermissionException() => ScannerFailure.permissionDenied,
        zxing.CameraUnsupportedException() ||
        zxing.CameraNotFoundException() => ScannerFailure.unsupported,
        _ => ScannerFailure.other,
      },
    ),
  );
}

zxing.BarcodeFormat? _toLibrary(ScanFormat format) => switch (format) {
  ScanFormat.qrCode => zxing.BarcodeFormat.qrCode,
  ScanFormat.ean13 => zxing.BarcodeFormat.ean13,
  ScanFormat.ean8 => zxing.BarcodeFormat.ean8,
  ScanFormat.upcA => zxing.BarcodeFormat.upcA,
  ScanFormat.upcE => zxing.BarcodeFormat.upcE,
  ScanFormat.other => null,
};

ScanFormat _fromLibrary(zxing.BarcodeFormat format) => switch (format) {
  zxing.BarcodeFormat.qrCode => ScanFormat.qrCode,
  zxing.BarcodeFormat.ean13 => ScanFormat.ean13,
  zxing.BarcodeFormat.ean8 => ScanFormat.ean8,
  zxing.BarcodeFormat.upcA => ScanFormat.upcA,
  zxing.BarcodeFormat.upcE => ScanFormat.upcE,
  _ => ScanFormat.other,
};
