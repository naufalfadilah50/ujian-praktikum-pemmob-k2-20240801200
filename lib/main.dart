import 'package:flutter/material.dart';
import 'controllers/lost_item_controller.dart';
import 'l10n/app_localizations.dart';
import 'pages/lost_item_detail_page.dart';
import 'pages/lost_item_list_page.dart';
import 'pages/report_item_page.dart';
import 'pages/splash_page.dart';
import 'pages/summary_settings_page.dart';
import 'services/location_service.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const CampusLostAndFoundApp());
}

/// Root widget for Campus Lost & Found (Paket 3 Set B - NIM Genap #200).
class CampusLostAndFoundApp extends StatefulWidget {
  final LostItemController? controller;
  final LocationService? locationService;
  final String initialRoute;
  final Locale initialLocale;

  const CampusLostAndFoundApp({
    super.key,
    this.controller,
    this.locationService,
    this.initialRoute = '/',
    // NIM Genap default language: English (en)
    this.initialLocale = const Locale('en'),
  });

  @override
  State<CampusLostAndFoundApp> createState() => _CampusLostAndFoundAppState();
}

class _CampusLostAndFoundAppState extends State<CampusLostAndFoundApp> {
  late final LostItemController _controller;
  late final LocationService _locationService;
  late Locale _locale;
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? LostItemController();
    _locationService = widget.locationService ?? LocationService();
    _locale = widget.initialLocale;
    _controller.initialize();
  }

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  void _changeLocale(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Campus Lost & Found (#200)',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      locale: _locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      initialRoute: widget.initialRoute,
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':
            return MaterialPageRoute(
              builder: (_) => SplashPage(
                onToggleTheme: _toggleTheme,
              ),
            );
          case '/main':
            return MaterialPageRoute(
              builder: (_) => MainNavigationShell(
                controller: _controller,
                locationService: _locationService,
                onToggleTheme: _toggleTheme,
                onLocaleChanged: _changeLocale,
              ),
            );
          case '/report':
            return MaterialPageRoute(
              builder: (_) => ReportItemPage(
                controller: _controller,
                locationService: _locationService,
                standalone: true,
                onToggleTheme: _toggleTheme,
              ),
            );
          case '/detail':
            final itemId = settings.arguments as int;
            return MaterialPageRoute(
              builder: (_) => LostItemDetailPage(
                itemId: itemId,
                controller: _controller,
                onToggleTheme: _toggleTheme,
              ),
            );
          default:
            return MaterialPageRoute(
              builder: (_) => SplashPage(
                onToggleTheme: _toggleTheme,
              ),
            );
        }
      },
    );
  }
}

/// Main navigation shell using BottomNavigationBar (required for NIM Genap).
class MainNavigationShell extends StatefulWidget {
  final LostItemController controller;
  final LocationService locationService;
  final VoidCallback onToggleTheme;
  final ValueChanged<Locale> onLocaleChanged;

  const MainNavigationShell({
    super.key,
    required this.controller,
    required this.locationService,
    required this.onToggleTheme,
    required this.onLocaleChanged,
  });

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final List<String> tabTitles = [
      AppConstants.formatAppBarTitle(l10n.appTitle),
      AppConstants.formatAppBarTitle(l10n.reportItem),
      AppConstants.formatAppBarTitle(l10n.summaryTitle),
    ];

    final List<Widget> pages = [
      LostItemListPage(
        controller: widget.controller,
        onOpenReportForm: () {
          Navigator.pushNamed(context, '/report');
        },
      ),
      ReportItemPage(
        controller: widget.controller,
        locationService: widget.locationService,
        standalone: false,
        onSubmitted: () {
          setState(() {
            _selectedIndex = 0;
          });
        },
      ),
      SummarySettingsPage(
        controller: widget.controller,
        onLocaleChanged: widget.onLocaleChanged,
        onToggleTheme: widget.onToggleTheme,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(tabTitles[_selectedIndex]),
        actions: [
          IconButton(
            key: const Key('theme_toggle_button'),
            tooltip: l10n.darkMode,
            icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.extended(
              key: const Key('report_item_button'),
              onPressed: () {
                Navigator.pushNamed(context, '/report');
              },
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.reportItem),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        key: const Key('main_bottom_nav'),
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.list_alt_rounded),
            label: l10n.navItems,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.add_box_outlined),
            label: l10n.navReport,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.bar_chart_rounded),
            label: l10n.navSummary,
          ),
        ],
      ),
    );
  }
}
