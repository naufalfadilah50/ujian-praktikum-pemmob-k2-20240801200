import 'package:flutter/material.dart';
import '../controllers/lost_item_controller.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

/// Page 4: Item Detail page showing characteristics, last-seen GPS coordinates, and Lost/Found toggle.
class LostItemDetailPage extends StatelessWidget {
  final int itemId;
  final LostItemController controller;
  final VoidCallback onToggleTheme;

  const LostItemDetailPage({
    super.key,
    required this.itemId,
    required this.controller,
    required this.onToggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppConstants.formatAppBarTitle(l10n.itemDetailTitle)),
        actions: [
          IconButton(
            tooltip: l10n.darkMode,
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: onToggleTheme,
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final item = controller.findById(itemId);
          if (item == null) {
            return Center(child: Text(l10n.noItemsYet));
          }

          final statusColor =
              item.isFound ? Colors.green.shade700 : Colors.deepPurple;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${l10n.reportId}: #${item.id}',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor.withAlpha(isDark ? 70 : 28),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: statusColor),
                              ),
                              child: Text(
                                item.isFound ? l10n.found : l10n.lost,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? (item.isFound
                                          ? Colors.green.shade200
                                          : Colors.purple.shade200)
                                      : statusColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        _DetailItem(
                          icon: Icons.inventory_2_outlined,
                          label: l10n.itemName,
                          value: item.itemName,
                        ),
                        const SizedBox(height: 14),
                        _DetailItem(
                          icon: Icons.description_outlined,
                          label: l10n.description,
                          value: item.description,
                        ),
                        const SizedBox(height: 14),
                        _DetailItem(
                          icon: Icons.info_outline,
                          label: l10n.itemStatus,
                          value: item.isFound ? l10n.found : l10n.lost,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_rounded,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${l10n.location} (${l10n.coordinatesLabel})',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 20),
                        Text(
                          '${l10n.latitude}: ${item.latitude.toStringAsFixed(6)}',
                          style: theme.textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${l10n.longitude}: ${item.longitude.toStringAsFixed(6)}',
                          style: theme.textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                ElevatedButton.icon(
                  key: const Key('detail_toggle_status_button'),
                  onPressed: () async {
                    await controller.toggleItemStatus(item.id);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.statusUpdatedSuccess)),
                      );
                    }
                  },
                  icon: Icon(
                    item.isFound
                        ? Icons.undo_rounded
                        : Icons.check_circle_rounded,
                  ),
                  label: Text(
                    item.isFound ? l10n.markAsLost : l10n.markAsFound,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade600,
                    side: BorderSide(color: Colors.red.shade400),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () async {
                    await controller.deleteItem(item.id);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.reportDeletedSuccess)),
                      );
                      Navigator.pop(context);
                    }
                  },
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.delete),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
