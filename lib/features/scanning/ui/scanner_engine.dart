import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../domain/camera_read.dart';

// The only file that knows which library decodes. The `foss` variant replaces
// it with `tool/foss/scanner_engine.dart`, which keeps this same API on top of
// zxing-cpp; see `docs/release/foss.md`. Anything added here has to be added
// there too, or the `foss` build stops compiling.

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
    : _inner = MobileScannerController(
        formats: [for (final format in formats) ?engineFormatOf(format)],
        // The same code is not repeated while the phone stays over it.
        detectionSpeed: DetectionSpeed.noDuplicates,
      );

  final MobileScannerController _inner;

  Future<void> toggleTorch() => _inner.toggleTorch();

  Future<void> start() => _inner.start();

  Future<void> dispose() => _inner.dispose();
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
  Widget build(BuildContext context) => MobileScanner(
    controller: controller._inner,
    onDetect: (capture) => onDetect([
      for (final barcode in capture.barcodes)
        if (barcode.rawValue case final value?)
          CameraRead(value, scanFormatOf(barcode.format)),
    ]),
    errorBuilder: (context, error) =>
        errorBuilder(context, switch (error.errorCode) {
          MobileScannerErrorCode.permissionDenied =>
            ScannerFailure.permissionDenied,
          MobileScannerErrorCode.unsupported => ScannerFailure.unsupported,
          _ => ScannerFailure.other,
        }),
  );
}

/// The engine's format for one of ours; null for [ScanFormat.other].
@visibleForTesting
BarcodeFormat? engineFormatOf(ScanFormat format) => switch (format) {
  ScanFormat.qrCode => BarcodeFormat.qrCode,
  ScanFormat.ean13 => BarcodeFormat.ean13,
  ScanFormat.ean8 => BarcodeFormat.ean8,
  ScanFormat.upcA => BarcodeFormat.upcA,
  ScanFormat.upcE => BarcodeFormat.upcE,
  ScanFormat.other => null,
};

/// Our format for one the engine reported.
@visibleForTesting
ScanFormat scanFormatOf(BarcodeFormat format) => switch (format) {
  BarcodeFormat.qrCode => ScanFormat.qrCode,
  BarcodeFormat.ean13 => ScanFormat.ean13,
  BarcodeFormat.ean8 => ScanFormat.ean8,
  BarcodeFormat.upcA => ScanFormat.upcA,
  BarcodeFormat.upcE => ScanFormat.upcE,
  _ => ScanFormat.other,
};
