import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/services/app_usage_store.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_status_view.dart';
import '../geography/data/capiz_areas_data.dart';
import '../suggestions/data/published_content_store.dart';
import '../suggestions/models/content_suggestion.dart';
import 'data/explore_places_data.dart';
import 'explore_place_card.dart';
import 'models/explore_place.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({required this.usageStore, this.contentStore, super.key});

  final AppUsageStore usageStore;
  final PublishedContentStore? contentStore;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _searchController = TextEditingController();
  String _areaId = 'all';
  ExploreCategory? _category;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final places = (widget.contentStore?.places ?? explorePlaces).where((
      place,
    ) {
      if (_areaId != 'all' && place.areaId != _areaId) return false;
      if (_category != null && place.category != _category) return false;
      final area = capizAreas.firstWhere((area) => area.id == place.areaId);
      return place.matches(_searchController.text, area.name);
    }).toList();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.text('exploreLocalTitle'),
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.text('exploreLocalSummary'),
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: AppTheme.heroGradient(
                      colors,
                      Theme.of(context).brightness,
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.waves, color: Colors.white),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.text('exploreSeafoodTitle'),
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l10n.text('exploreSeafoodSummary'),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: colors.primary,
                            ),
                            onPressed: () =>
                                Navigator.of(context)
                                    .pushNamed(AppRoutes.transport),
                            icon: const Icon(Icons.route_outlined),
                            label: Text(l10n.text('planTrip')),
                          ),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white70),
                            ),
                            onPressed: () =>
                                Navigator.of(context)
                                    .pushNamed(AppRoutes.directory),
                            icon: const Icon(Icons.contact_phone_outlined),
                            label: Text(l10n.text('publicContacts')),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  key: const Key('suggestExploreAddition'),
                  onPressed: () => Navigator.of(context).pushNamed(
                    AppRoutes.suggest,
                    arguments: const SuggestionRequest(
                      module: SuggestionModule.explore,
                    ),
                  ),
                  icon: const Icon(Icons.add_location_alt_outlined),
                  label: Text(l10n.text('suggestExploreAddition')),
                ),
                const SizedBox(height: 10),
                FilledButton.tonalIcon(
                  key: const Key('exploreNearbyButton'),
                  onPressed: () => Navigator.of(context).pushNamed(
                    AppRoutes.nearby,
                    arguments: _areaId == 'all' ? null : _areaId,
                  ),
                  icon: const Icon(Icons.near_me_outlined),
                  label: Text(l10n.text('nearbyButton')),
                ),
                const SizedBox(height: 18),
                TextField(
                  key: const Key('exploreSearch'),
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: l10n.text('exploreSearchHint'),
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: l10n.text('clearSearch'),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.clear),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: ValueKey('explore-area-$_areaId'),
                  initialValue: _areaId,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.text('areaLabel'),
                    prefixIcon: const Icon(Icons.map_outlined),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 'all',
                      child: Text(l10n.text('allAreas')),
                    ),
                    for (final area in capizAreas)
                      DropdownMenuItem(value: area.id, child: Text(area.name)),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _areaId = value);
                  },
                ),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          selected: _category == null,
                          label: Text(l10n.text('allCategories')),
                          onSelected: (_) => setState(() => _category = null),
                        ),
                      ),
                      for (final category in ExploreCategory.values)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            key: Key('explore-category-${category.name}'),
                            selected: _category == category,
                            label: Text(
                              l10n.text(
                                'explore${category.name[0].toUpperCase()}${category.name.substring(1)}',
                              ),
                            ),
                            onSelected: (_) =>
                                setState(() => _category = category),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.text('directionsSearchNotice'),
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 20),
                Text(
                  '${places.length} ${l10n.text(places.length == 1 ? 'placeFound' : 'placesFound')}',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                if (places.isEmpty)
                  Card(
                    child: AppStatusView(
                      status: AppStatus.empty,
                      title: l10n.text('noTourismPlaces'),
                      message: l10n.text('noTourismPlacesMessage'),
                    ),
                  )
                else
                  for (final place in places)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ExplorePlaceCard(
                        key: Key('place-${place.id}'),
                        place: place,
                        areaName: capizAreas
                            .firstWhere((area) => area.id == place.areaId)
                            .name,
                        onDirectionRequest:
                            widget.usageStore.recordDirectionRequest,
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
