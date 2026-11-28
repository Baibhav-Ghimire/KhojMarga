class PermitInfo {
  final String code;
  final String name;
  final String fee;
  final String notes;

  const PermitInfo({
    required this.code,
    required this.name,
    required this.fee,
    this.notes = '',
  });
}

class ItineraryDay {
  final int day;
  final String title;
  final String description;
  final int? altitudeMeters;
  final String? distanceKm;

  const ItineraryDay({
    required this.day,
    required this.title,
    required this.description,
    this.altitudeMeters,
    this.distanceKm,
  });
}

class TrekModel {
  final String id;
  final String name;
  final String region;
  final String difficulty;
  final int durationDays;
  final String bestSeason;
  final int maxAltitude;
  final List<PermitInfo> requiredPermits;
  final List<ItineraryDay> itinerary;

  const TrekModel({
    required this.id,
    required this.name,
    required this.region,
    required this.difficulty,
    required this.durationDays,
    required this.bestSeason,
    required this.maxAltitude,
    required this.requiredPermits,
    required this.itinerary,
  });
}