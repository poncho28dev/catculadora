import '../entities/app_settings.dart';

/// Contrato de persistencia local de preferencias de la aplicación.
abstract interface class SettingsRepository {
  AppSettings load();
  Future<void> save(AppSettings settings);
}
