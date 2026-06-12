import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/services/app_service.dart';
import '../core/services/storage_service.dart';

final appServiceProvider = Provider<AppService>((ref) {
  return AppService();
});

final storageProvider = Provider<StorageService>((ref) {
  return StorageService();
});
