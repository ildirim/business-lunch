import 'package:business_lunch_partner/app/router.dart';
import 'package:business_lunch_partner/core/utils/dates.dart';
import 'package:business_lunch_partner/features/auth/application/session_controller.dart';
import 'package:business_lunch_partner/features/history/application/history_providers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  String? r(SessionStatus s, String at) => redirectFor(status: s, location: at);

  test('session-driven redirects', () {
    expect(r(SessionStatus.unknown, '/home'), '/splash');
    expect(r(SessionStatus.signedOut, '/scan'), '/login');
    expect(r(SessionStatus.signedOut, '/forgot-password'), isNull);
    expect(r(SessionStatus.needsBranch, '/home'), '/select-branch');
    expect(r(SessionStatus.needsBranch, '/scan'), '/select-branch');
    expect(r(SessionStatus.ready, '/login'), '/home');
    expect(r(SessionStatus.ready, '/select-branch'), '/home');
    expect(r(SessionStatus.ready, '/scan'), isNull);
  });

  test('history period presets', () {
    final now = DateTime(2027, 3, 10, 14);
    expect(const HistoryFilters(preset: PeriodPreset.today).range(now).toQuery(), {'from': '2027-03-10', 'to': '2027-03-10'});
    expect(const HistoryFilters(preset: PeriodPreset.yesterday).range(now).toQuery(), {'from': '2027-03-09', 'to': '2027-03-09'});
    expect(const HistoryFilters(preset: PeriodPreset.last7).range(now).toQuery(), {'from': '2027-03-04', 'to': '2027-03-10'});
    expect(const HistoryFilters(preset: PeriodPreset.last30).range(now).toQuery(), {'from': '2027-02-09', 'to': '2027-03-10'});
    final custom = DateRange(DateTime(2027, 1, 1), DateTime(2027, 1, 31));
    expect(HistoryFilters(preset: PeriodPreset.custom, custom: custom).range(now), custom);
  });
}
