import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/session.dart';
import '../../core/widgets.dart';

sealed class RedeemState {
  const RedeemState();
}

class Scanning extends RedeemState {
  const Scanning();
}

class Checking extends RedeemState {
  const Checking();
}

class Served extends RedeemState {
  const Served({required this.guest, required this.menu, required this.items});
  final String guest;
  final String menu;
  final List<String> items;
}

class Refused extends RedeemState {
  const Refused(this.reason);
  final String reason;
}

final redeemProvider = NotifierProvider.autoDispose<RedeemNotifier, RedeemState>(
  RedeemNotifier.new,
);

class RedeemNotifier extends Notifier<RedeemState> {
  @override
  RedeemState build() => const Scanning();

  void scanNext() => state = const Scanning();

  /// The camera reports the same code many times a second; only the first one counts.
  Future<void> onCode(String text) async {
    if (state is! Scanning) return;
    if (!text.startsWith('BL1.')) {
      state = const Refused('This is not a Business Lunch code.');
      return;
    }
    state = const Checking();
    RedeemState result;
    try {
      final json = await ref
          .read(apiClientProvider)
          .post<Json>('/partner/redemptions', body: {'token': text});
      final menu = json['menu'] as Json;
      result = Served(
        guest: (json['user'] as Json)['fullName'] as String,
        menu: menu['name'] as String,
        items: [for (final item in menu['items'] as List) (item as Json)['name'] as String],
      );
    } on ApiException catch (error) {
      result = Refused(_explain(error));
    }
    if (ref.mounted) state = result;
  }

  String _explain(ApiException error) {
    if (error.code == 'QR_ALREADY_USED') {
      if (error.details case {'usedAt': final String usedAt}) {
        return 'This code was already used at ${formatDateTime(DateTime.parse(usedAt))}.';
      }
    }
    // The request may have arrived although the answer did not.
    if (!error.isRefusal) {
      return '${error.message}\nBefore you scan again, check History: '
          'the lunch may already be recorded.';
    }
    return error.message;
  }
}
