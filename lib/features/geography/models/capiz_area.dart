enum AreaKind { city, municipality }

class BarangayArea {
  const BarangayArea({required this.code, required this.name});

  final String code;
  final String name;
}

class CapizArea {
  const CapizArea({
    required this.id,
    required this.name,
    required this.code,
    required this.kind,
    required this.sourceTitle,
    required this.sourceUrl,
    required this.checkedOn,
    required this.barangays,
    this.officialName,
  });

  final String id;
  final String name;
  final String? officialName;
  final String code;
  final AreaKind kind;
  final String sourceTitle;
  final String sourceUrl;
  final String checkedOn;
  final List<BarangayArea> barangays;

  bool matches(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return true;
    return name.toLowerCase().contains(normalized) ||
        (officialName ?? '').toLowerCase().contains(normalized) ||
        barangays.any(
          (barangay) => barangay.name.toLowerCase().contains(normalized),
        );
  }
}
