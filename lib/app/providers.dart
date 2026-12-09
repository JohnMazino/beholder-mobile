import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../core/discovery/mdns_discovery.dart';
import '../core/models/server_profile.dart';
import '../core/storage/app_database.dart';
import '../core/storage/server_repository.dart';
import '../core/storage/settings_repository.dart';
import '../core/storage/token_store.dart';
import 'connection_controller.dart';
import 'theme_controller.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final tokenStoreProvider = Provider<TokenStore>((ref) => SecureTokenStore());

final serverRepositoryProvider = Provider<ServerRepository>((ref) {
  return ServerRepository(
    ref.watch(databaseProvider),
    ref.watch(tokenStoreProvider),
  );
});

final mdnsDiscoveryProvider = Provider<MdnsDiscovery>((ref) => MdnsDiscovery());

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(ref.watch(databaseProvider));
});

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

final serverListProvider = StreamProvider<List<ServerProfile>>((ref) {
  return ref.watch(serverRepositoryProvider).watchServers();
});

final alertsProvider = StreamProvider.family<List<AlertRecord>, String>((
  ref,
  serverId,
) {
  return ref.watch(serverRepositoryProvider).watchAlerts(serverId);
});

final connectionControllerProvider =
    NotifierProvider<ConnectionController, ConnectionState>(
      ConnectionController.new,
    );
