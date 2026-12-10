import 'package:flutter/material.dart';
import '../controllers/lost_item_controller.dart';
import '../l10n/app_localizations.dart';
import '../services/location_service.dart';
import '../theme/app_theme.dart';

/// Page 3: Report Lost/Found Item Form with LBS campus coordinate capture.
class ReportItemPage extends StatefulWidget {
  final LostItemController controller;
  final LocationService locationService;
  final bool standalone;
  final VoidCallback? onToggleTheme;
  final VoidCallback? onSubmitted;

  const ReportItemPage({
    super.key,
    required this.controller,
    required this.locationService,
    this.standalone = false,
    this.onToggleTheme,
    this.onSubmitted,
  });

  @override
  State<ReportItemPage> createState() => _ReportItemPageState();
}

class _ReportItemPageState extends State<ReportItemPage> {
  final _formKey = GlobalKey<FormState>();
  final _itemNameController = TextEditingController();
  final _descriptionController = TextEditingController(
    text: 'NIM ${AppConstants.studentNim} - ',
  );

  double _latitude = LocationService.fallbackLatitude;
  double _longitude = LocationService.fallbackLongitude;
  bool _hasCapturedLocation = false;
  bool _isFetchingLocation = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _itemNameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _fetchIncidentLocation() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isFetchingLocation = true);

    final result = await widget.locationService.getCurrentLabLocation();

    if (!mounted) return;
    setState(() {
      _latitude = result.latitude;
      _longitude = result.longitude;
      _hasCapturedLocation = true;
      _isFetchingLocation = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.isFallback
              ? '${l10n.locationFallback} ($_latitude, $_longitude)'
              : '${l10n.locationCaptured} ($_latitude, $_longitude)',
        ),
      ),
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    final l10n = AppLocalizations.of(context)!;
    setState(() => _isSubmitting = true);

    bool apiOk = false;
    try {
      if (!_hasCapturedLocation) {
        final result = await widget.locationService.getCurrentLabLocation();
        _latitude = result.latitude;
        _longitude = result.longitude;
        _hasCapturedLocation = true;
      }

      apiOk = await widget.controller.addItem(
        itemName: _itemNameController.text,
        description: _descriptionController.text,
        latitude: _latitude,
        longitude: _longitude,
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(apiOk ? l10n.reportAddedSuccess : l10n.apiError),
      ),
    );

    _itemNameController.clear();
    _descriptionController.text = 'NIM ${AppConstants.studentNim} - ';

    if (widget.standalone) {
      Navigator.pop(context);
    } else {
      widget.onSubmitted?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final body = SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.reportItem,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('item_name_field'),
                      controller: _itemNameController,
                      decoration: InputDecoration(
                        labelText: l10n.itemName,
                        hintText: l10n.enterItemName,
                        prefixIcon: const Icon(Icons.inventory_2_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return l10n.itemNameRequired;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    // NIM Genap POST rule: include NIM in description/notes column.
                    TextFormField(
                      key: const Key('description_field'),
                      controller: _descriptionController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: l10n.description,
                        hintText: l10n.enterDescription,
                        prefixIcon: const Icon(Icons.description_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return l10n.descriptionRequired;
                        }
                        if (!value.contains(AppConstants.studentNim)) {
                          return l10n.nimRequiredInDescription;
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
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
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _CoordBadge(
                            label: l10n.latitude,
                            value: _latitude.toStringAsFixed(6),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _CoordBadge(
                            label: l10n.longitude,
                            value: _longitude.toStringAsFixed(6),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        key: const Key('get_location_button'),
                        onPressed:
                            _isFetchingLocation ? null : _fetchIncidentLocation,
                        icon: _isFetchingLocation
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.my_location_rounded),
                        label: Text(
                          _isFetchingLocation
                              ? l10n.fetchingLocation
                              : l10n.getIncidentLocation,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              key: const Key('submit_report_button'),
              onPressed: _isSubmitting ? null : _submitForm,
              icon: _isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send_rounded),
              label: Text(
                l10n.submitReport,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );

    if (!widget.standalone) {
      return body;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(AppConstants.formatAppBarTitle(l10n.reportItem)),
        actions: [
          if (widget.onToggleTheme != null)
            IconButton(
              tooltip: l10n.darkMode,
              icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
              onPressed: widget.onToggleTheme,
            ),
        ],
      ),
      body: body,
    );
  }
}

class _CoordBadge extends StatelessWidget {
  final String label;
  final String value;

  const _CoordBadge({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withAlpha(20),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.colorScheme.primary.withAlpha(90)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
