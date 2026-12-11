import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/widgets/app_status_view.dart';
import '../directory/data/directory_store.dart';
import '../explore/data/explore_places_data.dart';
import '../suggestions/data/published_content_store.dart';
import 'area_detail_screen.dart';
import 'models/capiz_area.dart';

class AreaDirectoryScreen extends StatefulWidget {
  const AreaDirectoryScreen({
    required this.directoryStore,
    this.contentStore,
    this.barangayMode = false,
    super.key,
  });

  final DirectoryStore directoryStore;
  final PublishedContentStore? contentStore;
  final bool barangayMode;

  @override
  State<AreaDirectoryScreen> createState() => _AreaDirectoryScreenState();
}

class _AreaDirectoryScreenState extends State<AreaDirectoryScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final areas = widget.directoryStore.areas
        .where((area) => area.matches(_searchController.text))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.text(
            widget.barangayMode ? 'barangayDirectory' : 'areaDirectory',
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    color: colors.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.text('coverageTitle'),
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 8),
                          Text(l10n.text('browseByAreaSummary')),
                          const SizedBox(height: 12),
                          Text(
                            l10n.text('coverageSourceNotice'),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    key: const Key('areaSearch'),
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: l10n.text('areaSearchHint'),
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
                  Text(
                    '${areas.length} ${l10n.text('areasFound')}',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 12),
                  if (areas.isEmpty)
                    Card(
                      child: AppStatusView(
                        status: AppStatus.empty,
                        title: l10n.text('noContactMatches'),
                        message: l10n.text('tryAnotherSearch'),
                      ),
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth >= 900
                            ? 3
                            : constraints.maxWidth >= 560
                            ? 2
                            : 1;
                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: areas.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                mainAxisExtent: 212,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                              ),
                          itemBuilder: (context, index) => _AreaCard(
                            area: areas[index],
                            store: widget.directoryStore,
                            contentStore: widget.contentStore,
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AreaCard extends StatelessWidget {
  const _AreaCard({required this.area, required this.store, this.contentStore});

  final CapizArea area;
  final DirectoryStore store;
  final PublishedContentStore? contentStore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final contactCount = store.contactsForArea(area).length;
    final placeCount = (contentStore?.places ?? explorePlaces)
        .where((place) => place.areaId == area.id)
        .length;

    return Card(
      key: Key('area-${area.id}'),
      color: colors.surfaceContainerLow,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) => AreaDetailScreen(
              area: area,
              store: store,
              contentStore: contentStore,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: colors.primaryContainer,
                    child: Icon(
                      area.kind == AreaKind.city
                          ? Icons.location_city_outlined
                          : Icons.map_outlined,
                      color: colors.primary,
                    ),
                  ),
                  const Spacer(),
                  Icon(Icons.arrow_forward, size: 20, color: colors.primary),
                ],
              ),
              const Spacer(),
              Text(
                area.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.text(area.kind == AreaKind.city ? 'city' : 'municipality'),
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                children: [
                  Text(
                    '${area.barangays.length} ${l10n.text('barangayCount')}',
                  ),
                  Text('$contactCount ${l10n.text('publicContacts')}'),
                  Text('$placeCount ${l10n.text('placesFound')}'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
