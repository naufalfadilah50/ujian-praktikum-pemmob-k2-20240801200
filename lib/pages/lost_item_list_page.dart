import 'package:flutter/material.dart';
import '../controllers/lost_item_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/lost_item.dart';

enum _ItemFilter { all, lost, found }

/// Page 2: Main Lost & Found Item List using ListView with bordered Cards (NIM Genap).
class LostItemListPage extends StatefulWidget {
  final LostItemController controller;
  final VoidCallback onOpenReportForm;

  const LostItemListPage({
    super.key,
    required this.controller,
    required this.onOpenReportForm,
  });

  @override
  State<LostItemListPage> createState() => _LostItemListPageState();
}

class _LostItemListPageState extends State<LostItemListPage> {
  _ItemFilter _selectedFilter = _ItemFilter.all;

  Future<void> _confirmAndDelete(BuildContext context, LostItem item) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.confirmDeleteTitle),
        content: Text('${l10n.confirmDeleteMessage}\n\n"${item.itemName}"'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await widget.controller.deleteItem(item.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.reportDeletedSuccess)),
        );
      }
    }
  }

  List<LostItem> _getVisibleItems() {
    switch (_selectedFilter) {
      case _ItemFilter.lost:
        return widget.controller.lostItems;
      case _ItemFilter.found:
        return widget.controller.foundItems;
      case _ItemFilter.all:
        return widget.controller.items;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final visibleItems = _getVisibleItems();

        return Column(
          children: [
            // Status filter & counter row
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              child: Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: Center(
                        child: Text(
                          '${l10n.filterAll} (${widget.controller.totalCount})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      selected: _selectedFilter == _ItemFilter.all,
                      onSelected: (_) =>
                          setState(() => _selectedFilter = _ItemFilter.all),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: ChoiceChip(
                      label: Center(
                        child: Text(
                          '${l10n.lost} (${widget.controller.lostCount})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      selected: _selectedFilter == _ItemFilter.lost,
                      onSelected: (_) =>
                          setState(() => _selectedFilter = _ItemFilter.lost),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: ChoiceChip(
                      label: Center(
                        child: Text(
                          '${l10n.found} (${widget.controller.foundCount})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      selected: _selectedFilter == _ItemFilter.found,
                      onSelected: (_) =>
                          setState(() => _selectedFilter = _ItemFilter.found),
                    ),
                  ),
                ],
              ),
            ),
            if (widget.controller.isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: LinearProgressIndicator(),
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  final ok = await widget.controller.syncFromApi();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(ok ? l10n.dataSyncedSuccess : l10n.apiError),
                      ),
                    );
                  }
                },
                child: visibleItems.isEmpty && !widget.controller.isLoading
                    ? ListView(
                        children: [
                          const SizedBox(height: 80),
                          Icon(
                            Icons.search_off_rounded,
                            size: 64,
                            color: theme.colorScheme.primary.withAlpha(140),
                          ),
                          const SizedBox(height: 12),
                          Center(
                            child: Text(
                              l10n.noItemsYet,
                              style: theme.textTheme.bodyLarge,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Center(
                            child: ElevatedButton.icon(
                              onPressed: widget.onOpenReportForm,
                              icon: const Icon(Icons.add),
                              label: Text(l10n.reportItem),
                            ),
                          ),
                        ],
                      )
                    : ListView.builder(
                        key: const Key('lost_item_list_view'),
                        padding: const EdgeInsets.only(top: 4, bottom: 88),
                        itemCount: visibleItems.length,
                        itemBuilder: (context, index) {
                          final item = visibleItems[index];
                          return _LostItemCard(
                            item: item,
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                '/detail',
                                arguments: item.id,
                              );
                            },
                            onToggleStatus: () async {
                              await widget.controller.toggleItemStatus(item.id);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(l10n.statusUpdatedSuccess),
                                  ),
                                );
                              }
                            },
                            onDelete: () => _confirmAndDelete(context, item),
                          );
                        },
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _LostItemCard extends StatelessWidget {
  final LostItem item;
  final VoidCallback onTap;
  final VoidCallback onToggleStatus;
  final VoidCallback onDelete;

  const _LostItemCard({
    required this.item,
    required this.onTap,
    required this.onToggleStatus,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final statusColor = item.isFound ? Colors.green.shade700 : Colors.deepPurple;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isDark ? Colors.purple.shade300 : Colors.deepPurple.shade200,
          width: 1.5,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    backgroundColor: isDark
                        ? Colors.deepPurple.shade800
                        : Colors.deepPurple.shade50,
                    foregroundColor:
                        isDark ? Colors.purple.shade200 : Colors.deepPurple,
                    child: Icon(
                      item.isFound
                          ? Icons.check_circle_rounded
                          : Icons.help_outline_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.itemName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.delete,
                    icon: Icon(Icons.delete_outline, color: Colors.red.shade400),
                    onPressed: onDelete,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withAlpha(isDark ? 70 : 28),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: statusColor.withAlpha(160)),
                    ),
                    child: Text(
                      item.isFound ? l10n.found : l10n.lost,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? (item.isFound
                                ? Colors.green.shade200
                                : Colors.purple.shade200)
                            : statusColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.location_on_outlined,
                    size: 14,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    child: Text(
                      '${item.latitude.toStringAsFixed(4)}, ${item.longitude.toStringAsFixed(4)}',
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    key: Key('toggle_status_button_${item.id}'),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: onToggleStatus,
                    icon: Icon(
                      item.isFound ? Icons.undo_rounded : Icons.check_rounded,
                      size: 16,
                    ),
                    label: Text(
                      item.isFound ? l10n.markAsLost : l10n.markAsFound,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
