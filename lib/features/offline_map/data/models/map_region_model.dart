class MapRegionModel {
  final String id;
  final String name;
  final double minLat;
  final double maxLat;
  final double minLng;
  final double maxLng;
  final double fileSizeMb;
  final bool isDownloaded;
  final List<String> trailNames;
  final List<List<Map<String, double>>> trailCoordinates;
  final DateTime? lastDownloaded;

  MapRegionModel({
    required this.id,
    required this.name,
    required this.minLat,
    required this.maxLat,
    required this.minLng,
    required this.maxLng,
    required this.fileSizeMb,
    required this.isDownloaded,
    required this.trailNames,
    required this.trailCoordinates,
    this.lastDownloaded,
  });

  MapRegionModel copyWith({
    String? id,
    String? name,
    double? minLat,
    double? maxLat,
    double? minLng,
    double? maxLng,
    double? fileSizeMb,
    bool? isDownloaded,
    List<String>? trailNames,
    List<List<Map<String, double>>>? trailCoordinates,
    DateTime? lastDownloaded,
  }) {
    return MapRegionModel(
      id: id ?? this.id,
      name: name ?? this.name,
      minLat: minLat ?? this.minLat,
      maxLat: maxLat ?? this.maxLat,
      minLng: minLng ?? this.minLng,
      maxLng: maxLng ?? this.maxLng,
      fileSizeMb: fileSizeMb ?? this.fileSizeMb,
      isDownloaded: isDownloaded ?? this.isDownloaded,
      trailNames: trailNames ?? this.trailNames,
      trailCoordinates: trailCoordinates ?? this.trailCoordinates,
      lastDownloaded: lastDownloaded ?? this.lastDownloaded,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'minLat': minLat,
      'maxLat': maxLat,
      'minLng': minLng,
      'maxLng': maxLng,
      'fileSizeMb': fileSizeMb,
      'isDownloaded': isDownloaded,
      'trailNames': trailNames,
      'trailCoordinates': trailCoordinates,
      'lastDownloaded': lastDownloaded?.toIso8601String(),
    };
  }

  factory MapRegionModel.fromJson(Map<String, dynamic> json) {
    var rawCoords = json['trailCoordinates'] as List? ?? [];
    List<List<Map<String, double>>> parsedCoords = [];
    for (var poly in rawCoords) {
      if (poly is List) {
        List<Map<String, double>> polyPoints = [];
        for (var pt in poly) {
          if (pt is Map) {
            polyPoints.add({
              'lat': (pt['lat'] as num?)?.toDouble() ?? 0.0,
              'lng': (pt['lng'] as num?)?.toDouble() ?? 0.0,
            });
          }
        }
        parsedCoords.add(polyPoints);
      }
    }

    return MapRegionModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      minLat: (json['minLat'] as num?)?.toDouble() ?? 0.0,
      maxLat: (json['maxLat'] as num?)?.toDouble() ?? 0.0,
      minLng: (json['minLng'] as num?)?.toDouble() ?? 0.0,
      maxLng: (json['maxLng'] as num?)?.toDouble() ?? 0.0,
      fileSizeMb: (json['fileSizeMb'] as num?)?.toDouble() ?? 0.0,
      isDownloaded: json['isDownloaded'] ?? false,
      trailNames: List<String>.from(json['trailNames'] ?? []),
      trailCoordinates: parsedCoords,
      lastDownloaded: json['lastDownloaded'] != null
          ? DateTime.tryParse(json['lastDownloaded'])
          : null,
    );
  }

  static List<MapRegionModel> sampleRegions() {
    return [
      MapRegionModel(
        id: 'everest_region',
        name: 'Everest Base Camp Region',
        minLat: 27.7,
        maxLat: 28.0,
        minLng: 86.6,
        maxLng: 87.0,
        fileSizeMb: 45.2,
        isDownloaded: false,
        trailNames: ['Lukla to Namche', 'Namche to Tengboche', 'Tengboche to EBC'],
        trailCoordinates: [
          [
            {'lat': 27.6856, 'lng': 86.7288},
            {'lat': 27.7331, 'lng': 86.7126},
            {'lat': 27.8033, 'lng': 86.7131},
          ],
          [
            {'lat': 27.8033, 'lng': 86.7131},
            {'lat': 27.8381, 'lng': 86.7634},
            {'lat': 28.0028, 'lng': 86.8528},
          ],
        ],
      ),
      MapRegionModel(
        id: 'annapurna_region',
        name: 'Annapurna Circuit Region',
        minLat: 28.2,
        maxLat: 28.8,
        minLng: 83.8,
        maxLng: 84.5,
        fileSizeMb: 62.8,
        isDownloaded: false,
        trailNames: ['Besisahar to Chame', 'Chame to Manang', 'Thorong La Pass'],
        trailCoordinates: [
          [
            {'lat': 28.2333, 'lng': 84.3833},
            {'lat': 28.3500, 'lng': 84.4167},
            {'lat': 28.5500, 'lng': 84.2333},
          ],
          [
            {'lat': 28.5500, 'lng': 84.2333},
            {'lat': 28.6667, 'lng': 84.0167},
            {'lat': 28.7833, 'lng': 83.9333},
          ],
        ],
      ),
      MapRegionModel(
        id: 'langtang_region',
        name: 'Langtang Valley Region',
        minLat: 28.1,
        maxLat: 28.3,
        minLng: 85.3,
        maxLng: 85.7,
        fileSizeMb: 34.0,
        isDownloaded: false,
        trailNames: ['Syabrubesi to Lama Hotel', 'Lama Hotel to Langtang Village'],
        trailCoordinates: [
          [
            {'lat': 28.1667, 'lng': 85.3500},
            {'lat': 28.2000, 'lng': 85.4167},
            {'lat': 28.2167, 'lng': 85.5333},
          ],
        ],
      ),
    ];
  }
}
