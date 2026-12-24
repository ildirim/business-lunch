import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/state_views.dart';
import '../application/subscription_providers.dart';

class SubscriptionHistoryScreen extends ConsumerWidget {
  const SubscriptionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final history = ref.watch(subscriptionHistoryProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.subscriptionHistory)),
      body: AsyncBody(
        value: history,
        onRetry: () => ref.invalidate(subscriptionHistoryProvider),
        builder: (paged) {
          if (paged.items.isEmpty) return EmptyView(title: l.subscriptionNone, icon: Icons.card_membership);
          return RefreshIndicator(
            onRefresh: () => ref.refresh(subscriptionHistoryProvider.future),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: paged.items.length + (paged.hasMore || paged.moreError != null ? 1 : 0),
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                if (i == paged.items.length) {
                  if (paged.moreError != null) {
                    return ErrorView(error: paged.moreError!, compact: true, onRetry: ref.read(subscriptionHistoryProvider.notifier).loadMore);
                  }
                  return Center(
                    child: TextButton(
                      onPressed: paged.loadingMore ? null : ref.read(subscriptionHistoryProvider.notifier).loadMore,
                      child: Text(l.commonLoadMore),
                    ),
                  );
                }
                final s = paged.items[i];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(s.planName, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                            ),
                            StatusPill(label: l.subscriptionStatus(s.status), color: StatusColors.subscription(s.status)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        if (s.startsAt != null && s.endsAt != null)
                          Text(l.subscriptionPeriod(Fmt.date(s.startsAt!), Fmt.date(s.endsAt!)))
                        else
                          Text(Fmt.date(s.createdAt)),
                        const SizedBox(height: 6),
                        InfoRow(label: l.checkoutTotal, value: Fmt.money(s.totalPrice, s.currency)),
                        if (!Fmt.isZero(s.discountAmount)) InfoRow(label: l.checkoutDiscount, value: Fmt.money(s.discountAmount, s.currency)),
                        InfoRow(label: l.subscriptionYouPaid, value: Fmt.money(s.userContribution, s.currency)),
                        if (!Fmt.isZero(s.companyContribution)) InfoRow(label: l.subscriptionCompanyShare, value: Fmt.money(s.companyContribution, s.currency)),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
