import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../data/history_models.dart';

class RedemptionTile extends StatelessWidget {
  const RedemptionTile({super.key, required this.redemption, this.showPayout = true});
  final PartnerRedemption redemption;
  final bool showPayout;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final r = redemption;
    final cancelled = r.status == 'CANCELLED';
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Text(Fmt.time(r.redeemedAt), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                Text(Fmt.calendarDate(r.redemptionDate), style: muted),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.menuNameSnapshot, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  if (r.user != null) Text(r.user!.displayName, style: theme.textTheme.bodyMedium),
                  Text(r.transactionReference, style: muted),
                  if (r.staff != null) Text(l.historyStaff(r.staff!.fullName), style: muted),
                  if (showPayout) Text(l.historyPayout(Fmt.money(r.restaurantPayoutAmountSnapshot, r.currency)), style: muted),
                ],
              ),
            ),
            StatusPill(label: cancelled ? l.historyCancelled : l.historyCompleted, color: cancelled ? AppColors.danger : AppColors.success),
          ],
        ),
      ),
    );
  }
}
