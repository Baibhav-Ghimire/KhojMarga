import 'package:cloud_firestore/cloud_firestore.dart';

enum TrekDifficulty {
  easy('Easy'),
  moderate('Moderate'),
  challenging('Challenging');

  final String label;
  const TrekDifficulty(this.label);

  static TrekDifficulty fromString(String val) {
    switch (val.trim().toLowerCase()) {
      case 'easy':
        return TrekDifficulty.easy;
      case 'moderate':
        return TrekDifficulty.moderate;
      case 'challenging':
      case 'strenuous':
        return TrekDifficulty.challenging;
      default:
        return TrekDifficulty.moderate;
    }
  }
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

  static DurationRange? fromString(String? val) {
    if (val == null) return null;
    switch (val.toLowerCase()) {
      case 'short':
      case '<7d':
      case '1-5d':
        return DurationRange.short;
      case 'medium':
      case '7–12d':
      case '6-10d':
        return DurationRange.medium;
      case 'long':
      case '13d+':
      case '11d+':
        return DurationRange.long;
      default:
        return null;
    }
  }
}

enum SeasonStatus {
  peak('Peak'),
  good('Good'),
  offSeason('Monsoon / Winter Off-Season');

  final String label;
  const SeasonStatus(this.label);

  static SeasonStatus fromString(String val) {
    switch (val.trim().toLowerCase()) {
      case 'peak':
        return SeasonStatus.peak;
      case 'good':
        return SeasonStatus.good;
      default:
        return SeasonStatus.offSeason;
    }
  }
}

class ItineraryDay {
  final int day;
  final String title;
  final int maxElevationMeters;
  final String walkingHours;
  final String accommodation;
  final String meals;
  final String description;
  final String? startPoint;
  final String? endPoint;

  const ItineraryDay({
    required this.day,
    required this.title,
    required this.maxElevationMeters,
    required this.walkingHours,
    required this.accommodation,
    required this.meals,
    required this.description,
    this.startPoint,
    this.endPoint,
  });

  // Backward compatibility getters
  int get altitudeMeters => maxElevationMeters;

  factory ItineraryDay.fromMap(Map<String, dynamic> map) {
    return ItineraryDay(
      day: (map['day'] as num?)?.toInt() ?? (map['dayNumber'] as num?)?.toInt() ?? 1,
      title: map['title'] as String? ?? 'Trek Day',
      maxElevationMeters: (map['maxElevationMeters'] as num?)?.toInt() ??
          (map['altitudeMeters'] as num?)?.toInt() ??
          (map['endAltitudeMeters'] as num?)?.toInt() ??
          0,
      walkingHours: map['walkingHours'] != null
          ? map['walkingHours'].toString()
          : '4-6 hrs',
      accommodation: map['accommodation'] as String? ?? 'Teahouse',
      meals: map['meals'] as String? ?? 'BLD',
      description: map['description'] as String? ?? '',
      startPoint: map['startPoint'] as String?,
      endPoint: map['endPoint'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'day': day,
      'dayNumber': day,
      'title': title,
      'maxElevationMeters': maxElevationMeters,
      'altitudeMeters': maxElevationMeters,
      'walkingHours': walkingHours,
      'accommodation': accommodation,
      'meals': meals,
      'description': description,
      if (startPoint != null) 'startPoint': startPoint,
      if (endPoint != null) 'endPoint': endPoint,
    };
  }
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

  // Compatibility getters
  String get code => name.split(' ').first;
  String get fee => feeNpr.isNotEmpty ? feeNpr : feeUsd;
  String get issuingAuthority => authority;

  factory TrekPermit.fromMap(Map<String, dynamic> map) {
    return TrekPermit(
      name: map['name'] as String? ?? 'Permit',
      authority: (map['authority'] as String?) ?? (map['issuingAuthority'] as String?) ?? 'Government of Nepal',
      feeNpr: map['feeNpr'] as String? ?? (map['fee'] as String? ?? 'NPR 3,000'),
      feeUsd: map['feeUsd'] as String? ?? '\$30 USD',
      notes: map['notes'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'authority': authority,
      'issuingAuthority': authority,
      'feeNpr': feeNpr,
      'feeUsd': feeUsd,
      'fee': feeNpr,
      'notes': notes,
    };
  }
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

  factory MonthSeasonInfo.fromMap(Map<String, dynamic> map) {
    return MonthSeasonInfo(
      month: map['month'] as String? ?? 'Jan',
      status: SeasonStatus.fromString(map['status'] as String? ?? 'good'),
      tempRange: map['tempRange'] as String? ?? '-5°C to 10°C',
      note: map['note'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'month': month,
      'status': status.name,
      'tempRange': tempRange,
      'note': note,
    };
  }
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
  final List<String> searchKeywords;
  final bool isPublished;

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
    this.searchKeywords = const [],
    this.isPublished = true,
  });

  // Standardized Getters for US 2.1 & US 2.2 Compatibility
  String get name => title;
  String get summary => overview;
  String get description => overview;
  int get maxAltitude => maxAltitudeMeters;
  List<String> get seasons => bestSeasons;
  String get bestSeason => bestSeasons.join(' & ');
  String get heroImageUrl => imageUrl;
  List<TrekPermit> get requiredPermits => permits;

  String get formattedAltitude {
    final str = maxAltitudeMeters.toString();
    if (str.length <= 3) return '${str}m';
    final prefix = str.substring(0, str.length - 3);
    final suffix = str.substring(str.length - 3);
    return '$prefix,${suffix}m';
  }

  String get primarySeasonsLabel => bestSeasons.join(' · ');

  factory Trek.fromMap(Map<String, dynamic> data, String id) {
    List<T> parseList<T>(dynamic val, T Function(dynamic) mapper) {
      if (val is List) return val.map((e) => mapper(e)).toList();
      return [];
    }

    final bestSeasonsRaw = data['bestSeasons'] as List? ?? data['seasons'] as List? ?? [];
    final bestSeasonsList = bestSeasonsRaw.map((e) => e.toString()).toList();

    final difficultyRaw = data['difficulty'] as String? ?? 'Moderate';
    final diffEnum = TrekDifficulty.fromString(difficultyRaw);

    final keywordsList = (data['searchKeywords'] as List?)?.map((e) => e.toString()).toList() ?? [];

    return Trek(
      id: id,
      title: (data['title'] as String?) ?? (data['name'] as String?) ?? 'Nepal Trek',
      region: data['region'] as String? ?? 'Annapurna',
      difficulty: diffEnum,
      durationDays: (data['durationDays'] as num?)?.toInt() ?? 7,
      maxAltitudeMeters: (data['maxAltitudeMeters'] as num?)?.toInt() ??
          (data['maxAltitude'] as num?)?.toInt() ??
          4000,
      bestSeasons: bestSeasonsList.isNotEmpty ? bestSeasonsList : ['Spring', 'Autumn'],
      imageUrl: (data['imageUrl'] as String?) ??
          (data['heroImageUrl'] as String?) ??
          (data['heroUrl'] as String?) ??
          'https://images.unsplash.com/photo-1544735716-392fe2489ffa?w=800',
      distanceKm: data['distanceKm'] as String? ?? '60 km',
      startPoint: data['startPoint'] as String? ?? 'Pokhara',
      endPoint: data['endPoint'] as String? ?? 'Pokhara',
      accommodationStyle: data['accommodationStyle'] as String? ?? 'Teahouse',
      overview: (data['overview'] as String?) ?? (data['summary'] as String?) ?? (data['description'] as String?) ?? '',
      highlights: parseList<String>(data['highlights'], (e) => e.toString()),
      altitudeSafetySummary: (data['altitudeSafetySummary'] as String?) ?? (data['altitudeSafetyNote'] as String?) ?? '',
      amsTips: parseList<String>(data['amsTips'], (e) => e.toString()),
      itinerary: parseList<ItineraryDay>(data['itinerary'], (e) => ItineraryDay.fromMap(e as Map<String, dynamic>)),
      permits: parseList<TrekPermit>(data['permits'], (e) => TrekPermit.fromMap(e as Map<String, dynamic>)),
      monthlyGuide: parseList<MonthSeasonInfo>(data['monthlyGuide'], (e) => MonthSeasonInfo.fromMap(e as Map<String, dynamic>)),
      searchKeywords: keywordsList,
      isPublished: data['isPublished'] as bool? ?? true,
    );
  }

  factory Trek.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    return Trek.fromMap(doc.data() ?? {}, doc.id);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'name': title,
      'region': region,
      'difficulty': difficulty.label,
      'durationDays': durationDays,
      'maxAltitudeMeters': maxAltitudeMeters,
      'maxAltitude': maxAltitudeMeters,
      'bestSeasons': bestSeasons,
      'seasons': bestSeasons,
      'imageUrl': imageUrl,
      'heroImageUrl': imageUrl,
      'distanceKm': distanceKm,
      'startPoint': startPoint,
      'endPoint': endPoint,
      'accommodationStyle': accommodationStyle,
      'overview': overview,
      'summary': overview,
      'description': overview,
      'highlights': highlights,
      'altitudeSafetySummary': altitudeSafetySummary,
      'amsTips': amsTips,
      'itinerary': itinerary.map((e) => e.toMap()).toList(),
      'permits': permits.map((e) => e.toMap()).toList(),
      'monthlyGuide': monthlyGuide.map((e) => e.toMap()).toList(),
      'searchKeywords': searchKeywords,
      'isPublished': isPublished,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}

// Typedef for seamless compatibility with code using TrekModel
typedef TrekModel = Trek;
