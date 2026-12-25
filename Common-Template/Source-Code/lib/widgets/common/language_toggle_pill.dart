import 'package:material_ui/material_ui.dart';
import '../../data/models/app_models.dart';

class LanguageTogglePill extends StatelessWidget {
  final AppLanguage current;
  final ValueChanged<AppLanguage> onSelected;

  const LanguageTogglePill({
    super.key,
    required this.current,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Language selector',
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: cs.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: AppLanguage.values.map((lang) {
            final selected = lang == current;
            return Semantics(
              button: true,
              selected: selected,
              label: lang.englishName,
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () => onSelected(lang),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  constraints: const BoxConstraints(minHeight: 44, minWidth: 64),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected ? cs.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Center(
                    child: Text(
                      lang == AppLanguage.en ? 'EN' : 'தமிழ்',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: selected ? cs.onPrimary : cs.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
