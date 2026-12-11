import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/services/app_usage_store.dart';
import '../../core/services/external_actions.dart';
import '../../core/widgets/app_status_view.dart';
import '../directory/data/directory_store.dart';
import '../directory/directory_detail_screen.dart';
import '../directory/models/directory_contact.dart';
import '../explore/data/explore_places_data.dart';
import '../explore/explore_place_detail_screen.dart';
import '../explore/models/explore_place.dart';
import '../geography/area_detail_screen.dart';
import '../geography/models/capiz_area.dart';
import '../modules/data/module_resources_data.dart';
import '../modules/models/module_resource.dart';
import '../modules/module_placeholder_screen.dart';
import '../suggestions/data/published_content_store.dart';
import '../transport/data/transport_data.dart';
import '../transport/models/transport_option.dart';
import '../transport/transport_option_detail_screen.dart';

enum _SearchScope { all, contacts, places, transport, areas, resources }

class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({
    required this.directoryStore,
    required this.usageStore,
    required this.onTabSelected,
    this.contentStore,
    this.initialQuery = '',
    this.initialArea = 'all',
    super.key,
  });

  final DirectoryStore directoryStore;
  final AppUsageStore usageStore;
  final ValueChanged<int> onTabSelected;
  final PublishedContentStore? contentStore;
  final String initialQuery;
  final String initialArea;

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  late final TextEditingController _controller;
  late String _area;
  _SearchScope _scope = _SearchScope.all;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
    _area = widget.initialArea;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  CapizArea? _selectedArea() {
    for (final area in widget.directoryStore.areas) {
      if (area.name == _area) return area;
    }
    return null;
  }

  bool _contains(String? value, String query) {
    return value != null && value.toLowerCase().contains(query);
  }

  bool _areaMatchesContact(DirectoryContact contact) {
    return _area == 'all' || widget.directoryStore.matchesArea(contact, _area);
  }

  bool _areaMatchesPlace(ExplorePlace place, String areaName) {
    if (_area == 'all') return true;
    final selected = _selectedArea();
    if (selected != null) return place.areaId == selected.id;
    return place.areaId == _area || areaName == _area;
  }

  bool _areaMatchesTransport(TransportOption option) {
    if (_area == 'all') return true;
    final selected = _selectedArea();
    if (selected != null) {
      return option.servesArea(selected.id) ||
          option.origin == _area ||
          option.destination == _area;
    }
    return option.origin == _area || option.destination == _area;
  }

  String _placeCategoryLabel(AppLocalizations l10n, ExplorePlace place) {
    final name = place.category.name;
    return l10n.text('explore${name[0].toUpperCase()}${name.substring(1)}');
  }

  List<DirectoryContact> _contacts(AppLocalizations l10n, String query) {
    final contacts = widget.directoryStore.contacts.where((contact) {
      if (!_areaMatchesContact(contact)) return false;
      final category = l10n.text(contact.category.titleKey);
      return contact.matches(query) || _contains(category, query);
    }).toList();
    contacts.sort((a, b) => a.name.compareTo(b.name));
    return contacts;
  }

  List<_PlaceHit> _places(AppLocalizations l10n, String query) {
    final places = (widget.contentStore?.places ?? explorePlaces).where((
      place,
    ) {
      final areaName = _areaNameFor(place.areaId);
      if (!_areaMatchesPlace(place, areaName)) return false;
      final category = _placeCategoryLabel(l10n, place);
      return place.matches(query, areaName) || _contains(category, query);
    }).toList();
    places.sort((a, b) => a.name.compareTo(b.name));
    return [
      for (final place in places)
        _PlaceHit(place: place, areaName: _areaNameFor(place.areaId)),
    ];
  }

  List<TransportOption> _transport(AppLocalizations l10n, String query) {
    final options = (widget.contentStore?.options ?? transportOptions).where((
      option,
    ) {
      if (!_areaMatchesTransport(option)) return false;
      final mode = l10n.text(option.mode.titleKey);
      return option.matches(query) || _contains(mode, query);
    }).toList();
    options.sort((a, b) {
      final origin = a.origin.compareTo(b.origin);
      return origin != 0 ? origin : a.destination.compareTo(b.destination);
    });
    return options;
  }

  List<_AreaHit> _areas(String query) {
    final hits = <_AreaHit>[];
    for (final area in widget.directoryStore.areas) {
      if (_area != 'all' && area.name != _area) continue;
      if (_contains(area.name, query) ||
          _contains(area.officialName, query) ||
          _contains(area.code, query)) {
        hits.add(_AreaHit(area: area));
      }
      for (final barangay in area.barangays) {
        if (_contains(barangay.name, query) ||
            _contains(barangay.code, query)) {
          hits.add(_AreaHit(area: area, barangay: barangay));
        }
      }
    }
    return hits;
  }

  List<_ResourceHit> _resources(AppLocalizations l10n, String query) {
    final hits = <_ResourceHit>[];
    for (final entry in moduleResources.entries) {
      final module = AppModule.values
          .where((value) => value.name == entry.key)
          .firstOrNull;
      if (module == null) continue;
      final moduleTitle = l10n.text(module.titleKey);
      for (final resource in entry.value) {
        if (_contains(resource.title, query) ||
            _contains(resource.description, query) ||
            _contains(resource.sourceLabel, query) ||
            _contains(moduleTitle, query)) {
          hits.add(_ResourceHit(module: module, resource: resource));
        }
      }
    }
    return hits;
  }

  List<_PageHit> _pages(BuildContext context, AppLocalizations l10n) {
    return [
      _PageHit(
        id: 'lightas',
        title: l10n.text('tabangTitle'),
        subtitle: l10n.text('tabangSummary'),
        icon: Icons.health_and_safety_outlined,
        onTap: () => _openTab(context, 1),
      ),
      _PageHit(
        id: 'explore',
        title: l10n.text('exploreTitle'),
        subtitle: l10n.text('exploreSummary'),
        icon: Icons.explore_outlined,
        onTap: () => _openTab(context, 2),
      ),
      _PageHit(
        id: 'community',
        title: l10n.text('communityTitle'),
        subtitle: l10n.text('communitySummary'),
        icon: Icons.groups_outlined,
        onTap: () => _openTab(context, 3),
      ),
      _PageHit(
        id: 'profile',
        title: l10n.text('profile'),
        subtitle: l10n.text('guestDescription'),
        icon: Icons.person_outline,
        onTap: () => _openTab(context, 4),
      ),
      _PageHit(
        id: 'directory',
        title: l10n.text('directory'),
        subtitle: l10n.text('directoryDescription'),
        icon: Icons.contact_phone_outlined,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.directory),
      ),
      _PageHit(
        id: 'transport',
        title: l10n.text('transportGuide'),
        subtitle: l10n.text('transportGuideSummary'),
        icon: Icons.directions_bus_outlined,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.transport),
      ),
      _PageHit(
        id: 'jobs',
        title: l10n.text('jobsTitle'),
        subtitle: l10n.text('jobsSummary'),
        icon: Icons.work_outline,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.jobs),
      ),
      _PageHit(
        id: 'barangay',
        title: l10n.text('barangayTitle'),
        subtitle: l10n.text('barangaySummary'),
        icon: Icons.location_city_outlined,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.barangay),
      ),
      _PageHit(
        id: 'about',
        title: l10n.text('aboutPageTitle'),
        subtitle: l10n.text('aboutMission'),
        icon: Icons.info_outline,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.about),
      ),
      _PageHit(
        id: 'privacy',
        title: l10n.text('privacyPolicy'),
        subtitle: l10n.text('legalDraftBadge'),
        icon: Icons.privacy_tip_outlined,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.privacy),
      ),
      _PageHit(
        id: 'terms',
        title: l10n.text('termsOfService'),
        subtitle: l10n.text('legalDraftBadge'),
        icon: Icons.gavel_outlined,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.terms),
      ),
    ];
  }

  String _areaNameFor(String areaId) {
    for (final area in widget.directoryStore.areas) {
      if (area.id == areaId) return area.name;
    }
    return areaId;
  }

  void _openTab(BuildContext context, int index) {
    Navigator.of(context).pop();
    widget.onTabSelected(index);
  }

  Future<void> _openUrl(BuildContext context, String url) async {
    final opened = await ExternalActions.open(Uri.parse(url));
    if (!context.mounted || opened) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).text('actionUnavailable')),
      ),
    );
  }

  void _applyQuickSearch(String value) {
    _controller.text = value;
    _controller.selection = TextSelection.collapsed(offset: value.length);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final query = _controller.text.trim().toLowerCase();
    final hasQuery = query.isNotEmpty;
    final contacts = hasQuery
        ? _contacts(l10n, query)
        : const <DirectoryContact>[];
    final places = hasQuery ? _places(l10n, query) : const <_PlaceHit>[];
    final transport = hasQuery
        ? _transport(l10n, query)
        : const <TransportOption>[];
    final areas = hasQuery ? _areas(query) : const <_AreaHit>[];
    final resources = hasQuery
        ? _resources(l10n, query)
        : const <_ResourceHit>[];
    final pages = hasQuery ? _pages(context, l10n) : const <_PageHit>[];
    final visiblePages = pages
        .where(
          (page) =>
              _contains(page.title, query) || _contains(page.subtitle, query),
        )
        .toList();

    final showContacts =
        _scope == _SearchScope.all || _scope == _SearchScope.contacts;
    final showPlaces =
        _scope == _SearchScope.all || _scope == _SearchScope.places;
    final showTransport =
        _scope == _SearchScope.all || _scope == _SearchScope.transport;
    final showAreas =
        _scope == _SearchScope.all || _scope == _SearchScope.areas;
    final showResources =
        _scope == _SearchScope.all || _scope == _SearchScope.resources;

    final visibleCount =
        (showContacts ? contacts.length : 0) +
        (showPlaces ? places.length : 0) +
        (showTransport ? transport.length : 0) +
        (showAreas ? areas.length : 0) +
        (showResources ? resources.length + visiblePages.length : 0);

    return Scaffold(
      key: const Key('globalSearchScreen'),
      appBar: AppBar(title: Text(l10n.text('globalSearchTitle'))),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: TextField(
                    key: const Key('globalSearchField'),
                    controller: _controller,
                    autofocus: false,
                    textInputAction: TextInputAction.search,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => FocusScope.of(context).unfocus(),
                    decoration: InputDecoration(
                      hintText: l10n.text('globalSearchHint'),
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _controller.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: l10n.text('clearSearch'),
                              onPressed: () {
                                _controller.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                    children: [
                      DropdownButtonFormField<String>(
                        key: ValueKey('global-area-$_area'),
                        initialValue: _area,
                        isExpanded: true,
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
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _ScopeChip(
                              scope: _SearchScope.all,
                              selected: _scope == _SearchScope.all,
                              label: l10n.text('searchScopeAll'),
                              onSelected: _selectScope,
                            ),
                            _ScopeChip(
                              scope: _SearchScope.contacts,
                              selected: _scope == _SearchScope.contacts,
                              label: l10n.text('publicContacts'),
                              onSelected: _selectScope,
                            ),
                            _ScopeChip(
                              scope: _SearchScope.places,
                              selected: _scope == _SearchScope.places,
                              label: l10n.text('tourismPlaces'),
                              onSelected: _selectScope,
                            ),
                            _ScopeChip(
                              scope: _SearchScope.transport,
                              selected: _scope == _SearchScope.transport,
                              label: l10n.text('transportation'),
                              onSelected: _selectScope,
                            ),
                            _ScopeChip(
                              scope: _SearchScope.areas,
                              selected: _scope == _SearchScope.areas,
                              label: l10n.text('barangayDirectory'),
                              onSelected: _selectScope,
                            ),
                            _ScopeChip(
                              scope: _SearchScope.resources,
                              selected: _scope == _SearchScope.resources,
                              label: l10n.text('officialResources'),
                              onSelected: _selectScope,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (!hasQuery)
                        _SearchPrompt(onQuickSearch: _applyQuickSearch)
                      else ...[
                        Text(
                          '$visibleCount ${l10n.text(visibleCount == 1 ? 'searchResultFound' : 'searchResultsFound')}',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 12),
                        if (visibleCount == 0)
                          Card(
                            child: AppStatusView(
                              status: AppStatus.empty,
                              title: l10n.text('searchNoResultsTitle'),
                              message: l10n.text('searchNoResultsMessage'),
                            ),
                          )
                        else ...[
                          if (showContacts && contacts.isNotEmpty)
                            _ResultGroup(
                              title: l10n.text('searchGroupContacts'),
                              icon: Icons.contact_phone_outlined,
                              children: [
                                for (final contact in contacts)
                                  _ResultTile(
                                    key: Key('search-contact-${contact.id}'),
                                    icon: _contactIcon(contact.category),
                                    title: contact.name,
                                    subtitle:
                                        '${l10n.text(contact.category.titleKey)} • '
                                        '${contact.municipality}',
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (context) =>
                                            DirectoryDetailScreen(
                                              contact: contact,
                                              store: widget.directoryStore,
                                            ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          if (showPlaces && places.isNotEmpty)
                            _ResultGroup(
                              title: l10n.text('searchGroupPlaces'),
                              icon: Icons.explore_outlined,
                              children: [
                                for (final hit in places)
                                  _ResultTile(
                                    key: Key('search-place-${hit.place.id}'),
                                    icon: _placeIcon(hit.place.category),
                                    title: hit.place.name,
                                    subtitle:
                                        '${_placeCategoryLabel(l10n, hit.place)} • '
                                        '${hit.areaName}',
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (context) =>
                                            ExplorePlaceDetailScreen(
                                              place: hit.place,
                                              areaName: hit.areaName,
                                              onDirectionRequest: widget
                                                  .usageStore
                                                  .recordDirectionRequest,
                                            ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          if (showTransport && transport.isNotEmpty)
                            _ResultGroup(
                              title: l10n.text('searchGroupTransport'),
                              icon: Icons.directions_bus_outlined,
                              children: [
                                for (final option in transport)
                                  _ResultTile(
                                    key: Key('search-transport-${option.id}'),
                                    icon: Icons.route_outlined,
                                    title:
                                        '${option.origin} → ${option.destination}',
                                    subtitle:
                                        '${l10n.text(option.mode.titleKey)} • '
                                        '${option.boardingPoint}',
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (context) =>
                                            TransportOptionDetailScreen(
                                              option: option,
                                            ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          if (showAreas && areas.isNotEmpty)
                            _ResultGroup(
                              title: l10n.text('searchGroupAreas'),
                              icon: Icons.map_outlined,
                              children: [
                                for (final hit in areas)
                                  _ResultTile(
                                    key: Key(
                                      hit.barangay == null
                                          ? 'search-area-${hit.area.id}'
                                          : 'search-barangay-${hit.barangay!.code}',
                                    ),
                                    icon: hit.barangay == null
                                        ? Icons.location_city_outlined
                                        : Icons.location_on_outlined,
                                    title: hit.barangay?.name ?? hit.area.name,
                                    subtitle: hit.barangay == null
                                        ? '${l10n.text(hit.area.kind == AreaKind.city ? 'city' : 'municipality')} • ${hit.area.name}'
                                        : '${l10n.text('searchBarangayType')} • ${hit.area.name}',
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (context) => AreaDetailScreen(
                                          area: hit.area,
                                          store: widget.directoryStore,
                                          contentStore: widget.contentStore,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          if (showResources && resources.isNotEmpty)
                            _ResultGroup(
                              title: l10n.text('searchGroupResources'),
                              icon: Icons.link_outlined,
                              children: [
                                for (final hit in resources)
                                  _ResultTile(
                                    key: Key(
                                      'search-resource-${hit.module.name}-${hit.resource.title.hashCode}',
                                    ),
                                    icon: Icons.public,
                                    title: hit.resource.title,
                                    subtitle:
                                        '${l10n.text(hit.module.titleKey)} • '
                                        '${hit.resource.sourceLabel}',
                                    onTap: () =>
                                        _openUrl(context, hit.resource.url),
                                  ),
                              ],
                            ),
                          if (showResources && visiblePages.isNotEmpty)
                            _ResultGroup(
                              title: l10n.text('searchGroupPages'),
                              icon: Icons.apps_outlined,
                              children: [
                                for (final page in visiblePages)
                                  _ResultTile(
                                    key: Key('search-page-${page.id}'),
                                    icon: page.icon,
                                    title: page.title,
                                    subtitle: page.subtitle,
                                    onTap: page.onTap,
                                  ),
                              ],
                            ),
                        ],
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _selectScope(_SearchScope scope) {
    setState(() => _scope = scope);
  }
}

class _ScopeChip extends StatelessWidget {
  const _ScopeChip({
    required this.scope,
    required this.selected,
    required this.label,
    required this.onSelected,
  });

  final _SearchScope scope;
  final bool selected;
  final String label;
  final ValueChanged<_SearchScope> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        key: Key('search-scope-${scope.name}'),
        selected: selected,
        label: Text(label),
        onSelected: (_) => onSelected(scope),
      ),
    );
  }
}

class _SearchPrompt extends StatelessWidget {
  const _SearchPrompt({required this.onQuickSearch});

  final ValueChanged<String> onQuickSearch;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final ideas = <String>[
      l10n.text('hospitals'),
      'Roxas City',
      'Suhot Cave',
      l10n.text('transportModeBus'),
      l10n.text('barangay'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: colors.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.travel_explore_outlined, color: colors.primary),
                const SizedBox(height: 14),
                Text(
                  l10n.text('searchPromptTitle'),
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                Text(l10n.text('searchPromptMessage')),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          l10n.text('searchIdeas'),
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final idea in ideas)
              ActionChip(
                label: Text(idea),
                onPressed: () => onQuickSearch(idea),
              ),
          ],
        ),
      ],
    );
  }
}

class _ResultGroup extends StatelessWidget {
  const _ResultGroup({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Row(
              children: [
                Icon(icon, size: 20, color: colors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w900),
                  ),
                ),
                Text(
                  '${children.length}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Card(
            child: Column(
              children: [
                for (var index = 0; index < children.length; index++) ...[
                  children[index],
                  if (index != children.length - 1)
                    Divider(
                      height: 1,
                      indent: 68,
                      color: colors.outlineVariant.withValues(alpha: 0.5),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListTile(
      minVerticalPadding: 12,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      leading: CircleAvatar(
        backgroundColor: colors.secondaryContainer,
        foregroundColor: colors.onSecondaryContainer,
        child: Icon(icon, size: 22),
      ),
      title: Text(
        title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 3),
        child: Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}

class _AreaHit {
  const _AreaHit({required this.area, this.barangay});

  final CapizArea area;
  final BarangayArea? barangay;
}

class _PlaceHit {
  const _PlaceHit({required this.place, required this.areaName});

  final ExplorePlace place;
  final String areaName;
}

class _ResourceHit {
  const _ResourceHit({required this.module, required this.resource});

  final AppModule module;
  final ModuleResource resource;
}

class _PageHit {
  const _PageHit({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
}

IconData _contactIcon(DirectoryCategory category) {
  return switch (category) {
    DirectoryCategory.hospitals => Icons.local_hospital_outlined,
    DirectoryCategory.fire => Icons.local_fire_department_outlined,
    DirectoryCategory.police => Icons.local_police_outlined,
    DirectoryCategory.emergency => Icons.emergency_outlined,
    DirectoryCategory.government => Icons.account_balance_outlined,
    DirectoryCategory.utilities => Icons.bolt_outlined,
    DirectoryCategory.transportation => Icons.directions_bus_outlined,
    DirectoryCategory.otherServices => Icons.support_agent_outlined,
  };
}

IconData _placeIcon(ExploreCategory category) {
  return switch (category) {
    ExploreCategory.nature => Icons.park_outlined,
    ExploreCategory.heritage => Icons.account_balance_outlined,
    ExploreCategory.beach => Icons.beach_access_outlined,
    ExploreCategory.culture => Icons.museum_outlined,
    ExploreCategory.shopping => Icons.storefront_outlined,
    ExploreCategory.dining => Icons.restaurant_outlined,
    ExploreCategory.stay => Icons.hotel_outlined,
  };
}

extension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
