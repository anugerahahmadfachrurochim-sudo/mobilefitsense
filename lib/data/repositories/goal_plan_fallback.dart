import '../../features/goals/models/goal_plan_models.dart';

/// Deterministic, bilingual goal plans used when the remote ML service is
/// unavailable. The remote plan remains the source of truth whenever it can be
/// reached.
class GoalPlanFallback {
  const GoalPlanFallback._();

  static GoalPlanModel forGoal(
    String goal, {
    String locale = 'id',
    bool profileComplete = false,
  }) {
    final isEnglish = locale == 'en';
    final content = _content[goal] ?? _content['gain_muscle']!;
    final steps = (content['steps']! as List<List<String>>)
        .asMap()
        .entries
        .map(
          (entry) => GoalStepModel(
            id: '$goal-${entry.value[0]}',
            order: entry.key + 1,
            title: entry.value[isEnglish ? 2 : 1],
            description: entry.value[isEnglish ? 4 : 3],
            instructions: [
              entry.value[isEnglish ? 6 : 5],
              entry.value[isEnglish ? 8 : 7],
              entry.value[isEnglish ? 10 : 9],
            ],
            estimatedMinutes: 10,
            route: '/goals/$goal/${entry.value[0]}',
            completed: _completed[goal]?.contains(entry.value[0]) ?? false,
          ),
        )
        .toList(growable: false);

    final label = isEnglish
        ? content['labelEn']! as String
        : content['labelId']! as String;
    final title = isEnglish
        ? content['titleEn']! as String
        : content['titleId']! as String;
    final summary = isEnglish
        ? content['summaryEn']! as String
        : content['summaryId']! as String;
    final category = content['category']! as String;
    final plans = (content['plans']! as List<String>);
    final completed = steps.where((step) => step.completed).length;

    return GoalPlanModel(
      goal: goal,
      goalLabel: label,
      profileComplete: profileComplete,
      title: title,
      summary: summary,
      safetyNotices: isEnglish
          ? const [
              'Stop if sharp pain, dizziness, or unusual breathlessness occurs.',
              'Progress gradually and seek professional advice when needed.',
            ]
          : const [
              'Hentikan jika muncul nyeri tajam, pusing, atau sesak tidak biasa.',
              'Tingkatkan secara bertahap dan cari bantuan profesional bila perlu.',
            ],
      steps: steps,
      nutrition: const GoalNutritionModel(
        calorieAdjustment: 250,
        guidance: ['Use the targets as guidance, not as a medical diagnosis.'],
      ),
      training: GoalTrainingModel(
        category: category,
        planIds: plans,
        guidance: isEnglish
            ? const ['Choose a plan that matches your current ability.']
            : const ['Pilih rencana yang sesuai dengan kemampuan saat ini.'],
      ),
      progress: GoalProgressModel(
        completedSteps: completed,
        completionPercent: steps.isEmpty ? 0 : completed * 100 / steps.length,
      ),
      confidence: 0.2,
      modelVersion: 'local-fallback',
      ruleVersion: 'local-fallback-v1',
      limitations: isEnglish
          ? const ['Offline fallback. Not a diagnosis or medical device.']
          : const ['Fallback offline. Bukan diagnosis atau perangkat medis.'],
    );
  }

  static GoalPlanModel markCompleted(
    GoalPlanModel plan,
    String stepId,
    bool completed,
  ) {
    final key = stepId.startsWith('${plan.goal}-')
        ? stepId.substring(plan.goal.length + 1)
        : stepId;
    final set = _completed.putIfAbsent(plan.goal, () => <String>{});
    if (completed) {
      set.add(key);
    } else {
      set.remove(key);
    }
    return forGoal(
      plan.goal,
      profileComplete: plan.profileComplete,
      locale:
          plan.goalLabel == 'Gain weight' ||
              plan.goalLabel == 'Gain muscle' ||
              plan.goalLabel == 'Lose weight'
          ? 'en'
          : 'id',
    );
  }

  static final Map<String, Set<String>> _completed = {};

  static const Map<String, Map<String, Object>> _content = {
    'gain_weight': {
      'labelId': 'Tambah berat badan',
      'labelEn': 'Gain weight',
      'titleId': 'Rencana menambah berat badan',
      'titleEn': 'Weight-gain plan',
      'summaryId':
          'Naikkan berat secara bertahap dengan nutrisi dan latihan kekuatan.',
      'summaryEn':
          'Increase weight gradually with nutrition and strength training.',
      'category': 'gym',
      'plans': ['strength-beginner', 'strength-full-body'],
      'steps': [
        [
          'baseline',
          'Tetapkan baseline',
          'Set a baseline',
          'Catat berat dan kemampuan awal.',
          'Record your weight and starting ability.',
          'Catat berat pada waktu yang sama selama tiga hari.',
          'Record your weight at the same time for three days.',
          'Ukur tinggi badan dan simpan tanggalnya.',
          'Measure your height and save the date.',
          'Gunakan rata-rata mingguan sebagai acuan.',
          'Use the weekly average as your baseline.',
        ],
        [
          'nutrition',
          'Tambah kalori berkualitas',
          'Add quality calories',
          'Tambah kalori secara bertahap dari makanan bergizi.',
          'Add calories gradually from nutritious food.',
          'Rencanakan tiga makan utama dan camilan.',
          'Plan three main meals and snacks.',
          'Pilih makanan padat gizi.',
          'Choose nutrient-dense food.',
          'Tinjau tren berat setelah tujuh hari.',
          'Review the weight trend after seven days.',
        ],
        [
          'strength',
          'Latihan kekuatan',
          'Strength training',
          'Latih kelompok otot besar dengan teknik terkontrol.',
          'Train major muscle groups with controlled technique.',
          'Pilih gerakan dorong, tarik, kaki, dan inti.',
          'Choose push, pull, leg, and core movements.',
          'Mulai dengan beban yang dapat dikontrol.',
          'Start with a load you can control.',
          'Catat set dan repetisi yang selesai.',
          'Log completed sets and repetitions.',
        ],
        [
          'recovery',
          'Pulihkan tubuh',
          'Recover your body',
          'Tidur cukup dan beri jeda antar latihan.',
          'Sleep enough and allow recovery between workouts.',
          'Jadwalkan hari pemulihan.',
          'Schedule recovery days.',
          'Pertahankan jadwal tidur konsisten.',
          'Keep a consistent sleep schedule.',
          'Kurangi intensitas bila nyeri menetap.',
          'Reduce intensity if pain persists.',
        ],
        [
          'review',
          'Tinjau mingguan',
          'Review weekly',
          'Evaluasi berat dan performa setiap minggu.',
          'Review weight and performance every week.',
          'Bandingkan rata-rata minggu ini dan sebelumnya.',
          'Compare this week’s and last week’s averages.',
          'Periksa data makan dan latihan.',
          'Check nutrition and training records.',
          'Ubah satu variabel pada satu waktu.',
          'Change one variable at a time.',
        ],
      ],
    },
    'gain_muscle': {
      'labelId': 'Tambah otot',
      'labelEn': 'Gain muscle',
      'titleId': 'Rencana menambah otot',
      'titleEn': 'Muscle-gain plan',
      'summaryId': 'Bangun otot dengan teknik, progressive overload, protein, dan recovery.',
      'summaryEn': 'Build muscle with technique, progressive overload, protein, and recovery.',
      'category': 'gym',
      'plans': ['hypertrophy-beginner', 'strength-full-body'],
      'steps': [
        [
          'baseline',
          'Ukur baseline',
          'Measure a baseline',
          'Catat beban, repetisi, dan teknik awal.',
          'Record starting load, repetitions, and technique.',
          'Catat beban dan repetisi gerakan utama.',
          'Record load and repetitions for main movements.',
          'Ambil ukuran dengan kondisi konsisten.',
          'Take measurements under consistent conditions.',
          'Jangan menilai perubahan dari satu sesi.',
          'Do not judge change from one session.',
        ],
        [
          'technique',
          'Kuasai teknik',
          'Master technique',
          'Gunakan rentang gerak nyaman dan tempo terkontrol.',
          'Use a comfortable range of motion and controlled tempo.',
          'Atur posisi awal dan napas.',
          'Set your start position and breathing.',
          'Jaga postur selama repetisi.',
          'Keep good posture during repetitions.',
          'Hentikan set jika muncul nyeri tajam.',
          'Stop the set if sharp pain appears.',
        ],
        [
          'progression',
          'Progressive overload',
          'Progressive overload',
          'Tambah repetisi atau beban sedikit demi sedikit.',
          'Add repetitions or load a little at a time.',
          'Pertahankan teknik sebelum menambah beban.',
          'Keep good technique before adding load.',
          'Tambah satu atau dua repetisi terlebih dahulu.',
          'Add one or two repetitions first.',
          'Catat setiap perubahan.',
          'Log every change.',
        ],
        [
          'protein',
          'Cukupi protein',
          'Meet protein target',
          'Sebarkan asupan protein sepanjang hari.',
          'Spread protein intake across the day.',
          'Gunakan target protein yang tersedia.',
          'Use the available protein target.',
          'Sebarkan protein pada beberapa makan.',
          'Spread protein across several meals.',
          'Sesuaikan dengan alergi dan preferensi.',
          'Adapt it to allergies and preferences.',
        ],
        [
          'recovery',
          'Prioritaskan recovery',
          'Prioritize recovery',
          'Tidur cukup dan istirahatkan otot yang sama.',
          'Sleep enough and rest the same muscle group.',
          'Berikan jeda minimal 48 jam.',
          'Allow at least 48 hours between sessions.',
          'Pertahankan tidur dan cairan.',
          'Keep sleep and fluid intake consistent.',
          'Kurangi volume saat kelelahan meningkat.',
          'Reduce volume when fatigue keeps increasing.',
        ],
      ],
    },
    'lose_weight': {
      'labelId': 'Kurangi berat badan',
      'labelEn': 'Lose weight',
      'titleId': 'Rencana mengurangi berat badan',
      'titleEn': 'Weight-loss plan',
      'summaryId':
          'Turunkan berat secara bertahap dengan defisit moderat dan latihan.',
      'summaryEn':
          'Lose weight gradually with a moderate deficit and exercise.',
      'category': 'fitness',
      'plans': ['low-impact-cardio', 'hiit-beginner'],
      'steps': [
        [
          'baseline',
          'Tetapkan baseline',
          'Set a baseline',
          'Catat berat, lingkar pinggang, dan langkah.',
          'Record weight, waist, and steps.',
          'Catat data pada tanggal yang konsisten.',
          'Record data on consistent dates.',
          'Gunakan rata-rata mingguan.',
          'Use a weekly average.',
          'Simpan baseline sebelum mengubah kebiasaan.',
          'Save the baseline before changing habits.',
        ],
        [
          'nutrition',
          'Defisit moderat',
          'Use a moderate deficit',
          'Kurangi kalori bertahap tanpa diet ekstrem.',
          'Reduce calories gradually without extreme dieting.',
          'Prioritaskan protein, sayur, dan serat.',
          'Prioritize protein, vegetables, and fiber.',
          'Pantau cairan yang diminum.',
          'Track your fluid intake.',
          'Tinjau tren dua minggu sebelum mengubah lagi.',
          'Review the two-week trend before changing again.',
        ],
        [
          'cardio',
          'Mulai cardio',
          'Start cardio',
          'Mulai low-impact sesuai kemampuan.',
          'Start low-impact cardio at your ability.',
          'Pilih durasi yang nyaman diselesaikan.',
          'Choose a duration you can complete comfortably.',
          'Naikkan durasi atau frekuensi secara bertahap.',
          'Increase duration or frequency gradually.',
          'Berhenti jika muncul nyeri dada atau sesak berat.',
          'Stop for chest pain or severe breathlessness.',
        ],
        [
          'strength',
          'Pertahankan otot',
          'Maintain muscle',
          'Lakukan latihan kekuatan dua sampai tiga kali per minggu.',
          'Perform strength training two to three times weekly.',
          'Gunakan gerakan seluruh tubuh.',
          'Use full-body movements.',
          'Catat sesi yang selesai.',
          'Log completed sessions.',
          'Periksa pemulihan sebelum menaikkan volume.',
          'Check recovery before increasing volume.',
        ],
        [
          'review',
          'Tinjau mingguan',
          'Review weekly',
          'Evaluasi tren satu sampai dua minggu.',
          'Review the one- to two-week trend.',
          'Bandingkan rata-rata berat dan lingkar pinggang.',
          'Compare weight and waist averages.',
          'Periksa makan, langkah, dan latihan.',
          'Review food, steps, and training.',
          'Pertahankan perubahan kecil yang konsisten.',
          'Keep small changes that are consistent.',
        ],
      ],
    },
  };
}
