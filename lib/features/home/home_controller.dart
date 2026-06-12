import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/app_info.dart';
import '../../providers/providers.dart';

final homeControllerProvider =
    AsyncNotifierProvider<HomeController, List<AppInfo>>(HomeController.new);

class HomeController extends AsyncNotifier<List<AppInfo>> {
  @override
  Future<List<AppInfo>> build() async {
    final appService = ref.read(appServiceProvider);

    final storage = ref.read(storageProvider);

    final apps = await appService.getApps();

    final favorites = await storage.getFavorites();

    for (final app in apps) {
      app.favorite = favorites.contains(app.packageName);

      app.usageCount = await storage.getUsage(app.packageName);
    }

    apps.sort(_sortApps);

    return apps;
  }

  int _sortApps(AppInfo a, AppInfo b) {
    if (a.favorite && !b.favorite) {
      return -1;
    }

    if (!a.favorite && b.favorite) {
      return 1;
    }

    return b.usageCount.compareTo(a.usageCount);
  }

  Future<void> launchApp(AppInfo app) async {
    final appService = ref.read(appServiceProvider);

    await appService.launch(app.packageName);
  }
}
