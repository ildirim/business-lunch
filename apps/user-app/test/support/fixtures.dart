/// JSON payloads shaped like the real API responses.
abstract final class Fx {
  static Map<String, dynamic> user({String id = 'u1', String accountType = 'B2C', Map<String, dynamic>? company, bool emailVerified = true}) => {
    'id': id,
    'email': 'aysel@example.com',
    'phone': '+994501234567',
    'fullName': 'Aysel Məmmədova',
    'accountType': accountType,
    'status': 'ACTIVE',
    'emailVerifiedAt': emailVerified ? '2027-01-01T00:00:00.000Z' : null,
    'phoneVerifiedAt': null,
    'createdAt': '2027-01-01T00:00:00.000Z',
    'company': company,
    'companyEmployee': company == null ? null : {'id': 'e1', 'status': 'ACTIVE', 'allocationType': 'SPLIT_50_50'},
  };

  static Map<String, dynamic> tokens({String access = 'access-1', String refresh = 'refresh-1'}) => {
    'accessToken': access,
    'accessTokenExpiresIn': 900,
    'refreshToken': refresh,
    'refreshTokenExpiresAt': '2027-04-10T00:00:00.000Z',
  };

  static Map<String, dynamic> auth({Map<String, dynamic>? user, bool deviceBound = false}) => {
    'user': user ?? Fx.user(),
    'tokens': tokens(),
    'deviceBound': deviceBound,
  };

  static Map<String, dynamic> device({String id = 'd1', required String deviceId, String? revokedAt}) => {
    'id': id,
    'deviceId': deviceId,
    'platform': 'ANDROID',
    'model': 'Pixel 9',
    'boundAt': '2027-03-01T08:00:00.000Z',
    'revokedAt': revokedAt,
  };

  static Map<String, dynamic> context({bool active = true}) => {
    'hasActiveSubscription': active,
    'subscriptionId': active ? 's1' : null,
    'planId': active ? 'p1' : null,
    'planName': active ? 'Basic Monthly' : null,
  };

  static Map<String, dynamic> nearestBranch({String id = 'b1', String name = 'Nizami filialı'}) => {
    'id': id,
    'name': name,
    'addressLine': 'Nizami küç. 10',
    'city': 'Bakı',
    'district': null,
    'latitude': 40.3777,
    'longitude': 49.8920,
    'isLunchAvailable': true,
    'lunchStartTime': '12:00',
    'lunchEndTime': '15:00',
  };

  static Map<String, dynamic> restaurant({String id = 'r1', String name = 'Green Fork', int? distance = 120, int eligible = 2, bool serving = true}) => {
    'id': id,
    'name': name,
    'description': null,
    'logoUrl': null,
    'distanceMeters': distance,
    'nearestBranchId': 'b-$id',
    'nearestBranch': nearestBranch(id: 'b-$id'),
    'branchCount': 1,
    'hasEligibleMenus': eligible > 0,
    'eligibleMenuCount': eligible,
    'eligibleMenusAvailableNow': serving ? eligible : 0,
    'servingLunchNow': serving,
  };

  static Map<String, dynamic> page(List<Object?> items, {int page = 1, int totalPages = 1, int? total, Map<String, dynamic>? extra}) => {
    'items': items,
    'page': page,
    'pageSize': 20,
    'total': total ?? items.length,
    'totalPages': totalPages,
    ...?extra,
  };

  static Map<String, dynamic> menu({
    String id = 'm1',
    String name = 'Biznes nahar',
    bool eligible = true,
    bool available = true,
    String? reason,
    List<String>? reasons,
  }) => {
    'id': id,
    'branchId': 'b1',
    'name': name,
    'description': 'Şorba, isti yemək və salat',
    'imageUrl': null,
    'regularPrice': '14.9',
    'currency': 'AZN',
    'availableDays': [1, 2, 3, 4, 5],
    'startTime': '12:00',
    'endTime': '15:00',
    'validFrom': null,
    'validUntil': null,
    'items': [
      {'id': '$id-i1', 'name': 'Mərci şorbası', 'description': null, 'imageUrl': null, 'displayOrder': 1},
    ],
    'eligibility': {'eligible': eligible, 'reason': reason ?? (eligible ? null : 'NOT_IN_PLAN'), 'planName': 'Basic Monthly'},
    'availability': {
      'availableNow': available,
      'reasons': reasons ?? (available ? <String>[] : ['OUTSIDE_SERVING_HOURS']),
      'branchLocalTime': '13:00',
      'branchLocalDate': '2027-03-10',
    },
  };

  static Map<String, dynamic> branchDetail({String id = 'b1', List<Map<String, dynamic>> menus = const []}) => {
    'id': id,
    'restaurantId': 'r1',
    'name': 'Nizami filialı',
    'addressLine': 'Nizami küç. 10',
    'city': 'Bakı',
    'latitude': 40.3777,
    'longitude': 49.892,
    'phone': null,
    'timezone': 'Asia/Baku',
    'openingHours': [
      {'day': 1, 'open': '09:00', 'close': '22:00'},
    ],
    'isLunchAvailable': true,
    'lunchStartTime': '12:00',
    'lunchEndTime': '15:00',
    'distanceMeters': 90,
    'restaurant': {'id': 'r1', 'name': 'Green Fork', 'logoUrl': null},
    'eligibility': context(),
    'menus': menus,
  };

  static Map<String, dynamic> plan({
    String id = 'p1',
    String name = 'Basic Monthly',
    String price = '120',
    int? daily = 1,
    List<Map<String, dynamic>>? menus,
  }) => {
    'id': id,
    'name': name,
    'description': null,
    'price': price,
    'currency': 'AZN',
    'durationMonths': 1,
    'totalLunchLimit': null,
    'dailyLunchLimit': daily,
    'monthlyLunchLimit': 22,
    'isActive': true,
    'menuCount': menus?.length ?? 2,
    'menus': menus ?? const [],
  };

  static Map<String, dynamic> planMenu({String id = 'm1', String name = 'Biznes nahar', String restaurant = 'Green Fork'}) => {
    'id': id,
    'name': name,
    'description': null,
    'imageUrl': null,
    'regularPrice': '14.9',
    'currency': 'AZN',
    'branch': {
      'id': 'b1',
      'name': 'Nizami filialı',
      'city': 'Bakı',
      'restaurant': {'id': 'r-$restaurant', 'name': restaurant, 'logoUrl': null},
    },
  };

  static Map<String, dynamic> payment({String id = 'pay1', String status = 'PENDING', String? subscriptionId = 's2', String? checkoutUrl}) => {
    'id': id,
    'subscriptionId': subscriptionId,
    'provider': 'sandbox',
    'providerReference': 'sbx_1',
    'status': status,
    'amount': '120',
    'currency': 'AZN',
    'refundedAmount': '0',
    'checkoutUrl': checkoutUrl,
    'failureReason': null,
    'paidAt': null,
    'createdAt': '2027-03-10T10:00:00.000Z',
  };

  static Map<String, dynamic> subscription({
    String id = 's1',
    String status = 'ACTIVE',
    int? today = 1,
    int? month = 20,
    List<Map<String, dynamic>> payments = const [],
  }) => {
    'id': id,
    'planId': 'p1',
    'planName': 'Basic Monthly',
    'status': status,
    'allocationType': 'USER_PAYS_100',
    'durationMonths': 1,
    'dailyLunchLimit': 1,
    'monthlyLunchLimit': 22,
    'totalLunchLimit': null,
    'listPrice': '120',
    'discountAmount': '0',
    'totalPrice': '120',
    'userContribution': '120',
    'companyContribution': '0',
    'currency': 'AZN',
    'paymentStatus': status == 'ACTIVE' ? 'SUCCEEDED' : 'PENDING',
    'startsAt': status == 'ACTIVE' ? '2027-03-01T00:00:00.000Z' : null,
    'endsAt': status == 'ACTIVE' ? '2027-04-01T00:00:00.000Z' : null,
    'createdAt': '2027-03-01T00:00:00.000Z',
    'usage': status == 'ACTIVE'
        ? {
            'todayUtc': 0,
            'thisMonth': 2,
            'total': 2,
            'remaining': {'today': today, 'thisMonth': month, 'total': null},
          }
        : null,
    'payments': payments,
  };

  static Map<String, dynamic> qrToken({String tokenId = 'qt1', required DateTime expiresAt}) => {
    'tokenId': tokenId,
    'qrPayload': 'BLQR.opaque-$tokenId.sig',
    'expiresAt': expiresAt.toUtc().toIso8601String(),
    'ttlSeconds': 30,
    'branch': {'id': 'b1', 'name': 'Nizami filialı'},
    'menu': {'id': 'm1', 'name': 'Biznes nahar'},
    'distanceMeters': 42.5,
    'remaining': {'today': 1, 'thisMonth': 20, 'total': null},
  };

  static Map<String, dynamic> redemption({String id = 'x1', String restaurant = 'Green Fork', String date = '2027-03-10'}) => {
    'id': id,
    'transactionReference': 'BL-$id',
    'status': 'COMPLETED',
    'redemptionDate': '${date}T00:00:00.000Z',
    'redeemedAt': '${date}T09:15:00.000Z',
    'menuNameSnapshot': 'Biznes nahar',
    'regularPriceSnapshot': '14.9',
    'currency': 'AZN',
    'subscriptionId': 's1',
    'lunchMenuId': 'm1',
    'restaurant': {'id': 'r-$restaurant', 'name': restaurant, 'logoUrl': null},
    'branch': {'id': 'b1', 'name': 'Nizami filialı', 'addressLine': 'Nizami küç. 10', 'city': 'Bakı'},
  };
}
