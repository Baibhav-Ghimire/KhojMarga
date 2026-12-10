import '../domain/track_point.dart';
import '../domain/track_session.dart';

class GpxSerializer {
  static const String namespace = 'http://www.topografix.com/GPX/1/1';

  const GpxSerializer();

  String toGpx(TrackSession session) {
    final buffer = StringBuffer()
      ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
      ..writeln('<gpx version="1.1" creator="KhojMarga" xmlns="$namespace">')
      ..writeln('  <trk>')
      ..writeln('    <name>${_escapeXml(session.name)}</name>')
      ..writeln('    <trkseg>');

    for (final point in session.points) {
      buffer.write(
        '      <trkpt lat="${point.latitude}" lon="${point.longitude}">',
      );
      if (point.elevationMeters != null) {
        buffer.write('<ele>${point.elevationMeters}</ele>');
      }
      buffer
        ..write('<time>${point.timestamp.toUtc().toIso8601String()}</time>')
        ..writeln('</trkpt>');
    }

    buffer
      ..writeln('    </trkseg>')
      ..writeln('  </trk>')
      ..write('</gpx>');
    return buffer.toString();
  }

  List<TrackPoint> fromGpx(String gpx) {
    final points = <TrackPoint>[];
    final trackPointPattern = RegExp(
      r'<(?:[A-Za-z_][\w.-]*:)?trkpt\b([^>]*?)(?:\/>|>([\s\S]*?)<\/(?:[A-Za-z_][\w.-]*:)?trkpt\s*>)',
      caseSensitive: false,
    );

    for (final match in trackPointPattern.allMatches(gpx)) {
      final attributes = _parseAttributes(match.group(1) ?? '');
      final latitude = _parseCoordinate(attributes['lat'], 'lat');
      final longitude = _parseCoordinate(attributes['lon'], 'lon');
      final content = match.group(2) ?? '';
      final elevationText = _elementText(content, 'ele');
      final timeText = _elementText(content, 'time');
      final timestamp = timeText == null
          ? null
          : DateTime.tryParse(_decodeXml(timeText.trim()));

      if (timeText == null || timestamp == null) {
        throw const FormatException(
          'Each GPX track point must contain a valid <time> value.',
        );
      }

      final elevation = elevationText == null
          ? null
          : double.tryParse(_decodeXml(elevationText.trim()));
      if (elevationText != null && (elevation == null || !elevation.isFinite)) {
        throw const FormatException(
          'GPX track point elevation must be a finite number.',
        );
      }

      points.add(
        TrackPoint(
          latitude: latitude,
          longitude: longitude,
          elevationMeters: elevation,
          timestamp: timestamp,
        ),
      );
    }

    if (points.isEmpty &&
        RegExp(r'<(?:[\w.-]+:)?trkpt\b', caseSensitive: false).hasMatch(gpx)) {
      throw const FormatException('GPX contains an invalid track point.');
    }
    return List.unmodifiable(points);
  }

  Map<String, String> _parseAttributes(String source) {
    final attributes = <String, String>{};
    final pattern = RegExp(
      r'''([A-Za-z_][\w.-]*)\s*=\s*(?:"([^"]*)"|'([^']*)')''',
    );
    for (final match in pattern.allMatches(source)) {
      attributes[match.group(1)!.toLowerCase()] = _decodeXml(
        match.group(2) ?? match.group(3) ?? '',
      );
    }
    return attributes;
  }

  double _parseCoordinate(String? value, String name) {
    final coordinate = value == null ? null : double.tryParse(value);
    if (coordinate == null || !coordinate.isFinite) {
      throw FormatException(
        'GPX track point requires a finite "$name" coordinate.',
      );
    }
    return coordinate;
  }

  String? _elementText(String source, String name) {
    final match = RegExp(
      '<(?:[A-Za-z_][\\w.-]*:)?$name\\b[^>]*>([\\s\\S]*?)</(?:[A-Za-z_][\\w.-]*:)?$name\\s*>',
      caseSensitive: false,
    ).firstMatch(source);
    return match?.group(1);
  }

  String _escapeXml(String value) => value
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');

  String _decodeXml(String value) {
    return value.replaceAllMapped(
      RegExp(r'&(#x[0-9a-fA-F]+|#\d+|amp|lt|gt|quot|apos);'),
      (match) {
        final entity = match.group(1)!;
        switch (entity) {
          case 'amp':
            return '&';
          case 'lt':
            return '<';
          case 'gt':
            return '>';
          case 'quot':
            return '"';
          case 'apos':
            return "'";
        }
        final isHex = entity.startsWith('#x');
        final codePoint = int.tryParse(
          entity.substring(isHex ? 2 : 1),
          radix: isHex ? 16 : 10,
        );
        if (codePoint == null ||
            codePoint < 0 ||
            codePoint > 0x10ffff ||
            (codePoint >= 0xd800 && codePoint <= 0xdfff)) {
          throw const FormatException(
            'GPX contains an invalid XML character reference.',
          );
        }
        return String.fromCharCode(codePoint);
      },
    );
  }
}
