enum TrekDifficulty {
  easy('Easy'),
  moderate('Moderate'),
  challenging('Challenging');

  final String label;
  const TrekDifficulty(this.label);
}

enum DurationRange {
  short('<7d'),
  medium('7–12d'),
  long('13d+');

  final String label;
  const DurationRange(this.label);

  bool matches(int days) {
    switch (this) {
      case DurationRange.short:
        return days < 7;
      case DurationRange.medium:
        return days >= 7 && days <= 12;
      case DurationRange.long:
        return days >= 13;
    }
  }
}

enum SeasonStatus {
  peak('Peak'),
  good('Good'),
  offSeason('Monsoon / Winter Off-Season');

  final String label;
  const SeasonStatus(this.label);
}

class ItineraryDay {
  final int day;
  final String title;
  final int maxElevationMeters;
  final String walkingHours;
  final String accommodation;
  final String meals;
  final String description;

  const ItineraryDay({
    required this.day,
    required this.title,
    required this.maxElevationMeters,
    required this.walkingHours,
    required this.accommodation,
    required this.meals,
    required this.description,
  });
}

class TrekPermit {
  final String name;
  final String authority;
  final String feeNpr;
  final String feeUsd;
  final String notes;

  const TrekPermit({
    required this.name,
    required this.authority,
    required this.feeNpr,
    required this.feeUsd,
    required this.notes,
  });
}

class MonthSeasonInfo {
  final String month;
  final SeasonStatus status;
  final String tempRange;
  final String note;

  const MonthSeasonInfo({
    required this.month,
    required this.status,
    required this.tempRange,
    required this.note,
  });
}

class Trek {
  final String id;
  final String title;
  final String region;
  final TrekDifficulty difficulty;
  final int durationDays;
  final int maxAltitudeMeters;
  final List<String> bestSeasons;
  final String imageUrl;
  final String distanceKm;
  final String startPoint;
  final String endPoint;
  final String accommodationStyle;
  final String overview;
  final List<String> highlights;
  final String altitudeSafetySummary;
  final List<String> amsTips;
  final List<ItineraryDay> itinerary;
  final List<TrekPermit> permits;
  final List<MonthSeasonInfo> monthlyGuide;

  const Trek({
    required this.id,
    required this.title,
    required this.region,
    required this.difficulty,
    required this.durationDays,
    required this.maxAltitudeMeters,
    required this.bestSeasons,
    required this.imageUrl,
    required this.distanceKm,
    required this.startPoint,
    required this.endPoint,
    required this.accommodationStyle,
    required this.overview,
    required this.highlights,
    required this.altitudeSafetySummary,
    required this.amsTips,
    required this.itinerary,
    required this.permits,
    required this.monthlyGuide,
  });

  String get formattedAltitude {
    final str = maxAltitudeMeters.toString();
    if (str.length <= 3) return '${str}m';
    final prefix = str.substring(0, str.length - 3);
    final suffix = str.substring(str.length - 3);
    return '$prefix,${suffix}m';
  }

  String get primarySeasonsLabel => bestSeasons.join(' · ');
}