import 'package:flutter/material.dart';
import '../controllers/lost_item_controller.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

/// Page 5: Summary & Settings (Lost vs Found counts, EN/ID switcher, Theme & Student Profile).
class SummarySettingsPage extends StatelessWidget {
  final LostItemController controller;
  final ValueChanged<Locale> onLocaleChanged;
  final VoidCallback onToggleTheme;

  const SummarySettingsPage({
    super.key,
    required this.controller,
    required this.onLocaleChanged,
    required this.onToggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final currentLocale = Localizations.localeOf(context);

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final total = controller.totalCount;
        final lost = controller.lostCount;
        final found = controller.foundCount;
        final foundRatio = total == 0 ? 0.0 : found / total;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Summary Card
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.summaryTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _StatBox(
                              title: l10n.totalReports,
                              value: '$total',
                              color: Colors.purple,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _StatBox(
                              title: l10n.lost,
                              value: '$lost',
                              color: Colors.deepPurple,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _StatBox(
                              title: l10n.found,
                              value: '$found',
                              color: Colors.green.shade700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: foundRatio,
                          minHeight: 10,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${(foundRatio * 100).toStringAsFixed(0)}% ${l10n.found}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Language Switcher Card (EN / ID)
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.language_rounded,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            l10n.language,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ChoiceChip(
                              key: const Key('lang_en_chip'),
                              label: Center(child: Text(l10n.english)),
                              selected: currentLocale.languageCode == 'en',
                              onSelected: (_) =>
                                  onLocaleChanged(const Locale('en')),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ChoiceChip(
                              key: const Key('lang_id_chip'),
                              label: Center(child: Text(l10n.indonesian)),
                              selected: currentLocale.languageCode == 'id',
                              onSelected: (_) =>
                                  onLocaleChanged(const Locale('id')),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Theme & Sync Controls Card
              Card(
                margin: EdgeInsets.zero,
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: Icon(
                        isDarkMode ? Icons.dark_mode : Icons.light_mode,
                        color: theme.colorScheme.primary,
                      ),
                      title: Text(l10n.darkMode),
                      subtitle: Text(
                        isDarkMode ? l10n.darkMode : l10n.lightMode,
                      ),
                      value: isDarkMode,
                      onChanged: (_) => onToggleTheme(),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(
                        Icons.sync_rounded,
                        color: theme.colorScheme.primary,
                      ),
                      title: Text(l10n.syncFromApi),
                      trailing: controller.isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.chevron_right),
                      onTap: controller.isLoading
                          ? null
                          : () async {
                              final ok = await controller.syncFromApi();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      ok ? l10n.dataSyncedSuccess : l10n.apiError,
                                    ),
                                  ),
                                );
                              }
                            },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Student Profile Card
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: theme.colorScheme.primary,
                            foregroundColor: Colors.white,
                            child: const Text('MN'),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.studentProfile,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                                Text(
                                  AppConstants.studentName,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 22),
                      _ProfileLine(
                        label: l10n.nimLabel,
                        value: AppConstants.studentNim,
                      ),
                      const SizedBox(height: 6),
                      _ProfileLine(
                        label: l10n.categoryLabel,
                        value: l10n.evenNim,
                      ),
                      const SizedBox(height: 6),
                      _ProfileLine(
                        label: l10n.packetLabel,
                        value: l10n.packetValue,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatBox extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _StatBox({
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withAlpha(isDark ? 65 : 24),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(140)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.purple.shade100 : color,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _ProfileLine extends StatelessWidget {
  final String label;
  final String value;

  const _ProfileLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        Text(
          value,
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
