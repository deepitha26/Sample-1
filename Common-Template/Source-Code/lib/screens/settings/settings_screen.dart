import 'package:material_ui/material_ui.dart';
import '../../app_state.dart';
import '../../core/constants/app_constants.dart';
import '../../widgets/common/language_toggle_pill.dart';

/// Complete Settings Page where every toggle immediately controls the real app:
/// Notifications ON/OFF, Sound ON/OFF, Mute, Silent Mode, Background Music ON/OFF,
/// Volume sliders, Language, Reduced Motion, Bilingual Labels, and Dark Theme.
class SettingsScreen extends StatelessWidget {
  final AppController controller;
  const SettingsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final s = controller.strings;
        final prefs = controller.prefs;

        return Scaffold(
          appBar: AppBar(title: Text(s.settingsTitle)),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Language
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(s.chooseLanguage, style: Theme.of(context).textTheme.titleMedium),
                        LanguageTogglePill(
                          current: prefs.language,
                          onSelected: controller.setLanguage,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Sound, Mute, Silent, Background Music & Volume
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          secondary: const Icon(Icons.volume_up_rounded),
                          title: Text(s.soundEnabledLabel),
                          value: prefs.soundEnabled,
                          onChanged: controller.setSoundEnabled,
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          secondary: const Icon(Icons.volume_off_rounded),
                          title: Text(s.muteLabel),
                          value: prefs.isMuted,
                          onChanged: controller.setMuted,
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          secondary: const Icon(Icons.do_not_disturb_on_rounded),
                          title: Text(s.silentModeLabel),
                          value: prefs.silentMode,
                          onChanged: controller.setSilentMode,
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          secondary: const Icon(Icons.library_music_rounded),
                          title: Text(s.bgMusicLabel),
                          value: prefs.backgroundMusicEnabled,
                          onChanged: controller.setBackgroundMusicEnabled,
                        ),
                        const Divider(height: 20),
                        Text(s.musicVolume, style: Theme.of(context).textTheme.titleMedium),
                        Slider(
                          value: prefs.musicVolume.clamp(0.0, AppConstants.maxSafeVolumeCap),
                          min: 0,
                          max: AppConstants.maxSafeVolumeCap,
                          onChanged: controller.setMusicVolume,
                        ),
                        Text(s.instrumentVolume, style: Theme.of(context).textTheme.titleMedium),
                        Slider(
                          value: prefs.instrumentVolume.clamp(0.0, AppConstants.maxSafeVolumeCap),
                          min: 0,
                          max: AppConstants.maxSafeVolumeCap,
                          onChanged: controller.setInstrumentVolume,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Notifications ON/OFF & Gentle Reminder Interval
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          secondary: const Icon(Icons.notifications_active_rounded),
                          title: Text(s.notificationsLabel),
                          subtitle: Text(s.notificationsDesc),
                          value: prefs.notificationsEnabled,
                          onChanged: controller.setNotificationsEnabled,
                        ),
                        if (prefs.notificationsEnabled) ...[
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: AppConstants.sessionReminderMinutesOptions
                                .where((m) => m > 0)
                                .map((m) => ChoiceChip(
                                      selected: prefs.sessionReminderMinutes == m,
                                      label: Text(s.minutesLabel(m)),
                                      onSelected: (_) => controller.setSessionReminderMinutes(m),
                                    ))
                                .toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Accessibility & Display
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(s.bilingualLabels),
                          value: prefs.showBilingualLabels,
                          onChanged: controller.setShowBilingualLabels,
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(s.reducedMotion),
                          value: prefs.reducedMotion,
                          onChanged: controller.setReducedMotion,
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(s.darkThemeLabel),
                          value: prefs.darkMode,
                          onChanged: controller.setDarkMode,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
