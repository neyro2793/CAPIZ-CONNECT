import '../../directory/models/directory_contact.dart';
import '../../explore/models/explore_place.dart';
import '../../transport/models/transport_option.dart';

abstract final class PublishedContentCodec {
  static Map<String, Object?> directory(DirectoryContact contact) => {
    'id': contact.id,
    'name': contact.name,
    'agency': contact.agency,
    'category': contact.category.name,
    'municipality': contact.municipality,
    'areaId': contact.areaId,
    'barangay': contact.barangay,
    'address': contact.address,
    'phoneNumbers': contact.phoneNumbers
        .map((channel) => {'label': channel.label, 'value': channel.value})
        .toList(),
    'emailAddresses': contact.emailAddresses
        .map((channel) => {'label': channel.label, 'value': channel.value})
        .toList(),
    'websiteUrl': contact.websiteUrl,
    'socialUrl': contact.socialUrl,
    'sourceTitle': contact.sourceTitle,
    'sourceUrl': contact.sourceUrl,
    'checkedOn': contact.lastVerifiedOn,
    'serviceNotes': contact.serviceNotes,
    'verification': contact.verification.name,
  };

  static DirectoryContact? parseDirectory(Map<String, Object?> json) {
    final id = _required(json, 'id');
    final name = _required(json, 'name');
    final agency = _required(json, 'agency');
    final municipality = _required(json, 'municipality');
    final sourceTitle = _required(json, 'sourceTitle');
    final sourceUrl = _https(json['sourceUrl']);
    final checkedOn = _required(json, 'checkedOn');
    final category = _enumByName(DirectoryCategory.values, json['category']);
    if ([
          id,
          name,
          agency,
          municipality,
          sourceTitle,
          checkedOn,
        ].any((value) => value == null) ||
        sourceUrl == null ||
        category == null) {
      return null;
    }
    final phones = _channels(json['phoneNumbers']);
    final emails = _channels(json['emailAddresses']);
    if (phones == null || emails == null) return null;
    return DirectoryContact(
      id: id!,
      name: name!,
      agency: agency!,
      category: category,
      municipality: municipality!,
      areaId: _optional(json, 'areaId'),
      barangay: _optional(json, 'barangay'),
      address: _optional(json, 'address'),
      phoneNumbers: phones,
      emailAddresses: emails,
      websiteUrl: _optionalHttps(json['websiteUrl']),
      socialUrl: _optionalHttps(json['socialUrl']),
      sourceTitle: sourceTitle!,
      sourceUrl: sourceUrl,
      lastVerifiedOn: checkedOn!,
      serviceNotes: _optional(json, 'serviceNotes'),
      verification:
          _enumByName(DirectoryVerification.values, json['verification']) ??
          DirectoryVerification.sourceChecked,
    );
  }

  static Map<String, Object?> transport(TransportOption option) => {
    'id': option.id,
    'origin': option.origin,
    'destination': option.destination,
    'originAreaId': option.originAreaId,
    'destinationAreaId': option.destinationAreaId,
    'mode': option.mode.name,
    'boardingPoint': option.boardingPoint,
    'operatorName': option.operatorName,
    'fare': option.fare,
    'schedule': option.schedule,
    'serviceNotes': option.serviceNotes,
    'sourceTitle': option.sourceTitle,
    'sourceUrl': option.sourceUrl,
    'checkedOn': option.checkedOn,
  };

  static TransportOption? parseTransport(Map<String, Object?> json) {
    final id = _required(json, 'id');
    final origin = _required(json, 'origin');
    final destination = _required(json, 'destination');
    final boardingPoint = _required(json, 'boardingPoint');
    final sourceTitle = _required(json, 'sourceTitle');
    final sourceUrl = _https(json['sourceUrl']);
    final checkedOn = _required(json, 'checkedOn');
    final mode = _enumByName(TransportMode.values, json['mode']);
    if ([
          id,
          origin,
          destination,
          boardingPoint,
          sourceTitle,
          checkedOn,
        ].any((value) => value == null) ||
        sourceUrl == null ||
        mode == null) {
      return null;
    }
    return TransportOption(
      id: id!,
      origin: origin!,
      destination: destination!,
      originAreaId: _optional(json, 'originAreaId'),
      destinationAreaId: _optional(json, 'destinationAreaId'),
      mode: mode,
      boardingPoint: boardingPoint!,
      operatorName: _optional(json, 'operatorName'),
      fare: _optional(json, 'fare'),
      schedule: _optional(json, 'schedule'),
      serviceNotes: _optional(json, 'serviceNotes'),
      sourceTitle: sourceTitle!,
      sourceUrl: sourceUrl,
      checkedOn: checkedOn!,
    );
  }

  static Map<String, Object?> explore(ExplorePlace place) => {
    'id': place.id,
    'areaId': place.areaId,
    'name': place.name,
    'category': place.category.name,
    'summary': place.summary,
    'location': place.location,
    'openingHours': place.openingHours,
    'websiteUrl': place.websiteUrl,
    'phoneNumbers': place.phoneNumbers,
    'sourceTitle': place.sourceTitle,
    'sourceUrl': place.sourceUrl,
    'checkedOn': place.checkedOn,
  };

  static ExplorePlace? parseExplore(Map<String, Object?> json) {
    final id = _required(json, 'id');
    final areaId = _required(json, 'areaId');
    final name = _required(json, 'name');
    final summary = _required(json, 'summary');
    final sourceTitle = _required(json, 'sourceTitle');
    final sourceUrl = _https(json['sourceUrl']);
    final checkedOn = _required(json, 'checkedOn');
    final category = _enumByName(ExploreCategory.values, json['category']);
    if ([
          id,
          areaId,
          name,
          summary,
          sourceTitle,
          checkedOn,
        ].any((value) => value == null) ||
        sourceUrl == null ||
        category == null) {
      return null;
    }
    if ((category == ExploreCategory.shopping ||
            category == ExploreCategory.dining) &&
        areaId != 'roxas-city') {
      return null;
    }
    final phoneNumbers = _stringList(json['phoneNumbers']);
    if (phoneNumbers == null) return null;
    return ExplorePlace(
      id: id!,
      areaId: areaId!,
      name: name!,
      category: category,
      summary: summary!,
      location: _optional(json, 'location'),
      openingHours: _optional(json, 'openingHours'),
      websiteUrl: _optionalHttps(json['websiteUrl']),
      phoneNumbers: phoneNumbers,
      sourceTitle: sourceTitle!,
      sourceUrl: sourceUrl,
      checkedOn: checkedOn!,
    );
  }
}

String? _required(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) return null;
  return value.trim();
}

String? _optional(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is! String || value.trim().isEmpty) return null;
  return value.trim();
}

String? _https(Object? value) {
  if (value is! String) return null;
  final uri = Uri.tryParse(value.trim());
  if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) return null;
  return uri.toString();
}

String? _optionalHttps(Object? value) {
  if (value == null || value == '') return null;
  return _https(value);
}

List<ContactChannel>? _channels(Object? value) {
  if (value == null) return const [];
  if (value is! List) return null;
  final channels = <ContactChannel>[];
  for (final item in value) {
    if (item is! Map) return null;
    final label = item['label'];
    final channelValue = item['value'];
    if (label is! String || channelValue is! String) return null;
    channels.add(ContactChannel(label: label, value: channelValue));
  }
  return channels;
}

List<String>? _stringList(Object? value) {
  if (value == null) return const [];
  if (value is! List) return null;
  final values = <String>[];
  for (final item in value) {
    if (item is! String) return null;
    values.add(item);
  }
  return values;
}

T? _enumByName<T extends Enum>(List<T> values, Object? name) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  return null;
}
