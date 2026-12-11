import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/services/external_actions.dart';
import '../../core/widgets/app_status_view.dart';
import '../directory/data/directory_store.dart';
import '../directory/directory_detail_screen.dart';
import '../directory/models/directory_contact.dart';
import '../explore/data/explore_places_data.dart';
import '../explore/data/osm_live_places_service.dart';
import '../explore/explore_place_card.dart';
import '../explore/models/explore_place.dart';
import '../suggestions/data/published_content_store.dart';
import 'models/capiz_area.dart';

class AreaDetailScreen extends StatelessWidget {
  const AreaDetailScreen({
    required this.area,
    required this.store,
    this.contentStore,
    this.livePlacesSource,
    super.key,
  });

  final CapizArea area;
  final DirectoryStore store;
  final PublishedContentStore? contentStore;
  final LivePlacesSource? livePlacesSource;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final contacts = store.contactsForArea(area);
    final places = (contentStore?.places ?? explorePlaces)
        .where((place) => place.areaId == area.id)
        .toList();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(area.name),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: '${l10n.text('barangays')} (${area.barangays.length})'),
              Tab(text: '${l10n.text('publicContacts')} (${contacts.length})'),
              Tab(text: '${l10n.text('tourismPlaces')} (${places.length})'),
            ],
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Card(
                    color: colors.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          Icon(
                            area.kind == AreaKind.city
                                ? Icons.location_city_outlined
                                : Icons.map_outlined,
                            color: colors.primary,
                            size: 32,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  area.officialName ?? area.name,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${l10n.text(area.kind == AreaKind.city ? 'city' : 'municipality')} • '
                                  '${area.barangays.length} ${l10n.text('barangayCount')}',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _BarangaysTab(area: area),
                    _ContactsTab(area: area, store: store, contacts: contacts),
                    _PlacesTab(
                      area: area,
                      places: places,
                      livePlacesSource: livePlacesSource,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabContent extends StatelessWidget {
  const _TabContent({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    );
  }
}

class _BarangaysTab extends StatefulWidget {
  const _BarangaysTab({required this.area});

  final CapizArea area;

  @override
  State<_BarangaysTab> createState() => _BarangaysTabState();
}

class _BarangaysTabState extends State<_BarangaysTab>
    with AutomaticKeepAliveClientMixin {
  final _searchController = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openSource(BuildContext context) async {
    final opened = await ExternalActions.open(Uri.parse(widget.area.sourceUrl));
    if (!context.mounted || opened) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).text('actionUnavailable')),
      ),
    );
  }

  Future<void> _openDirections(
    BuildContext context,
    String barangayName,
  ) async {
    final opened = await ExternalActions.open(
      ExternalActions.directionsUri(
        '$barangayName, ${widget.area.name}, Capiz, Philippines',
      ),
    );
    if (!context.mounted || opened) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).text('actionUnavailable')),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context);
    final query = _searchController.text.trim().toLowerCase();
    final barangays = widget.area.barangays.where((barangay) {
      return barangay.name.toLowerCase().contains(query) ||
          barangay.code.contains(query);
    }).toList();

    return _TabContent(
      children: [
        Text(
          l10n.text('barangayDirectorySummary'),
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.text('barangayDirectionsNotice'),
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        TextField(
          key: const Key('barangaySearch'),
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: l10n.text('barangaySearchHint'),
            prefixIcon: const Icon(Icons.search),
            suffixIcon: query.isEmpty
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
        const SizedBox(height: 14),
        if (barangays.isEmpty)
          Card(
            child: AppStatusView(
              status: AppStatus.empty,
              title: l10n.text('noBarangayMatches'),
              message: l10n.text('tryAnotherSearch'),
            ),
          )
        else
          for (final barangay in barangays)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                key: Key('barangay-${barangay.code}'),
                leading: const Icon(Icons.location_on_outlined),
                title: Text(barangay.name),
                trailing: IconButton(
                  key: Key('barangay-directions-${barangay.code}'),
                  tooltip: l10n.text('getDirections'),
                  icon: const Icon(Icons.directions_outlined),
                  onPressed: () => _openDirections(context, barangay.name),
                ),
              ),
            ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.text('geographicSource'),
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  '${widget.area.sourceTitle}\n${l10n.text('lastVerified')}: ${widget.area.checkedOn}',
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => _openSource(context),
                  icon: const Icon(Icons.open_in_new),
                  label: Text(l10n.text('viewSource')),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ContactsTab extends StatelessWidget {
  const _ContactsTab({
    required this.area,
    required this.store,
    required this.contacts,
  });

  final CapizArea area;
  final DirectoryStore store;
  final List<DirectoryContact> contacts;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _TabContent(
      children: [
        if (contacts.isEmpty)
          Card(
            child: AppStatusView(
              status: AppStatus.empty,
              title: l10n.text('noAreaContacts'),
              message: l10n.text('noAreaContactsMessage'),
            ),
          )
        else
          for (final contact in contacts)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                key: Key('area-contact-${contact.id}'),
                minVerticalPadding: 16,
                leading: CircleAvatar(
                  child: Icon(
                    contact.category == DirectoryCategory.emergency
                        ? Icons.emergency_outlined
                        : Icons.account_balance_outlined,
                  ),
                ),
                title: Text(
                  contact.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  contact.municipality == 'Capiz'
                      ? '${contact.agency}\n${l10n.text('provinceWide')}'
                      : contact.agency,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) =>
                        DirectoryDetailScreen(contact: contact, store: store),
                  ),
                ),
              ),
            ),
        const SizedBox(height: 10),
        Text(l10n.text('directoryDataNotice')),
      ],
    );
  }
}

class _PlacesTab extends StatefulWidget {
  const _PlacesTab({
    required this.area,
    required this.places,
    this.livePlacesSource,
  });

  final CapizArea area;
  final List<ExplorePlace> places;
  final LivePlacesSource? livePlacesSource;

  @override
  State<_PlacesTab> createState() => _PlacesTabState();
}

class _PlacesTabState extends State<_PlacesTab> {
  late final OsmLivePlacesService? _ownedLiveService =
      widget.livePlacesSource == null ? OsmLivePlacesService() : null;
  late final LivePlacesSource _liveSource =
      widget.livePlacesSource ?? _ownedLiveService!;

  LivePlaceCategory? _category;
  bool _loading = false;
  String? _errorKey;
  List<LivePlace>? _results;

  @override
  void dispose() {
    _ownedLiveService?.close();
    super.dispose();
  }

  Future<void> _searchLive(LivePlaceCategory category) async {
    setState(() {
      _category = category;
      _loading = true;
      _errorKey = null;
      _results = null;
    });
    try {
      final results = await _liveSource.search(
        areaId: widget.area.id,
        category: category,
      );
      if (!mounted) return;
      setState(() {
        _loading = false;
        _results = results;
      });
    } on Exception {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorKey = 'liveUnavailable';
      });
    }
  }

  Future<void> _open(Uri uri) async {
    final opened = await ExternalActions.open(uri);
    if (!mounted || opened) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).text('actionUnavailable')),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _TabContent(
      children: [
        _buildLiveListings(context, l10n),
        const SizedBox(height: 24),
        Text(
          l10n.text('sourceCheckedHeading'),
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(l10n.text('exploreLocalSummary')),
        const SizedBox(height: 16),
        if (widget.places.isEmpty)
          Card(
            child: AppStatusView(
              status: AppStatus.empty,
              title: l10n.text('noTourismPlaces'),
              message: l10n.text('noTourismPlacesMessage'),
            ),
          )
        else
          for (final place in widget.places)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ExplorePlaceCard(place: place, areaName: widget.area.name),
            ),
      ],
    );
  }

  Widget _buildLiveListings(BuildContext context, AppLocalizations l10n) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final category = _category;
    final results = _results;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.public, color: colors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.text('liveListingsTitle'),
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l10n.text('liveListingsNotice'),
              style: textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilterChip(
                  key: const Key('live-category-hotel'),
                  selected: category == LivePlaceCategory.hotel,
                  onSelected: _loading
                      ? null
                      : (_) => _searchLive(LivePlaceCategory.hotel),
                  avatar: const Icon(Icons.hotel_outlined, size: 18),
                  label: Text(l10n.text('liveHotels')),
                ),
                FilterChip(
                  key: const Key('live-category-food'),
                  selected: category == LivePlaceCategory.food,
                  onSelected: _loading
                      ? null
                      : (_) => _searchLive(LivePlaceCategory.food),
                  avatar: const Icon(Icons.restaurant_outlined, size: 18),
                  label: Text(l10n.text('liveFood')),
                ),
              ],
            ),
            if (_loading)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Row(
                  children: [
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.text('liveLoading'),
                        style: textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            if (_errorKey != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.text(_errorKey!),
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.error,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: category == null
                          ? null
                          : () => _searchLive(category),
                      child: Text(l10n.text('retry')),
                    ),
                  ],
                ),
              ),
            if (!_loading && _errorKey == null && category != null) ...[
              const SizedBox(height: 10),
              if (results == null || results.isEmpty)
                Text(
                  category == LivePlaceCategory.hotel
                      ? l10n.text('liveEmptyHotels')
                      : l10n.text('liveEmptyFood'),
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                )
              else
                for (final place in results)
                  _buildLiveResult(context, l10n, place),
            ],
            const SizedBox(height: 6),
            TextButton.icon(
              onPressed: () => _open(Uri.parse(osmCopyrightUrl)),
              icon: const Icon(Icons.copyright, size: 18),
              label: Text(l10n.text('liveAttribution')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveResult(
    BuildContext context,
    AppLocalizations l10n,
    LivePlace place,
  ) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      key: Key('live-place-${place.category.name}-${place.id}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 24),
        Row(
          children: [
            Icon(
              place.category == LivePlaceCategory.hotel
                  ? Icons.hotel_outlined
                  : Icons.restaurant_outlined,
              size: 20,
              color: colors.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                place.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            Text(
              '${place.distanceKm.toStringAsFixed(1)} km',
              style: textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        if (place.address != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              place.address!,
              style: textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        Wrap(
          spacing: 6,
          children: [
            TextButton.icon(
              key: Key('live-osm-${place.id}'),
              onPressed: () => _open(Uri.parse(place.osmUrl)),
              icon: const Icon(Icons.open_in_new, size: 16),
              label: Text(l10n.text('liveOpenInOsm')),
            ),
            TextButton.icon(
              key: Key('live-directions-${place.id}'),
              onPressed: () => _open(
                ExternalActions.routeDirectionsUri(
                  '${place.latitude}, ${place.longitude}',
                ),
              ),
              icon: const Icon(Icons.directions_outlined, size: 16),
              label: Text(l10n.text('getDirections')),
            ),
          ],
        ),
      ],
    );
  }
}
