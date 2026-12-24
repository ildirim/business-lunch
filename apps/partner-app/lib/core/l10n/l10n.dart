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
    final sorted = days.toSet().where((d) => d >= 1 && d <= 7).toList()..sort();
    return sorted.map((d) => names[d - 1]).join(', ');
  }

  String weekday(int day) =>
      day >= 1 && day <= 7 ? [weekdayShort1, weekdayShort2, weekdayShort3, weekdayShort4, weekdayShort5, weekdayShort6, weekdayShort7][day - 1] : '$day';

  String limit(int? value) => value == null ? commonUnlimited : '$value';

  String role(String role) => switch (role) {
    'OWNER' => roleOWNER,
    'MANAGER' => roleMANAGER,
    'CASHIER' => roleCASHIER,
    _ => role,
  };

  String staffStatus(String status) => switch (status) {
    'ACTIVE' => staffStatusACTIVE,
    'SUSPENDED' => staffStatusSUSPENDED,
    'DISABLED' => staffStatusDISABLED,
    _ => status,
  };

  String menuStatus(String status) => switch (status) {
    'ACTIVE' => menuStatusACTIVE,
    'DRAFT' => menuStatusDRAFT,
    _ => menuStatusINACTIVE,
  };

  String availabilityReason(String reason) => switch (reason) {
    'RESTAURANT_INACTIVE' => reasonRESTAURANT_INACTIVE,
    'BRANCH_INACTIVE' => reasonBRANCH_INACTIVE,
    'LUNCH_NOT_OFFERED' => reasonLUNCH_NOT_OFFERED,
    'MENU_INACTIVE' => reasonMENU_INACTIVE,
    'MENU_NOT_YET_VALID' => reasonMENU_NOT_YET_VALID,
    'MENU_EXPIRED' => reasonMENU_EXPIRED,
    'NOT_SERVED_TODAY' => reasonNOT_SERVED_TODAY,
    'OUTSIDE_SERVING_HOURS' => reasonOUTSIDE_SERVING_HOURS,
    _ => menuNotAvailable,
  };
}
