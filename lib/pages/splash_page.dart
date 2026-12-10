import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

/// Page 1: Splash / Onboarding screen displaying NIM identity & entry button.
class SplashPage extends StatelessWidget {
  final VoidCallback onToggleTheme;

  const SplashPage({
    super.key,
    required this.onToggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppConstants.formatAppBarTitle(l10n.appTitle)),
        actions: [
          IconButton(
            tooltip: l10n.darkMode,
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: onToggleTheme,
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.deepPurple.shade800
                        : Colors.deepPurple.shade50,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.deepPurple,
                      width: 2.5,
                    ),
                  ),
                  child: Icon(
                    Icons.travel_explore_rounded,
                    size: 46,
                    color: isDark ? Colors.purple.shade200 : Colors.deepPurple,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  AppConstants.formatAppBarTitle(l10n.appTitle),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.purple.shade200 : Colors.deepPurple,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.splashSubtitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.badge_outlined,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              l10n.studentIdentity,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 20),
                        _IdentityRow(
                          label: l10n.studentNameLabel,
                          value: AppConstants.studentName,
                        ),
                        const SizedBox(height: 8),
                        _IdentityRow(
                          label: l10n.nimLabel,
                          value: AppConstants.studentNim,
                        ),
                        const SizedBox(height: 8),
                        _IdentityRow(
                          label: l10n.categoryLabel,
                          value: l10n.evenNim,
                        ),
                        const SizedBox(height: 8),
                        _IdentityRow(
                          label: l10n.packetLabel,
                          value: l10n.packetValue,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    key: const Key('enter_system_button'),
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, '/main');
                    },
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: Text(
                      l10n.enterSystem,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IdentityRow extends StatelessWidget {
  final String label;
  final String value;

  const _IdentityRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 115,
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const Text(': '),
        Expanded(
          child: Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
