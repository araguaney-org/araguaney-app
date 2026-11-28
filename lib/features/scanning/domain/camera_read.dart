/// What the camera read, in this application's own terms.
///
/// The screens never see the scanning library's types. That is what lets the
/// `foss` variant swap the decoder for one without Google's code by replacing
/// a single file, `scanner_engine.dart`, instead of every screen that scans.
library;

/// The formats a screen can ask for. A format the decoder found but that is
/// not on this list arrives as [other].
enum ScanFormat { qrCode, ean13, ean8, upcA, upcE, other }

/// Why the camera could not be shown.
enum ScannerFailure { permissionDenied, unsupported, other }

/// One code read from a frame.
final class CameraRead {
  const CameraRead(this.value, this.format);

  final String value;
  final ScanFormat format;
}
