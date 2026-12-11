import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/widgets/app_status_view.dart';
import '../directory/data/directory_store.dart';
import '../directory/directory_detail_screen.dart';
import '../directory/models/directory_contact.dart';
import '../geography/data/capiz_areas_data.dart';
import '../suggestions/models/content_suggestion.dart';
import '../geography/models/capiz_area.dart';
import 'data/transport_data.dart';
import 'models/transport_option.dart';
import 'transport_option_card.dart';

class TransportScreen extends StatefulWidget {
  const TransportScreen({
    this.options = transportOptions,
    this.areas = capizAreas,
    this.directoryStore,
    super.key,
  });

  final List<TransportOption> options;
  final List<CapizArea> areas;
  final DirectoryStore? directoryStore;

  @override
  State<TransportScreen> createState() => _TransportScreenState();
}

class _TransportScreenState extends State<TransportScreen> {
  final _searchController = TextEditingController();
  String _areaId = 'all';
  TransportMode? _mode;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matchesFilters(TransportOption option) {
    final l10n = AppLocalizations.of(context);
    if (_areaId != 'all' && !option.servesArea(_areaId)) return false;
    if (_mode != null && option.mode != _mode) return false;
    return option.matches(_searchController.text) ||
        l10n
            .text(option.mode.titleKey)
            .toLowerCase()
            .contains(_searchController.text.trim().toLowerCase());
  }

  int _modeCount(TransportMode? mode) {
    return widget.options.where((option) {
      if (mode != null && option.mode != mode) return false;
      if (_areaId != 'all' && !option.servesArea(_areaId)) return false;
      final l10n = AppLocalizations.of(context);
      return option.matches(_searchController.text) ||
          l10n
              .text(option.mode.titleKey)
              .toLowerCase()
              .contains(_searchController.text.trim().toLowerCase());
    }).length;
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _areaId = 'all';
      _mode = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final options = widget.options.where(_matchesFilters).toList()
      ..sort((a, b) {
        final origin = a.origin.compareTo(b.origin);
        return origin != 0 ? origin : a.destination.compareTo(b.destination);
      });
    final presentModes = widget.options.map((option) => option.mode).toSet();
    final facilities =
        (widget.directoryStore?.contacts ?? const <DirectoryContact>[])
            .where(
              (contact) =>
                  contact.category == DirectoryCategory.transportation,
            )
            .toList()
          ..sort((a, b) => a.name.compareTo(b.name));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.text('transportGuide'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.text('transportGuideTitle'),
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.text('transportGuideSummary'),
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    color: colors.secondaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.schedule_outlined),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(l10n.text('transportFreshnessNotice')),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    key: const Key('suggestTransportAddition'),
                    onPressed: () => Navigator.of(context).pushNamed(
                      AppRoutes.suggest,
                      arguments: const SuggestionRequest(
                        module: SuggestionModule.transport,
                      ),
                    ),
                    icon: const Icon(Icons.add_road_outlined),
                    label: Text(l10n.text('suggestTransportAddition')),
                  ),
                  if (facilities.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Text(
                      l10n.text('transportFacilitiesTitle'),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.text('transportFacilitiesBody'),
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final contact in facilities)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ActionChip(
                                key: Key('transport-facility-${contact.id}'),
                                avatar: const Icon(
                                  Icons.location_on_outlined,
                                  size: 18,
                                ),
                                label: Text(contact.name),
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (context) => DirectoryDetailScreen(
                                      contact: contact,
                                      store: widget.directoryStore!,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  TextField(
                    key: const Key('transportSearch'),
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: l10n.text('transportSearchHint'),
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
                    key: ValueKey('transport-area-$_areaId'),
                    initialValue: _areaId,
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
                      for (final area in widget.areas)
                        DropdownMenuItem(
                          value: area.id,
                          child: Text(area.name),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _areaId = value);
                    },
                  ),
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoiceChip(
                          key: const Key('modeFilter-all'),
                          selected: _mode == null,
                          label: Text(
                            '${l10n.text('allModes')} (${_modeCount(null)})',
                          ),
                          onSelected: (_) => setState(() => _mode = null),
                        ),
                        for (final mode in TransportMode.values)
                          if (presentModes.contains(mode))
                            ChoiceChip(
                              key: Key('modeFilter-${mode.name}'),
                              selected: _mode == mode,
                              avatar: Icon(
                                transportModeIcon(mode),
                                size: 18,
                              ),
                              label: Text(
                                '${l10n.text(mode.titleKey)} (${_modeCount(mode)})',
                              ),
                              onSelected: (_) => setState(() => _mode = mode),
                            ),
                        if (_mode != null ||
                            _areaId != 'all' ||
                            _searchController.text.isNotEmpty)
                          ActionChip(
                            avatar: const Icon(Icons.filter_alt_off, size: 18),
                            label: Text(l10n.text('clearFilters')),
                            onPressed: _clearFilters,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    '${options.length} ${l10n.text('transportOptionsFound')}',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  if (options.isEmpty)
                    Card(
                      child: AppStatusView(
                        status: AppStatus.empty,
                        title: l10n.text('noTransportOptions'),
                        message: l10n.text('noTransportOptionsMessage'),
                      ),
                    )
                  else
                    for (final option in options)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: TransportOptionCard(
                          key: Key('transport-option-${option.id}'),
                          option: option,
                        ),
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
