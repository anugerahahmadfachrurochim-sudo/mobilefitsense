class BodyMetric {
  const BodyMetric({
    required this.id,
    this.weightKg,
    this.bodyFatPercent,
    this.muscleMassKg,
    this.waistCm,
    this.measuredAt,
    this.source = 'manual',
  });

  final String id;
  final double? weightKg;
  final double? bodyFatPercent;
  final double? muscleMassKg;
  final double? waistCm;
  final DateTime? measuredAt;
  final String source;

  factory BodyMetric.fromJson(Map<String, dynamic> json) {
    return BodyMetric(
      id: json['id'] as String? ?? '',
      weightKg: (json['weightKg'] as num?)?.toDouble(),
      bodyFatPercent: (json['bodyFatPercent'] as num?)?.toDouble(),
      muscleMassKg: (json['muscleMassKg'] as num?)?.toDouble(),
      waistCm: (json['waistCm'] as num?)?.toDouble(),
      measuredAt: DateTime.tryParse(json['measuredAt'] as String? ?? ''),
      source: json['source'] as String? ?? 'manual',
    );
  }
}

class BodyProfile {
  const BodyProfile({
    this.gender,
    this.birthDate,
    this.heightCm,
    this.weightKg,
    this.waistCm,
    this.fitnessLevel,
    this.handDominance,
    this.exerciseTarget,
    this.bmi,
  });

  final String? gender;
  final DateTime? birthDate;
  final double? heightCm;
  final double? weightKg;
  final double? waistCm;
  final String? fitnessLevel;
  final String? handDominance;
  final String? exerciseTarget;
  final double? bmi;

  factory BodyProfile.fromJson(Map<String, dynamic> json) {
    final height = (json['heightCm'] as num?)?.toDouble();
    final weight = (json['weightKg'] as num?)?.toDouble();
    return BodyProfile(
      gender: json['gender'] as String?,
      birthDate: DateTime.tryParse(json['birthDate'] as String? ?? ''),
      heightCm: height,
      weightKg: weight,
      waistCm: (json['waistCm'] as num?)?.toDouble(),
      fitnessLevel: json['fitnessLevel'] as String?,
      handDominance: json['handDominance'] as String?,
      exerciseTarget: json['exerciseTarget'] as String?,
      bmi: (json['bmi'] as num?)?.toDouble() ?? _calculateBmi(height, weight),
    );
  }

  static double? _calculateBmi(double? heightCm, double? weightKg) {
    if (heightCm == null || weightKg == null || heightCm <= 0) return null;
    return double.parse((weightKg / ((heightCm / 100) * (heightCm / 100)))
        .toStringAsFixed(2));
  }
}

class BodyProfileInput {
  const BodyProfileInput({
    this.gender,
    this.birthDate,
    this.heightCm,
    this.weightKg,
    this.waistCm,
    this.fitnessLevel,
    this.handDominance,
    this.exerciseTarget,
  });

  final String? gender;
  final DateTime? birthDate;
  final double? heightCm;
  final double? weightKg;
  final double? waistCm;
  final String? fitnessLevel;
  final String? handDominance;
  final String? exerciseTarget;

  double? get bmi => BodyProfile._calculateBmi(heightCm, weightKg);

  String? get validationErrorKey {
    if (heightCm != null && (heightCm! < 80 || heightCm! > 250)) {
      return 'validation_height_range';
    }
    if (weightKg != null && (weightKg! < 20 || weightKg! > 300)) {
      return 'validation_weight_range';
    }
    if (waistCm != null && (waistCm! < 30 || waistCm! > 250)) {
      return 'validation_waist_range';
    }
    if (gender == null || gender!.trim().isEmpty ||
        birthDate == null ||
        heightCm == null ||
        weightKg == null ||
        waistCm == null ||
        fitnessLevel == null ||
        handDominance == null ||
        exerciseTarget == null) {
      return 'validation_body_profile_required';
    }
    if (birthDate!.isAfter(DateTime.now())) return 'validation_birth_date';
    return null;
  }

  Map<String, dynamic> toJson() => {
    if (gender != null) 'gender': gender,
    if (birthDate != null) 'birthDate': birthDate!.toIso8601String().split('T').first,
    if (heightCm != null) 'heightCm': heightCm,
    if (weightKg != null) 'weightKg': weightKg,
    if (waistCm != null) 'waistCm': waistCm,
    if (fitnessLevel != null) 'fitnessLevel': fitnessLevel,
    if (handDominance != null) 'handDominance': handDominance,
    if (exerciseTarget != null) 'exerciseTarget': exerciseTarget,
  };
}

class BodyMetricInput {
  const BodyMetricInput({
    this.weightKg,
    this.bodyFatPercent,
    this.muscleMassKg,
    this.waistCm,
    this.measuredAt,
  });

  final double? weightKg;
  final double? bodyFatPercent;
  final double? muscleMassKg;
  final double? waistCm;
  final DateTime? measuredAt;

  bool get hasValue =>
      weightKg != null ||
      bodyFatPercent != null ||
      muscleMassKg != null ||
      waistCm != null;

  /// Matches the backend validator so invalid submissions are rejected before
  /// opening a network request.
  String? get validationErrorKey {
    if (!hasValue) return 'validation_body_metric_required';
    if (weightKg != null && (weightKg! < 20 || weightKg! > 300)) {
      return 'validation_weight_range';
    }
    if (bodyFatPercent != null &&
        (bodyFatPercent! < 1 || bodyFatPercent! > 70)) {
      return 'validation_body_fat_range';
    }
    if (muscleMassKg != null &&
        (muscleMassKg! < 5 || muscleMassKg! > 150)) {
      return 'validation_muscle_range';
    }
    if (waistCm != null && (waistCm! < 30 || waistCm! > 250)) {
      return 'validation_waist_range';
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
    if (weightKg != null) 'weightKg': weightKg,
    if (bodyFatPercent != null) 'bodyFatPercent': bodyFatPercent,
    if (muscleMassKg != null) 'muscleMassKg': muscleMassKg,
    if (waistCm != null) 'waistCm': waistCm,
    if (measuredAt != null) 'measuredAt': measuredAt!.toUtc().toIso8601String(),
  };
}

/// Maps canonical profile activity levels to the values accepted by
/// `/api/body-profile` (`beginner`, `moderate`, `advanced`).
String? mapActivityLevelToFitnessLevel(String? activityLevel) {
  final v = activityLevel?.trim().toLowerCase();
  if (v == null || v.isEmpty) return null;
  return switch (v) {
    'sedentary' || 'low' || 'light' || 'beginner' => 'beginner',
    'moderate' || 'active' || 'intermediate' => 'moderate',
    'very_active' || 'extreme' || 'advanced' => 'advanced',
    _ => null,
  };
}

/// Maps `/api/body-profile` fitness levels back to canonical profile activity
/// levels.
String? mapFitnessLevelToActivityLevel(String? fitnessLevel) {
  final v = fitnessLevel?.trim().toLowerCase();
  if (v == null || v.isEmpty) return null;
  return switch (v) {
    'beginner' => 'low',
    'moderate' || 'intermediate' => 'moderate',
    'advanced' => 'active',
    _ => null,
  };
}

/// Maps canonical profile fitness goals to `/api/body-profile` exercise
/// targets.
String? mapGoalToExerciseTarget(String? goal) {
  final v = goal?.trim().toLowerCase();
  if (v == null || v.isEmpty) return null;
  return switch (v) {
    'lose_weight' || 'manage_weight' || 'weight_loss' => 'manage_weight',
    'gain_muscle' || 'gain_weight' || 'build_strength' || 'strength' =>
      'build_strength',
    'endurance' || 'improve_endurance' || 'cardio' => 'improve_endurance',
    'maintain' || 'maintain_fitness' || 'general_fitness' => 'maintain_fitness',
    _ => null,
  };
}

/// Maps `/api/body-profile` exercise targets back to canonical profile goals.
String? mapExerciseTargetToGoal(String? target) {
  final v = target?.trim().toLowerCase();
  if (v == null || v.isEmpty) return null;
  return switch (v) {
    'manage_weight' => 'lose_weight',
    'build_strength' => 'gain_muscle',
    'improve_endurance' => 'endurance',
    'maintain_fitness' => 'maintain',
    _ => null,
  };
}
