enum ExploreCategory {
  nature,
  heritage,
  beach,
  culture,
  shopping,
  dining,
  stay,
}

class ExplorePlace {
  const ExplorePlace({
    required this.id,
    required this.areaId,
    required this.name,
    required this.category,
    required this.summary,
    required this.sourceTitle,
    required this.sourceUrl,
    required this.checkedOn,
    this.location,
    this.openingHours,
    this.websiteUrl,
    this.phoneNumbers = const [],
  });

  final String id;
  final String areaId;
  final String name;
  final ExploreCategory category;
  final String summary;
  final String sourceTitle;
  final String sourceUrl;
  final String checkedOn;
  final String? location;
  final String? openingHours;
  final String? websiteUrl;
  final List<String> phoneNumbers;

  bool matches(String query, String areaName) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return true;
    return [
      name,
      areaName,
      summary,
      location ?? '',
    ].any((value) => value.toLowerCase().contains(normalized));
  }
}
