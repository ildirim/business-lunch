import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'code_scanner.dart';
import 'redeem.dart';

class ScanTab extends ConsumerWidget {
  const ScanTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final redeem = ref.read(redeemProvider.notifier);
    return switch (ref.watch(redeemProvider)) {
      Scanning() => Column(
        children: [
          Expanded(child: ref.watch(scannerBuilderProvider)(redeem.onCode)),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text("Point the camera at the guest's lunch code"),
          ),
        ],
      ),
      Checking() => const Center(child: CircularProgressIndicator()),
      Served(:final guest, :final menu, :final items) => _Result(
        icon: Icons.check_circle,
        color: Colors.green,
        title: 'Serve: $menu',
        lines: [if (items.isNotEmpty) items.join(', '), 'Guest: $guest'],
        onNext: redeem.scanNext,
      ),
      Refused(:final reason) => _Result(
        icon: Icons.cancel,
        color: Theme.of(context).colorScheme.error,
        title: 'Do not serve',
        lines: [reason],
        onNext: redeem.scanNext,
      ),
    };
  }
}

class _Result extends StatelessWidget {
  const _Result({
    required this.icon,
    required this.color,
    required this.title,
    required this.lines,
    required this.onNext,
  });

  final IconData icon;
  final Color color;
  final String title;
  final List<String> lines;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(icon, size: 96, color: color),
          const SizedBox(height: 16),
          Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(line, textAlign: TextAlign.center),
            ),
          const SizedBox(height: 24),
          FilledButton(onPressed: onNext, child: const Text('Scan next')),
        ],
      ),
    ),
  );
}
