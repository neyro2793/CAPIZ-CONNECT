enum DirectoryCategory {
  hospitals,
  fire,
  police,
  emergency,
  government,
  utilities,
  transportation,
  otherServices,
}

extension DirectoryCategoryLabel on DirectoryCategory {
  String get titleKey => switch (this) {
    DirectoryCategory.hospitals => 'hospitals',
    DirectoryCategory.fire => 'fire',
    DirectoryCategory.police => 'police',
    DirectoryCategory.emergency => 'emergency',
    DirectoryCategory.government => 'government',
    DirectoryCategory.utilities => 'utilities',
    DirectoryCategory.transportation => 'transportation',
    DirectoryCategory.otherServices => 'otherServices',
  };
}

enum DirectoryVerification { sourceChecked, needsUpdating }

class ContactChannel {
  const ContactChannel({required this.label, required this.value});

  final String label;
  final String value;
}

class DirectoryContact {
  const DirectoryContact({
    required this.id,
    required this.name,
    required this.agency,
    required this.category,
    required this.municipality,
    required this.sourceTitle,
    required this.sourceUrl,
    required this.lastVerifiedOn,
    this.areaId,
    this.barangay,
    this.address,
    this.phoneNumbers = const [],
    this.emailAddresses = const [],
    this.websiteUrl,
    this.socialUrl,
    this.serviceNotes,
    this.verification = DirectoryVerification.sourceChecked,
  });

  final String id;
  final String name;
  final String agency;
  final DirectoryCategory category;
  final String municipality;
  final String? areaId;
  final String? barangay;
  final String? address;
  final List<ContactChannel> phoneNumbers;
  final List<ContactChannel> emailAddresses;
  final String? websiteUrl;
  final String? socialUrl;
  final String sourceTitle;
  final String sourceUrl;
  final String lastVerifiedOn;
  final String? serviceNotes;
  final DirectoryVerification verification;

  bool matches(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return true;
    return [
      name,
      agency,
      municipality,
      barangay ?? '',
      address ?? '',
      serviceNotes ?? '',
      ...phoneNumbers.map((channel) => channel.value),
      ...emailAddresses.map((channel) => channel.value),
    ].any((value) => value.toLowerCase().contains(normalized));
  }
}

class DirectorySearchRequest {
  const DirectorySearchRequest({
    this.query = '',
    this.municipality = 'all',
    this.favoritesOnly = false,
  });

  final String query;
  final String municipality;
  final bool favoritesOnly;
}

class CorrectionDraft {
  const CorrectionDraft({
    required this.id,
    required this.contactId,
    required this.contactName,
    required this.details,
    required this.createdAt,
    this.sourceUrl,
  });

  final String id;
  final String contactId;
  final String contactName;
  final String details;
  final String? sourceUrl;
  final DateTime createdAt;

  Map<String, Object?> toJson() => {
    'id': id,
    'contactId': contactId,
    'contactName': contactName,
    'details': details,
    'sourceUrl': sourceUrl,
    'createdAt': createdAt.toIso8601String(),
  };

  static CorrectionDraft? tryParse(Map<String, Object?> json) {
    final id = json['id'];
    final contactId = json['contactId'];
    final contactName = json['contactName'];
    final details = json['details'];
    final createdAt = DateTime.tryParse(json['createdAt']?.toString() ?? '');
    if (id is! String ||
        contactId is! String ||
        contactName is! String ||
        details is! String ||
        createdAt == null) {
      return null;
    }
    return CorrectionDraft(
      id: id,
      contactId: contactId,
      contactName: contactName,
      details: details,
      sourceUrl: json['sourceUrl']?.toString(),
      createdAt: createdAt,
    );
  }
}
