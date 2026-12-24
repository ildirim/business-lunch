import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers.dart';

/// App language. Azerbaijani by default; English and Russian are available. Persisted.
class LocaleController extends Notifier<Locale> {
  static const supported = [Locale('az'), Locale('en'), Locale('ru')];
  static const _key = 'app_locale';

  @override
  Locale build() {
    unawaited(_load());
    return supported.first;
  }

  Future<void> _load() async {
    final saved = await ref.read(keyValueStoreProvider).read(_key);
    final match = supported.where((l) => l.languageCode == saved);
    if (match.isNotEmpty) state = match.first;
  }

  Future<void> set(Locale locale) async {
    state = locale;
    await ref.read(keyValueStoreProvider).write(_key, locale.languageCode);
  }
}

final localeControllerProvider = NotifierProvider<LocaleController, Locale>(LocaleController.new);

/// Whether the onboarding carousel has been shown (null while loading).
class OnboardingController extends Notifier<bool?> {
  static const _key = 'onboarding_done';

  @override
  bool? build() {
    unawaited(ref.read(keyValueStoreProvider).read(_key).then((v) => state = v == '1'));
    return null;
  }

  Future<void> complete() async {
    state = true;
    await ref.read(keyValueStoreProvider).write(_key, '1');
  }
}

final onboardingControllerProvider = NotifierProvider<OnboardingController, bool?>(OnboardingController.new);
