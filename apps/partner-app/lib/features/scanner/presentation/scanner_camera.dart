import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/providers.dart';

/// Camera port, so the scanner flow can be tested without a camera.
abstract interface class ScannerCamera {
  /// A live preview that reports each decoded QR value. [paused] stops detection while a code is handled.
  Widget build(BuildContext context, {required void Function(String value) onDetected, required bool paused});
}

final scannerCameraProvider = Provider<ScannerCamera>((ref) => const MobileScannerCamera());

class MobileScannerCamera implements ScannerCamera {
  const MobileScannerCamera();

  @override
  Widget build(BuildContext context, {required void Function(String value) onDetected, required bool paused}) =>
      _MobileScannerView(onDetected: onDetected, paused: paused);
}

class _MobileScannerView extends ConsumerStatefulWidget {
  const _MobileScannerView({required this.onDetected, required this.paused});
  final void Function(String value) onDetected;
  final bool paused;

  @override
  ConsumerState<_MobileScannerView> createState() => _MobileScannerViewState();
}

class _MobileScannerViewState extends ConsumerState<_MobileScannerView> with WidgetsBindingObserver {
  final _controller = MobileScannerController(detectionSpeed: DetectionSpeed.noDuplicates, formats: const [BarcodeFormat.qrCode]);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Release the camera in the background.
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _controller.stop();
    } else if (state == AppLifecycleState.resumed) {
      _controller.start();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(
          controller: _controller,
          onDetect: (capture) {
            if (widget.paused) return;
            final value = capture.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
            if (value != null) widget.onDetected(value);
          },
          errorBuilder: (context, error) => _CameraError(error: error),
        ),
        Positioned(
          right: 12,
          bottom: 12,
          child: Column(
            children: [
              IconButton.filledTonal(tooltip: l.scanTorch, onPressed: _controller.toggleTorch, icon: const Icon(Icons.flashlight_on_outlined)),
              const SizedBox(height: 8),
              IconButton.filledTonal(tooltip: l.scanSwitchCamera, onPressed: _controller.switchCamera, icon: const Icon(Icons.cameraswitch_outlined)),
            ],
          ),
        ),
      ],
    );
  }
}

class _CameraError extends ConsumerWidget {
  const _CameraError({required this.error});
  final MobileScannerException error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final denied = error.errorCode == MobileScannerErrorCode.permissionDenied;
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.no_photography_outlined, color: Colors.white, size: 56),
              const SizedBox(height: 16),
              Text(
                denied ? l.scanCameraDenied : l.scanCameraUnavailable,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
              if (denied) ...[
                const SizedBox(height: 16),
                FilledButton.tonal(onPressed: ref.read(locationServiceProvider).openAppSettings, child: Text(l.commonOpenSettings)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
