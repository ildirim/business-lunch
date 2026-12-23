import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/session.dart';
import '../../core/widgets.dart';
import '../lunch/lunch_data.dart';

class QrCode {
  const QrCode({
    required this.id,
    required this.token,
    required this.lifetime,
    required this.menu,
    required this.branch,
  });

  factory QrCode.fromJson(Json json) => QrCode(
    id: json['id'] as String,
    token: json['token'] as String,
    lifetime: Duration(seconds: json['ttlSeconds'] as int),
    menu: (json['menu'] as Json)['name'] as String,
    branch: (json['branch'] as Json)['name'] as String,
  );

  final String id;
  final String token;

  /// Counted from arrival, so a wrong clock on the phone does not matter.
  final Duration lifetime;
  final String menu;
  final String branch;
}

/// Shows a short-lived code and notices when the restaurant has scanned it.
class QrScreen extends ConsumerStatefulWidget {
  const QrScreen({super.key, required this.menuId});

  final String menuId;

  @override
  ConsumerState<QrScreen> createState() => _QrScreenState();
}

class _QrScreenState extends ConsumerState<QrScreen> {
  static const _pollSeconds = 3;

  final _age = Stopwatch();
  Timer? _ticker;
  QrCode? _code;
  bool _served = false;
  String? _failure;

  /// Measured, not counted in ticks: timers stop while the phone sleeps.
  int get _secondsLeft => (_code!.lifetime - _age.elapsed).inSeconds;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    _ticker?.cancel();
    setState(() {
      _code = null;
      _failure = null;
    });
    try {
      final json = await ref
          .read(apiClientProvider)
          .post<Json>('/user/qr-tokens', body: {'menuId': widget.menuId});
      if (!mounted) return;
      final code = QrCode.fromJson(json);
      _age
        ..reset()
        ..start();
      setState(() => _code = code);
      _ticker = Timer.periodic(const Duration(seconds: 1), (timer) => _tick(code, timer));
    } on ApiException catch (error) {
      if (mounted) setState(() => _failure = error.message);
    }
  }

  void _tick(QrCode code, Timer timer) {
    setState(() {});
    final expired = _secondsLeft <= 0;
    if (expired) timer.cancel();
    // One last check at the end: the code may have been scanned in its final seconds.
    if (expired || timer.tick % _pollSeconds == 0) unawaited(_checkServed(code));
  }

  Future<void> _checkServed(QrCode code) async {
    try {
      final json = await ref.read(apiClientProvider).get<Json>('/user/qr-tokens/${code.id}');
      if (!mounted || json['status'] != 'USED') return;
      _ticker?.cancel();
      setState(() => _served = true);
      ref.invalidate(subscriptionProvider);
    } on ApiException {
      // Only a convenience: the code works without it, and the next check tries again.
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Lunch code')),
    body: SafeArea(child: Center(child: _content(context))),
  );

  Widget _content(BuildContext context) {
    final code = _code;
    if (_failure != null) return FailureView(message: _failure!, onRetry: _load);
    if (code == null) return const CircularProgressIndicator();
    final style = Theme.of(context).textTheme;
    if (_served) return Text('Enjoy your lunch!', style: style.headlineSmall);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(code.menu, style: style.titleLarge),
        Text(code.branch),
        const SizedBox(height: 24),
        if (_secondsLeft > 0) ...[
          // White behind the code in dark mode too, or scanners cannot read it.
          QrImageView(
            data: code.token,
            size: 260,
            backgroundColor: const Color(0xFFFFFFFF),
            semanticsLabel: 'Lunch QR code',
          ),
          const SizedBox(height: 16),
          Text('Show this to the restaurant. Valid for $_secondsLeft s'),
        ] else ...[
          const Text('This code has expired.'),
          const SizedBox(height: 16),
          FilledButton(onPressed: _load, child: const Text('New code')),
        ],
      ],
    );
  }
}
