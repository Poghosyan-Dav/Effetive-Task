
import '../../entities/app_settings.dart';

abstract class SettingsLocalDataSource {
  Future<AppSettings> getSettings();
  Future<void> saveSettings({required AppSettings settings});
  Future<void> resetSettings();
}