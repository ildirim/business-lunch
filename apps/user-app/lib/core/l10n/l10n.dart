import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../utils/format.dart';

export '../../l10n/generated/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension L10nHelpers on AppLocalizations {
  String distance(num meters) {
    final (value, km) = Fmt.distance(meters);
    return km ? distanceKm(value) : distanceMeters(value);
  }

  String weekdays(List<int> days) {
    if (days.isEmpty || days.toSet().length == 7) return everyDay;
    final names = [weekdayShort1, weekdayShort2, weekdayShort3, weekdayShort4, weekdayShort5, weekdayShort6, weekdayShort7];
    final sorted = days.toSet().toList()..sort();
    return sorted.where((d) => d >= 1 && d <= 7).map((d) => names[d - 1]).join(', ');
  }

  String limit(int? value) => value == null ? commonUnlimited : '$value';

  String subscriptionStatus(String status) => switch (status) {
    'ACTIVE' => subscriptionStatusACTIVE,
    'PENDING_PAYMENT' => subscriptionStatusPENDING_PAYMENT,
    'EXPIRED' => subscriptionStatusEXPIRED,
    'CANCELLED' => subscriptionStatusCANCELLED,
    'SUSPENDED' => subscriptionStatusSUSPENDED,
    _ => status,
  };

  String allocation(String? type) => switch (type) {
    'USER_PAYS_100' => allocationUSER_PAYS_100,
    'SPLIT_50_50' => allocationSPLIT_50_50,
    'COMPANY_PAYS_100' => allocationCOMPANY_PAYS_100,
    _ => allocationDefault,
  };

  String availabilityReason(String reason) => switch (reason) {
    'RESTAURANT_INACTIVE' => reasonRestaurantInactive,
    'BRANCH_INACTIVE' => reasonBranchInactive,
    'LUNCH_NOT_OFFERED' => reasonLunchNotOffered,
    'MENU_INACTIVE' => reasonMenuInactive,
    'MENU_NOT_YET_VALID' => reasonNotYetValid,
    'MENU_EXPIRED' => reasonExpired,
    'NOT_SERVED_TODAY' => reasonNotServedToday,
    'OUTSIDE_SERVING_HOURS' => reasonOutsideHours,
    _ => menuUnavailable,
  };
}
