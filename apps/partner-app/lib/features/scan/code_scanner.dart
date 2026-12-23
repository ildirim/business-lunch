import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

typedef ScannerBuilder = Widget Function(void Function(String text) onCode);

/// The camera view. Tests replace it, because they have no camera.
final scannerBuilderProvider = Provider<ScannerBuilder>(
  (ref) =>
      (onCode) => CameraCodeScanner(onCode: onCode),
);

class CameraCodeScanner extends StatefulWidget {
  const CameraCodeScanner({super.key, required this.onCode});

  final void Function(String text) onCode;

  @override
  State<CameraCodeScanner> createState() => _CameraCodeScannerState();
}

class _CameraCodeScannerState extends State<CameraCodeScanner> {
  final _controller = MobileScannerController(formats: const [BarcodeFormat.qrCode]);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MobileScanner(
    controller: _controller,
    onDetect: (capture) {
      final text = capture.barcodes.firstOrNull?.rawValue;
      if (text != null) widget.onCode(text);
    },
    errorBuilder: (context, error) => Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          error.errorCode == MobileScannerErrorCode.permissionDenied
              ? 'Allow camera access in the phone settings to scan lunch codes.'
              : 'The camera cannot be used at the moment.',
          textAlign: TextAlign.center,
        ),
      ),
    ),
  );
}
