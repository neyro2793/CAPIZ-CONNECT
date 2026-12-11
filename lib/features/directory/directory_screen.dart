import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/widgets/app_status_view.dart';
import '../suggestions/models/content_suggestion.dart';
import 'data/directory_store.dart';
import 'directory_detail_screen.dart';
import 'models/directory_contact.dart';
import 'saved_contacts_screen.dart';

class DirectoryScreen extends StatefulWidget {
  const DirectoryScreen({
    required this.store,
    this.initialRequest = const DirectorySearchRequest(),
    super.key,
  });

  final DirectoryStore store;
  final DirectorySearchRequest initialRequest;

  @override
  State<DirectoryScreen> createState() => _DirectoryScreenState();
}

class _DirectoryScreenState extends State<DirectoryScreen> {
  late final TextEditingController _searchController;
  DirectoryCategory? _category;
  late String _municipality;
  late bool _favoritesOnly;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.initialRequest.query,
    );
    _municipality = widget.initialRequest.municipality;
    _favoritesOnly = widget.initialRequest.favoritesOnly;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matchesNonCategoryFilters(DirectoryContact contact) {
    if (_municipality != 'all' &&
        !widget.store.matchesArea(contact, _municipality)) {
      return false;
    }
    if (_favoritesOnly && !widget.store.isFavorite(contact.id)) return false;
    return contact.matches(_searchController.text) ||
        AppLocalizations.of(context)
            .text(contact.category.titleKey)
            .toLowerCase()
            .contains(_searchController.text.trim().toLowerCase());
  }

  int _categoryCount(DirectoryCategory? category) {
    return widget.store.contacts.where((contact) {
      return (category == null || contact.category == category) &&
          _matchesNonCategoryFilters(contact);
    }).length;
  }

  List<DirectoryContact> _filteredContacts() {
    final contacts = widget.store.contacts.where((contact) {
      return (_category == null || contact.category == _category) &&
          _matchesNonCategoryFilters(contact);
    }).toList();
    contacts.sort((a, b) => a.name.compareTo(b.name));
    return contacts;
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _category = null;
      _municipality = 'all';
      _favoritesOnly = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final municipalities = widget.store.municipalities;
        if (_municipality != 'all' && !municipalities.contains(_municipality)) {
          _municipality = 'all';
        }
        final contacts = _filteredContacts();

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.text('directory')),
            actions: [
              IconButton(
                key: const Key('savedContactsButton'),
                tooltip: l10n.text('savedRecent'),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) =>
                        SavedContactsScreen(store: widget.store),
                  ),
                ),
                icon: const Icon(Icons.bookmark_border),
              ),
              IconButton(
                key: const Key('correctionDraftsButton'),
                tooltip: l10n.text('mySuggestions'),
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.suggestions),
                icon: const Icon(Icons.outbox_outlined),
              ),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.text('directoryTagline'),
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.text('directoryDescription'),
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        key: const Key('suggestDirectoryAddition'),
                        onPressed: () => Navigator.of(context).pushNamed(
                          AppRoutes.suggest,
                          arguments: const SuggestionRequest(
                            module: SuggestionModule.directory,
                          ),
                        ),
                        icon: const Icon(Icons.person_add_alt_outlined),
                        label: Text(l10n.text('suggestDirectoryAddition')),
                      ),
                      const SizedBox(height: 16),
                      Card(
                        color: colors.secondaryContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.offline_pin_outlined),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(l10n.text('directoryDataNotice')),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      TextField(
                        key: const Key('directorySearch'),
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: l10n.text('directorySearchHint'),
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
                        key: ValueKey('municipality-$_municipality'),
                        isExpanded: true,
                        initialValue: _municipality,
                        decoration: InputDecoration(
                          labelText: l10n.text('areaLabel'),
                          prefixIcon: const Icon(Icons.location_on_outlined),
                        ),
                        items: [
                          DropdownMenuItem(
                            value: 'all',
                            child: Text(l10n.text('allCapiz')),
                          ),
                          for (final municipality in municipalities)
                            DropdownMenuItem(
                              value: municipality,
                              child: Text(municipality),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _municipality = value);
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            FilterChip(
                              key: const Key('favoritesFilter'),
                              selected: _favoritesOnly,
                              avatar: const Icon(
                                Icons.favorite_border,
                                size: 18,
                              ),
                              label: Text(l10n.text('favoritesOnly')),
                              onSelected: (value) =>
                                  setState(() => _favoritesOnly = value),
                            ),
                            if (_category != null ||
                                _municipality != 'all' ||
                                _favoritesOnly ||
                                _searchController.text.isNotEmpty)
                              ActionChip(
                                avatar: const Icon(
                                  Icons.filter_alt_off,
                                  size: 18,
                                ),
                                label: Text(l10n.text('clearFilters')),
                                onPressed: _clearFilters,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        l10n.text('browseCategories'),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ChoiceChip(
                            selected: _category == null,
                            label: Text(
                              '${l10n.text('allCategories')} (${_categoryCount(null)})',
                            ),
                            onSelected: (_) => setState(() => _category = null),
                          ),
                          for (final category in DirectoryCategory.values)
                            ChoiceChip(
                              key: Key('category-${category.name}'),
                              selected: _category == category,
                              label: Text(
                                '${l10n.text(category.titleKey)} (${_categoryCount(category)})',
                              ),
                              onSelected: (_) =>
                                  setState(() => _category = category),
                            ),
                        ],
                      ),
                      if (_category == DirectoryCategory.transportation) ...[
                        Card(
                          key: const Key('transportGuideShortcut'),
                          color: colors.primaryContainer,
                          child: ListTile(
                            leading: const Icon(Icons.route_outlined),
                            title: Text(l10n.text('transportGuideTitle')),
                            subtitle: Text(l10n.text('transportGuideSummary')),
                            trailing: const Icon(Icons.arrow_forward),
                            onTap: () =>
                                Navigator.of(context)
                                    .pushNamed(AppRoutes.transport),
                          ),
                        ),
                        const SizedBox(height: 18),
                      ],
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.text('publicContacts'),
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                          Text(
                            '${contacts.length} ${l10n.text('contactsFound')}',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (contacts.isEmpty)
                        Card(
                          child: AppStatusView(
                            status: AppStatus.empty,
                            title: l10n.text(
                              widget.store.contacts.isEmpty
                                  ? 'directoryEmptyTitle'
                                  : 'noContactMatches',
                            ),
                            message: l10n.text(
                              widget.store.contacts.isEmpty
                                  ? 'directoryEmptyMessage'
                                  : 'tryAnotherSearch',
                            ),
                          ),
                        )
                      else
                        for (final contact in contacts)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Card(
                              color: colors.surfaceContainerLow,
                              child: ListTile(
                                key: Key('contact-${contact.id}'),
                                minVerticalPadding: 16,
                                leading: CircleAvatar(
                                  backgroundColor: colors.primaryContainer,
                                  child: Icon(
                                    _categoryIcon(contact.category),
                                    color: colors.primary,
                                  ),
                                ),
                                title: Text(
                                  contact.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    '${contact.agency}\n${contact.municipality} • '
                                    '${l10n.text(contact.category.titleKey)}',
                                  ),
                                ),
                                isThreeLine: true,
                                trailing: IconButton(
                                  key: Key('favorite-${contact.id}'),
                                  tooltip: l10n.text(
                                    widget.store.isFavorite(contact.id)
                                        ? 'removeFavorite'
                                        : 'saveFavorite',
                                  ),
                                  onPressed: () =>
                                      widget.store.toggleFavorite(contact.id),
                                  icon: Icon(
                                    widget.store.isFavorite(contact.id)
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                  ),
                                ),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (context) => DirectoryDetailScreen(
                                      contact: contact,
                                      store: widget.store,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

IconData _categoryIcon(DirectoryCategory category) {
  return switch (category) {
    DirectoryCategory.hospitals => Icons.local_hospital_outlined,
    DirectoryCategory.fire => Icons.local_fire_department_outlined,
    DirectoryCategory.police => Icons.local_police_outlined,
    DirectoryCategory.emergency => Icons.emergency_outlined,
    DirectoryCategory.government => Icons.account_balance_outlined,
    DirectoryCategory.utilities => Icons.lightbulb_outline,
    DirectoryCategory.transportation => Icons.directions_bus_outlined,
    DirectoryCategory.otherServices => Icons.support_agent_outlined,
  };
}
