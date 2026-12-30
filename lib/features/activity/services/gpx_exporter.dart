import '../models/activity_models.dart';

/// Builds a valid GPX 1.1 XML string compatible with Strava and other route
/// trackers from a recorded FitSense activity.
String buildActivityGpx(
  ActivityRecord record, {
  List<Map<String, double>> routePoints = const [],
}) {
  final name = _escapeXml(record.title.isEmpty ? record.kind.apiValue : record.title);
  final type = _escapeXml(record.kind.apiValue);
  final startUtc = record.startedAt.toUtc();
  final desc = _escapeXml(
    'Duration: ${record.durationMinutes} min | '
    'Calories: ${record.calories.round()} kcal | '
    'Source: ${record.source}',
  );

  final buffer = StringBuffer()
    ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
    ..writeln(
      '<gpx version="1.1" creator="FitSense" '
      'xmlns="http://www.topografix.com/GPX/1/1">',
    )
    ..writeln('  <metadata>')
    ..writeln('    <name>$name</name>')
    ..writeln('    <desc>$desc</desc>')
    ..writeln('    <time>${startUtc.toIso8601String()}</time>')
    ..writeln('  </metadata>')
    ..writeln('  <trk>')
    ..writeln('    <name>$name</name>')
    ..writeln('    <type>$type</type>')
    ..writeln('    <trkseg>');

  for (var i = 0; i < routePoints.length; i++) {
    final point = routePoints[i];
    final lat = point['lat'] ?? point['latitude'];
    final lon = point['lng'] ?? point['lon'] ?? point['longitude'];
    if (lat == null || lon == null) continue;
    final ele = point['alt'] ?? point['elevation'];
    final time = startUtc.add(Duration(seconds: i * 5)).toIso8601String();
    buffer.writeln('      <trkpt lat="$lat" lon="$lon">');
    if (ele != null) buffer.writeln('        <ele>${ele.toStringAsFixed(1)}</ele>');
    buffer.writeln('        <time>$time</time>');
    buffer.writeln('      </trkpt>');
  }

  buffer
    ..writeln('    </trkseg>')
    ..writeln('  </trk>')
    ..writeln('</gpx>');
  return buffer.toString();
}

String _escapeXml(String input) => input
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&apos;');
