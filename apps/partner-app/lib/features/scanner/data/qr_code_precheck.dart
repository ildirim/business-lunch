import 'dart:convert';

/// Why a scanned code was rejected before contacting the server.
enum QrPrecheckFailure { notPlatformCode, malformed, expired }

sealed class QrPrecheckResult {
  const QrPrecheckResult();
}

final class QrPrecheckAccepted extends QrPrecheckResult {
  const QrPrecheckAccepted({required this.rawValue, required this.expiresAt});

  /// The exact string to submit to the backend for verification and redemption.
  final String rawValue;
  final DateTime expiresAt;
}

final class QrPrecheckRejected extends QrPrecheckResult {
  const QrPrecheckRejected(this.reason);

  final QrPrecheckFailure reason;
}

/// Offline sanity check of a scanned lunch QR code (`BLQR.<payload>.<signature>`).
///
/// It only filters out codes that can never be valid (other apps' QR codes, truncated scans,
/// clearly expired codes) to give staff instant feedback. It does **not** verify the signature:
/// the signing secret never leaves the server, which remains the only authority on validity,
/// single use and plan eligibility.
class QrCodePrecheck {
  const QrCodePrecheck({this.clockSkew = const Duration(seconds: 5)});

  static const _prefix = 'BLQR';
  static final _base64Url = RegExp(r'^[A-Za-z0-9_-]+$');

  final Duration clockSkew;

  QrPrecheckResult check(String? raw, {DateTime? now}) {
    final value = raw?.trim() ?? '';
    final parts = value.split('.');
    if (parts.length != 3 || parts[0] != _prefix) {
      return const QrPrecheckRejected(QrPrecheckFailure.notPlatformCode);
    }
    if (value.length > 1024 || !_base64Url.hasMatch(parts[1]) || !_base64Url.hasMatch(parts[2])) {
      return const QrPrecheckRejected(QrPrecheckFailure.malformed);
    }

    final Object? payload;
    try {
      payload = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))));
    } on FormatException {
      return const QrPrecheckRejected(QrPrecheckFailure.malformed);
    }
    if (payload is! Map || payload['exp'] is! num || payload['tid'] is! String) {
      return const QrPrecheckRejected(QrPrecheckFailure.malformed);
    }

    final expiresAt = DateTime.fromMillisecondsSinceEpoch((payload['exp'] as num).toInt() * 1000, isUtc: true);
    if (expiresAt.add(clockSkew).isBefore((now ?? DateTime.now()).toUtc())) {
      return const QrPrecheckRejected(QrPrecheckFailure.expired);
    }
    return QrPrecheckAccepted(rawValue: value, expiresAt: expiresAt);
  }
}
