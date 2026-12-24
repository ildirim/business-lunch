import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../auth/data/auth_models.dart';

final devicesProvider = FutureProvider.autoDispose<List<RegisteredDevice>>((ref) => ref.read(authRepositoryProvider).devices());

final thisDeviceIdProvider = FutureProvider<String>((ref) => ref.read(deviceIdentityProvider).getOrCreate());
