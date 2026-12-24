/// JSON payloads shaped like the real partner API responses.
abstract final class Fx {
  static const ownerPerms = ['redemptions:create', 'redemptions:read', 'menus:read', 'reports:read', 'staff:read', 'branches:operate'];
  static const cashierPerms = ['redemptions:create', 'redemptions:read', 'menus:read'];

  static Map<String, dynamic> staff({String role = 'MANAGER', List<String>? permissions, List<Map<String, dynamic>>? branches}) => {
    'id': 's1',
    'fullName': 'Elvin Quliyev',
    'phone': '+994501112233',
    'email': 'elvin@greenfork.example',
    'role': role,
    'restaurant': {'id': 'r1', 'name': 'Green Fork', 'logoUrl': null},
    'branches': branches ?? [assigned()],
    'permissions': permissions ?? (role == 'CASHIER' ? cashierPerms : ownerPerms),
  };

  static Map<String, dynamic> assigned({String id = 'b1', String name = 'Nizami filialı'}) => {
    'id': id,
    'name': name,
    'addressLine': 'Nizami küç. 10',
    'city': 'Bakı',
    'status': 'ACTIVE',
  };

  static Map<String, dynamic> login({Map<String, dynamic>? staff}) => {
    'tokens': {'accessToken': 'access-1', 'accessTokenExpiresIn': 900, 'refreshToken': 'refresh-1', 'refreshTokenExpiresAt': '2027-04-10T00:00:00.000Z'},
    'staff': staff ?? Fx.staff(),
  };

  static Map<String, dynamic> branch({String id = 'b1', String name = 'Nizami filialı', bool lunch = true}) => {
    'id': id,
    'restaurantId': 'r1',
    'name': name,
    'addressLine': 'Nizami küç. 10',
    'city': 'Bakı',
    'district': null,
    'postalCode': null,
    'latitude': 40.3777,
    'longitude': 49.892,
    'phone': '+994124445566',
    'timezone': 'Asia/Baku',
    'openingHours': [
      {'day': 1, 'open': '09:00', 'close': '22:00'},
    ],
    'isLunchAvailable': lunch,
    'lunchStartTime': '12:00',
    'lunchEndTime': '15:00',
    'status': 'ACTIVE',
    'createdAt': '2027-01-01T00:00:00.000Z',
    'updatedAt': '2027-01-01T00:00:00.000Z',
  };

  static Map<String, dynamic> menu({String id = 'm1', String name = 'Biznes nahar', bool available = true}) => {
    'id': id,
    'branchId': 'b1',
    'name': name,
    'description': 'Şorba, isti yemək və salat',
    'imageUrl': null,
    'regularPrice': '14.9',
    'restaurantPayoutAmount': '9.5',
    'currency': 'AZN',
    'availableDays': [1, 2, 3, 4, 5],
    'startTime': '12:00',
    'endTime': '15:00',
    'status': 'ACTIVE',
    'validFrom': null,
    'validUntil': null,
    'items': [
      {'id': '$id-i1', 'name': 'Mərci şorbası', 'description': null, 'displayOrder': 1},
      {'id': '$id-i2', 'name': 'Toyuq plov', 'description': null, 'displayOrder': 2},
    ],
    'availability': {
      'availableNow': available,
      'reasons': available ? <String>[] : ['OUTSIDE_SERVING_HOURS'],
      'branchLocalTime': '13:00',
    },
  };

  static Map<String, dynamic> verification({String verificationId = 'v1', required DateTime expiresAt}) => {
    'status': 'VERIFIED',
    'verificationId': verificationId,
    'verificationExpiresAt': expiresAt.toUtc().toIso8601String(),
    'tokenId': 't1',
    'expiresAt': expiresAt.toUtc().toIso8601String(),
    'customer': {'displayName': 'Aysel M.'},
    'restaurant': {'id': 'r1', 'name': 'Green Fork'},
    'menu': {
      'id': 'm1',
      'name': 'Biznes nahar',
      'description': 'Şorba, isti yemək və salat',
      'regularPrice': '14.9',
      'currency': 'AZN',
      'items': [
        {'id': 'i1', 'name': 'Mərci şorbası', 'description': null},
        {'id': 'i2', 'name': 'Toyuq plov', 'description': null},
      ],
    },
    'branch': {'id': 'b1', 'name': 'Nizami filialı'},
    'subscription': {'planName': 'Basic Monthly', 'endsAt': '2027-04-01T00:00:00.000Z'},
    'remaining': {'today': 1, 'thisMonth': 20, 'total': null},
  };

  static Map<String, dynamic> confirmation({bool replayed = false}) => {
    'status': 'REDEEMED',
    'replayed': replayed,
    'redemption': {
      'id': 'x1',
      'transactionReference': 'BL-20270310-ABCDE12345',
      'status': 'COMPLETED',
      'redemptionDate': '2027-03-10T00:00:00.000Z',
      'redeemedAt': '2027-03-10T09:15:00.000Z',
      'restaurantPayoutAmountSnapshot': '9.5',
      'regularPriceSnapshot': '14.9',
      'currency': 'AZN',
      'menuNameSnapshot': 'Biznes nahar',
      'restaurant': {'id': 'r1', 'name': 'Green Fork'},
      'branch': {'id': 'b1', 'name': 'Nizami filialı'},
    },
  };

  static Map<String, dynamic> redemption({String id = 'x1', String menu = 'Biznes nahar', String status = 'COMPLETED'}) => {
    'id': id,
    'transactionReference': 'BL-$id',
    'status': status,
    'redemptionDate': '2027-03-10T00:00:00.000Z',
    'redeemedAt': '2027-03-10T09:15:00.000Z',
    'restaurantPayoutAmountSnapshot': '9.5',
    'regularPriceSnapshot': '14.9',
    'currency': 'AZN',
    'menuNameSnapshot': menu,
    'lunchMenuId': 'm1',
    'cancelledAt': null,
    'cancellationReason': null,
    'restaurant': {'id': 'r1', 'name': 'Green Fork'},
    'branch': {'id': 'b1', 'name': 'Nizami filialı'},
    'user': {'displayName': 'Aysel M.'},
    'staff': {'id': 's1', 'fullName': 'Elvin Quliyev'},
  };

  static Map<String, dynamic> page(List<Object?> items, {int page = 1, int totalPages = 1, int? total}) => {
    'items': items,
    'page': page,
    'pageSize': 20,
    'total': total ?? items.length,
    'totalPages': totalPages,
  };

  static Map<String, dynamic> statistics({
    int completed = 12,
    String payout = '114',
    List<Map<String, dynamic>> byDay = const [],
    List<Map<String, dynamic>> topMenus = const [],
  }) => {
    'totals': {
      'completed': completed,
      'cancelled': 1,
      'payableByCurrency': [
        {'currency': 'AZN', 'count': completed, 'payoutAmount': payout, 'regularPriceValue': '178.8'},
      ],
    },
    'byRestaurant': const [],
    'byDay': byDay,
    'topMenus': topMenus,
  };

  static Map<String, dynamic> activity({int verified = 14, int rejected = 3, int confirmRejected = 1, int pending = 2, List<Map<String, dynamic>>? byCode}) => {
    'scans': {'verified': verified, 'rejected': rejected, 'confirmed': 12, 'confirmRejected': confirmRejected},
    'failedByCode':
        byCode ??
        [
          {'code': 'QR_EXPIRED', 'count': 2},
          {'code': 'QR_ALREADY_USED', 'count': 2},
        ],
    'pendingConfirmations': pending,
  };

  static Map<String, dynamic> staffMember({String id = 's2', String name = 'Nigar Əliyeva', String role = 'CASHIER'}) => {
    'id': id,
    'fullName': name,
    'phone': '+994507778899',
    'email': null,
    'role': role,
    'status': 'ACTIVE',
    'lastLoginAt': '2027-03-10T08:00:00.000Z',
    'createdAt': '2027-01-01T00:00:00.000Z',
    'branches': [
      {'id': 'b1', 'name': 'Nizami filialı'},
    ],
  };
}

/// A syntactically valid Business Lunch QR payload (the server alone decides whether it is genuine).
const qrPayload =
    'BLQR.eyJ2IjoxLCJ0aWQiOiIwZjhmYWQ1Yi1kOWNiLTQ2OWYtYTE2NS03MDg2NzcyODk1MGUiLCJuIjoibm9uY2UiLCJleHAiOjQxMDI0NDQ4MDB9.c2lnbmF0dXJlLXNpZ25hdHVyZQ';
