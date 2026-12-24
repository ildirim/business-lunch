import 'dart:convert';

import 'package:business_lunch_partner/features/scanner/data/qr_code_precheck.dart';
import 'package:flutter_test/flutter_test.dart';

String code({required int exp, String tid = 'token-1', String prefix = 'BLQR'}) {
  final payload = base64Url.encode(utf8.encode(jsonEncode({'v': 1, 'tid': tid, 'n': 'nonce-nonce-nonce-1', 'exp': exp}))).replaceAll('=', '');
  return '$prefix.$payload.c2lnbmF0dXJl';
}

void main() {
  const precheck = QrCodePrecheck();
  final now = DateTime.utc(2026, 1, 15, 12);
  final nowSeconds = now.millisecondsSinceEpoch ~/ 1000;

  test('accepts a well-formed, unexpired code', () {
    final result = precheck.check(code(exp: nowSeconds + 60), now: now);
    expect(result, isA<QrPrecheckAccepted>());
    expect((result as QrPrecheckAccepted).expiresAt, now.add(const Duration(seconds: 60)));
  });

  test('tolerates small clock skew', () {
    expect(precheck.check(code(exp: nowSeconds - 3), now: now), isA<QrPrecheckAccepted>());
  });

  test('rejects expired codes', () {
    final result = precheck.check(code(exp: nowSeconds - 30), now: now);
    expect((result as QrPrecheckRejected).reason, QrPrecheckFailure.expired);
  });

  test('rejects codes from other issuers', () {
    for (final value in [null, '', 'https://example.com', code(exp: nowSeconds + 60, prefix: 'XXXX')]) {
      expect((precheck.check(value, now: now) as QrPrecheckRejected).reason, QrPrecheckFailure.notPlatformCode);
    }
  });

  test('rejects malformed payloads', () {
    for (final value in ['BLQR.%%%.sig', 'BLQR.bm90LWpzb24.sig', 'BLQR.${base64Url.encode(utf8.encode('{"exp":"soon"}'))}.sig'.replaceAll('=', '')]) {
      expect((precheck.check(value, now: now) as QrPrecheckRejected).reason, QrPrecheckFailure.malformed);
    }
  });
}
