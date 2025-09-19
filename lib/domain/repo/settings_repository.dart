
import '../entities/app_settings.dart';

abstract class SettingsRepository {
  Future<AppSettings> getSettings();

  Future<void> saveSettings({required AppSettings settings});

  Future<void> resetSettings();
}