import 'package:mobile/features/health/models/health_model.dart';

String formatHealthDate(DateTime value) {
  final local = value.toLocal();
  String two(int part) => part.toString().padLeft(2, '0');
  return '${two(local.day)}/${two(local.month)}/${local.year} '
      '${two(local.hour)}:${two(local.minute)}';
}

bool isStaleHealthData(HealthSummaryModel summary) {
  final last = summary.lastMeasuredAt;
  if (last == null) return summary.readingsCount > 0;
  return DateTime.now().difference(last) > const Duration(hours: 48);
}

String bpmLabel(int? value) => value == null ? '--' : '$value bpm';
