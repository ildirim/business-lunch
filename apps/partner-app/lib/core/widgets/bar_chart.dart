import 'package:material_ui/material_ui.dart';

class BarDatum {
  const BarDatum(this.label, this.value);
  final String label;
  final num value;
}

/// Minimal vertical bar chart (no chart dependency). Each bar has a semantic label.
class SimpleBarChart extends StatelessWidget {
  const SimpleBarChart({super.key, required this.data, this.height = 160, this.color, this.labelEvery = 1});
  final List<BarDatum> data;
  final double height;
  final Color? color;

  /// Show every n-th x-axis label (dense series).
  final int labelEvery;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final barColor = color ?? theme.colorScheme.primary;
    final max = data.fold<num>(0, (m, d) => d.value > m ? d.value : m);
    return SizedBox(
      height: height + 36,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < data.length; i++)
            Expanded(
              child: Semantics(
                label: '${data[i].label}: ${data[i].value}',
                excludeSemantics: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1.5),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (data.length <= 10) Text('${data[i].value}', style: theme.textTheme.labelSmall),
                      Container(
                        height: max == 0 ? 2 : (data[i].value / max * height).clamp(2, height).toDouble(),
                        decoration: BoxDecoration(
                          color: barColor,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                        ),
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        height: 16,
                        child: i % labelEvery == 0
                            ? FittedBox(
                                child: Text(data[i].label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                              )
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Horizontal ranked bars (e.g. most popular menus).
class RankedBars extends StatelessWidget {
  const RankedBars({super.key, required this.data, this.color});
  final List<BarDatum> data;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final max = data.fold<num>(0, (m, d) => d.value > m ? d.value : m);
    return Column(
      children: [
        for (final d in data)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(d.label, maxLines: 1, overflow: TextOverflow.ellipsis)),
                    Text('${d.value}', style: const TextStyle(fontWeight: FontWeight.w700)),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: max == 0 ? 0 : d.value / max,
                    minHeight: 8,
                    color: color ?? theme.colorScheme.primary,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
