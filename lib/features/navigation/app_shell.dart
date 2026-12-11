import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/services/app_usage_store.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_brand_mark.dart';
import '../auth/auth_controller.dart';
import '../community/community_screen.dart';
import '../directory/data/directory_store.dart';
import '../explore/explore_screen.dart';
import '../home/home_screen.dart';
import '../modules/module_placeholder_screen.dart';
import '../profile/profile_screen.dart';
import '../suggestions/data/published_content_store.dart';
import '../suggestions/data/suggestion_repository.dart';
import '../suggestions/data/suggestion_store.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    required this.themeMode,
    required this.colorPalette,
    required this.locale,
    required this.directoryStore,
    required this.usageStore,
    required this.authController,
    required this.suggestionStore,
    required this.contentStore,
    required this.onThemeModeChanged,
    required this.onColorPaletteChanged,
    required this.onLocaleChanged,
    this.suggestionRepository,
    super.key,
  });

  final ThemeMode themeMode;
  final AppColorPalette colorPalette;
  final Locale locale;
  final DirectoryStore directoryStore;
  final AppUsageStore usageStore;
  final AuthController authController;
  final SuggestionStore suggestionStore;
  final SuggestionRepository? suggestionRepository;
  final PublishedContentStore contentStore;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ValueChanged<AppColorPalette> onColorPaletteChanged;
  final ValueChanged<Locale> onLocaleChanged;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    widget.contentStore.addListener(_contentChanged);
  }

  @override
  void dispose() {
    widget.contentStore.removeListener(_contentChanged);
    super.dispose();
  }

  void _contentChanged() {
    if (mounted) setState(() {});
  }

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final destinations = [
      (
        label: l10n.text('home'),
        icon: Icons.home_outlined,
        selected: Icons.home,
      ),
      (
        label: l10n.text('tabang'),
        icon: Icons.volunteer_activism_outlined,
        selected: Icons.volunteer_activism,
      ),
      (
        label: l10n.text('explore'),
        icon: Icons.explore_outlined,
        selected: Icons.explore,
      ),
      (
        label: l10n.text('community'),
        icon: Icons.groups_outlined,
        selected: Icons.groups,
      ),
      (
        label: l10n.text('profile'),
        icon: Icons.person_outline,
        selected: Icons.person,
      ),
    ];
    final pages = [
      HomeScreen(
        onTabSelected: _selectTab,
        directoryStore: widget.directoryStore,
        usageStore: widget.usageStore,
        contentStore: widget.contentStore,
      ),
      ModulePlaceholderScreen(
        module: AppModule.tabang,
        directoryStore: widget.directoryStore,
      ),
      ExploreScreen(
        usageStore: widget.usageStore,
        contentStore: widget.contentStore,
      ),
      CommunityScreen(
        directoryStore: widget.directoryStore,
        contentStore: widget.contentStore,
      ),
      ProfileScreen(
        themeMode: widget.themeMode,
        colorPalette: widget.colorPalette,
        locale: widget.locale,
        directoryStore: widget.directoryStore,
        authController: widget.authController,
        suggestionStore: widget.suggestionStore,
        suggestionRepository: widget.suggestionRepository,
        onThemeModeChanged: widget.onThemeModeChanged,
        onColorPaletteChanged: widget.onColorPaletteChanged,
        onLocaleChanged: widget.onLocaleChanged,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final useRail = constraints.maxWidth >= 840;
        final content = IndexedStack(index: _selectedIndex, children: pages);

        return Scaffold(
          body: useRail
              ? Row(
                  children: [
                    SafeArea(
                      child: NavigationRail(
                        selectedIndex: _selectedIndex,
                        onDestinationSelected: _selectTab,
                        extended: constraints.maxWidth >= 1180,
                        minWidth: 88,
                        minExtendedWidth: 220,
                        leading: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: AppBrandMark(size: 48),
                        ),
                        destinations: [
                          for (final destination in destinations)
                            NavigationRailDestination(
                              icon: Icon(destination.icon),
                              selectedIcon: Icon(destination.selected),
                              label: Text(destination.label),
                            ),
                        ],
                      ),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: content),
                  ],
                )
              : content,
          bottomNavigationBar: useRail
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _selectTab,
                  destinations: [
                    for (final destination in destinations)
                      NavigationDestination(
                        icon: Icon(destination.icon),
                        selectedIcon: Icon(destination.selected),
                        label: destination.label,
                      ),
                  ],
                ),
        );
      },
    );
  }
}
