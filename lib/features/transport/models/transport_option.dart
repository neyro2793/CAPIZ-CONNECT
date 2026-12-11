enum TransportMode { bus, van, jeepney, tricycle, ferry, airplane, other }

extension TransportModeLabel on TransportMode {
  String get titleKey => switch (this) {
    TransportMode.bus => 'transportModeBus',
    TransportMode.van => 'transportModeVan',
    TransportMode.jeepney => 'transportModeJeepney',
    TransportMode.tricycle => 'transportModeTricycle',
    TransportMode.ferry => 'transportModeFerry',
    TransportMode.airplane => 'transportModeAirplane',
    TransportMode.other => 'transportModeOther',
  };
}

class TransportOption {
  const TransportOption({
    required this.id,
    required this.origin,
    required this.destination,
    required this.mode,
    required this.boardingPoint,
    required this.sourceTitle,
    required this.sourceUrl,
    required this.checkedOn,
    this.originAreaId,
    this.destinationAreaId,
    this.operatorName,
    this.fare,
    this.schedule,
    this.serviceNotes,
  });

  final String id;
  final String origin;
  final String destination;
  final String? originAreaId;
  final String? destinationAreaId;
  final TransportMode mode;
  final String boardingPoint;
  final String? operatorName;
  final String? fare;
  final String? schedule;
  final String? serviceNotes;
  final String sourceTitle;
  final String sourceUrl;
  final String checkedOn;

  bool matches(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return true;
    return [
      origin,
      destination,
      boardingPoint,
      operatorName ?? '',
      fare ?? '',
      schedule ?? '',
      serviceNotes ?? '',
    ].any((value) => value.toLowerCase().contains(normalized));
  }

  bool servesArea(String areaId) {
    return originAreaId == areaId || destinationAreaId == areaId;
  }
}
