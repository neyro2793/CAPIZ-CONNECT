import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/services/app_usage_store.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_brand_mark.dart';
import '../directory/data/directory_store.dart';
import '../directory/models/directory_contact.dart';
import '../explore/data/explore_places_data.dart';
import '../geography/area_detail_screen.dart';
import '../geography/area_directory_screen.dart';
import '../geography/models/capiz_area.dart';
import '../search/global_search_screen.dart';
import '../suggestions/data/published_content_store.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.onTabSelected,
    required this.directoryStore,
    required this.usageStore,
    this.contentStore,
    super.key,
  });

  final ValueChanged<int> onTabSelected;
  final DirectoryStore directoryStore;
  final AppUsageStore usageStore;
  final PublishedContentStore? contentStore;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  String _area = 'all';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDirectory() {
    FocusScope.of(context).unfocus();
    Navigator.of(context).pushNamed(
      AppRoutes.directory,
      arguments: DirectorySearchRequest(municipality: _area),
    );
  }

  void _openSearch({String? query}) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => GlobalSearchScreen(
          directoryStore: widget.directoryStore,
          usageStore: widget.usageStore,
          contentStore: widget.contentStore,
          onTabSelected: widget.onTabSelected,
          initialQuery: query ?? _searchController.text.trim(),
          initialArea: _area,
        ),
      ),
    );
  }

  void _openArea(CapizArea area) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => AreaDetailScreen(
          area: area,
          store: widget.directoryStore,
          contentStore: widget.contentStore,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 6, end: 0),
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeOutCubic,
                  builder: (context, offset, child) => Transform.translate(
                    offset: Offset(0, offset),
                    child: child,
                  ),
                  child: Row(
                    children: [
                      const AppBrandMark(size: 48),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.text('appName'),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.4,
                              ),
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.text('profile'),
                        onPressed: () => widget.onTabSelected(4),
                        icon: const Icon(Icons.account_circle_outlined),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: AppTheme.heroGradient(
                        colors,
                        Theme.of(context).brightness,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.text('civicBadge'),
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.text('tagline'),
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            l10n.text('coverageTitle'),
                            style: const TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _CoverageMetric(
                                  value: '17',
                                  label: l10n.text('metricAreas'),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _CoverageMetric(
                                  value: '473',
                                  label: l10n.text('metricBarangays'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _CoverageMetric(
                                  value:
                                      '${widget.directoryStore.contacts.length}',
                                  label: l10n.text('metricContacts'),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _CoverageMetric(
                                  value:
                                      '${widget.contentStore?.places.length ?? explorePlaces.length}',
                                  label: l10n.text('metricPlaces'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                _ContentSyncStatus(contentStore: widget.contentStore),
                TextField(
                  key: const Key('homeSearch'),
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _openSearch(),
                  decoration: InputDecoration(
                    hintText: l10n.text('searchHint'),
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      tooltip: l10n.text('search'),
                      onPressed: _openSearch,
                      icon: const Icon(Icons.arrow_forward),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _SearchIdeaChip(
                      label: l10n.text('hospitals'),
                      icon: Icons.local_hospital_outlined,
                      onTap: () => _openSearch(query: l10n.text('hospitals')),
                    ),
                    _SearchIdeaChip(
                      label: l10n.text('transportModeBus'),
                      icon: Icons.directions_bus_outlined,
                      onTap: () =>
                          _openSearch(query: l10n.text('transportModeBus')),
                    ),
                    _SearchIdeaChip(
                      label: l10n.text('exploreDining'),
                      icon: Icons.restaurant_outlined,
                      onTap: () =>
                          _openSearch(query: l10n.text('exploreDining')),
                    ),
                    _SearchIdeaChip(
                      label: l10n.text('roxasCity'),
                      icon: Icons.location_city_outlined,
                      onTap: () => _openSearch(query: l10n.text('roxasCity')),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                FilledButton.tonalIcon(
                  key: const Key('homeNearbyButton'),
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.nearby),
                  icon: const Icon(Icons.near_me_outlined),
                  label: Text(l10n.text('nearbyButton')),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _area,
                  decoration: InputDecoration(
                    labelText: l10n.text('areaLabel'),
                    prefixIcon: const Icon(Icons.location_on_outlined),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 'all',
                      child: Text(l10n.text('allCapiz')),
                    ),
                    for (final municipality
                        in widget.directoryStore.municipalities)
                      DropdownMenuItem(
                        value: municipality,
                        child: Text(municipality),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _area = value);
                  },
                ),
                const SizedBox(height: 26),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      l10n.text('browseByArea'),
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    TextButton(
                      key: const Key('viewAllAreas'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (context) => AreaDirectoryScreen(
                            directoryStore: widget.directoryStore,
                            contentStore: widget.contentStore,
                          ),
                        ),
                      ),
                      child: Text(l10n.text('viewAllAreas')),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.text('browseByAreaSummary'),
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 142,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: widget.directoryStore.areas.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final area = widget.directoryStore.areas[index];
                      return SizedBox(
                        width: 172,
                        child: Card(
                          color: colors.surfaceContainerLow,
                          child: InkWell(
                            onTap: () => _openArea(area),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    area.kind == AreaKind.city
                                        ? Icons.location_city_outlined
                                        : Icons.map_outlined,
                                    color: colors.primary,
                                  ),
                                  const Spacer(),
                                  Text(
                                    area.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${area.barangays.length} ${l10n.text('barangayCount')}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 26),
                Text(
                  l10n.text('quickAccess'),
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.text('quickAccessSubtitle'),
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 14),
                Card(
                  key: const Key('directoryShortcut'),
                  color: colors.primary,
                  child: InkWell(
                    onTap: _openDirectory,
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: colors.onPrimary,
                            child: Icon(
                              Icons.contact_phone_outlined,
                              color: colors.primary,
                              size: 30,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.text('directory'),
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(
                                        color: colors.onPrimary,
                                        fontWeight: FontWeight.w900,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  l10n.text('directoryTagline'),
                                  style: TextStyle(color: colors.onPrimary),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  l10n.text('openDirectory'),
                                  style: Theme.of(context).textTheme.labelLarge
                                      ?.copyWith(
                                        color: colors.onPrimary,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios,
                            color: colors.onPrimary,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 960
                        ? 5
                        : constraints.maxWidth >= 580
                        ? 3
                        : 2;
                    final shortcuts = [
                      _Shortcut(
                        titleKey: 'tabangTitle',
                        icon: Icons.volunteer_activism_outlined,
                        onTap: () => widget.onTabSelected(1),
                      ),
                      _Shortcut(
                        titleKey: 'exploreTitle',
                        icon: Icons.explore_outlined,
                        onTap: () => widget.onTabSelected(2),
                      ),
                      _Shortcut(
                        titleKey: 'communityTitle',
                        icon: Icons.groups_outlined,
                        onTap: () => widget.onTabSelected(3),
                      ),
                      _Shortcut(
                        titleKey: 'transportGuide',
                        icon: Icons.directions_bus_outlined,
                        onTap: () =>
                            Navigator.of(context)
                                .pushNamed(AppRoutes.transport),
                      ),
                      _Shortcut(
                        titleKey: 'jobs',
                        icon: Icons.work_outline,
                        onTap: () =>
                            Navigator.of(context).pushNamed(AppRoutes.jobs),
                      ),
                      _Shortcut(
                        titleKey: 'barangay',
                        icon: Icons.location_city_outlined,
                        onTap: () =>
                            Navigator.of(context).pushNamed(AppRoutes.barangay),
                      ),
                    ];
                    return GridView.count(
                      crossAxisCount: columns,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: columns == 2 ? 1.05 : 1.25,
                      children: [
                        for (final shortcut in shortcuts)
                          _ShortcutCard(shortcut: shortcut),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CoverageMetric extends StatelessWidget {
  const _CoverageMetric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(color: Colors.white, fontWeight: FontWeight.w900),
        ),
        Text(label, style: const TextStyle(color: Colors.white)),
      ],
    );
  }
}

class _Shortcut {
  const _Shortcut({
    required this.titleKey,
    required this.icon,
    required this.onTap,
  });

  final String titleKey;
  final IconData icon;
  final VoidCallback onTap;
}

class _ShortcutCard extends StatelessWidget {
  const _ShortcutCard({required this.shortcut});

  final _Shortcut shortcut;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.surfaceContainerLow,
      child: InkWell(
        onTap: shortcut.onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(shortcut.icon, size: 32, color: colors.primary),
              const SizedBox(height: 12),
              Text(
                l10n.text(shortcut.titleKey),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchIdeaChip extends StatelessWidget {
  const _SearchIdeaChip({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ActionChip(
      avatar: Icon(icon, size: 18, color: colors.primary),
      label: Text(label),
      onPressed: onTap,
      side: BorderSide(color: colors.outlineVariant),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    );
  }
}

class _ContentSyncStatus extends StatelessWidget {
  const _ContentSyncStatus({required this.contentStore});

  final PublishedContentStore? contentStore;

  @override
  Widget build(BuildContext context) {
    final store = contentStore;
    if (store == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final syncedAt = store.lastSyncedAt;
        if (!store.loadFailed && syncedAt == null) {
          return const SizedBox.shrink();
        }
        final l10n = AppLocalizations.of(context);
        final colors = Theme.of(context).colorScheme;
        final offline = store.loadFailed;
        final message = switch ((offline, syncedAt)) {
          (true, final DateTime at) =>
            '${l10n.text('contentOfflineLabel')} ${_formatDate(at)}',
          (true, null) => l10n.text('contentOfflineBaseLabel'),
          (false, final DateTime at) =>
            '${l10n.text('contentUpdatedLabel')} ${_formatDate(at)}',
          (false, null) => '',
        };
        final textColor = offline
            ? colors.onErrorContainer
            : colors.onSurfaceVariant;
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Card(
            key: const Key('contentSyncStatus'),
            color: offline ? colors.errorContainer : colors.surfaceContainerLow,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
              child: Row(
                children: [
                  Icon(
                    offline
                        ? Icons.cloud_off_outlined
                        : Icons.cloud_done_outlined,
                    size: 20,
                    color: offline ? colors.onErrorContainer : colors.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(message, style: TextStyle(color: textColor)),
                  ),
                  if (offline)
                    store.isLoading
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : TextButton(
                            key: const Key('contentSyncRetry'),
                            onPressed: () => unawaited(store.refresh()),
                            child: Text(l10n.text('retry')),
                          ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

String _formatDate(DateTime value) {
  final local = value.toLocal();
  String two(int number) => number.toString().padLeft(2, '0');
  return '${local.year}-${two(local.month)}-${two(local.day)}';
}
