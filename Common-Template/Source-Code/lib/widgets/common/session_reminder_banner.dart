import 'package:material_ui/material_ui.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';

class SessionReminderBanner extends StatelessWidget {
  final AppStrings strings;
  final VoidCallback onDismiss;

  const SessionReminderBanner({
    super.key,
    required this.strings,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.nightCard : AppColors.amberSoft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.amberAccent.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          const Icon(Icons.self_improvement_rounded, color: AppColors.amberAccent, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              strings.sessionBannerTitle,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          TextButton(
            onPressed: onDismiss,
            child: Text(strings.sessionBannerDismiss),
          ),
        ],
      ),
    );
  }
}
