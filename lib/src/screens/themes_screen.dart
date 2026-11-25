import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../state/app_settings.dart';
import '../themes/app_theme.dart';
import '../widgets/tree_art.dart';

/// Theme + wallpaper picker with live previews (the wallpaper preview is the
/// grace tree itself).
class ThemesScreen extends StatelessWidget {
  final AppSettings settings;

  const ThemesScreen({super.key, required this.settings});

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationScope.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(loc.t3('themesAndWallpapers'))),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Text(loc.t('theme'),
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: appThemes.map((t) {
              final selected = settings.themeId == t.id;
              return GestureDetector(
                onTap: () => settings.setTheme(t.id),
                child: Container(
                  width: 104,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: t.scaffold,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected
                          ? Theme.of(context).colorScheme.primary
                          : Colors.grey.withValues(alpha: 0.4),
                      width: selected ? 3 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                          radius: 18,
                          backgroundColor: t.seed,
                          child: selected
                              ? const Icon(Icons.check, color: Colors.white)
                              : null),
                      const SizedBox(height: 6),
                      Text(loc.t(t.nameKey),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 12,
                              color: t.dark ? Colors.white : Colors.black87)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Text(loc.t('wallpapers'),
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: wallpapers.map((w) {
              final selected = settings.wallpaperId == w.id;
              return GestureDetector(
                onTap: () => settings.setWallpaper(w.id),
                child: Container(
                  width: 128,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected
                          ? Theme.of(context).colorScheme.primary
                          : Colors.transparent,
                      width: selected ? 3 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(10)),
                        child: SizedBox(
                          height: 76,
                          width: double.infinity,
                          child: CustomPaint(painter: GraceTreePainter(w)),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(6),
                        child: Text(loc.t(w.nameKey),
                            style: const TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
