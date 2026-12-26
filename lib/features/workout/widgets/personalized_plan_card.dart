import 'package:material_ui/material_ui.dart';

import 'package:mobile/features/workout/models/workout_models.dart';

/// Personalized tutorial/plan based on the user's body profile.
class PersonalizedPlanCard extends StatelessWidget {
  const PersonalizedPlanCard({super.key, required this.profile});

  final BodyProfileModel profile;

  @override
  Widget build(BuildContext context) {
    final isId = Localizations.localeOf(context).languageCode == 'id';
    final scheme = Theme.of(context).colorScheme;
    final bmi = profile.bmi;
    final goal = profile.goal;
    if (bmi == null && goal == null) return const SizedBox.shrink();

    final isObese = (bmi ?? 0) >= 30;
    final isOver = (bmi ?? 0) >= 25;
    final isUnder = (bmi ?? 0) > 0 && (bmi ?? 0) < 18.5;

    String goalText;
    String frequency;
    List<String> weekly;
    List<_Step> tutorial;
    if (isUnder || goal == 'gain_weight') {
      goalText = isId ? 'Target: tambah berat badan & massa otot' : 'Goal: gain weight & muscle';
      frequency = isId ? '1 sesi/hari • 4-5 hari/minggu' : '1 session/day • 4-5 days/week';
      weekly = [
        isId ? 'Senin: Gym/strength 45-60 menit (dada, bahu, trisep)' : 'Mon: Strength 45-60 min (chest, shoulders, triceps)',
        isId ? 'Selasa: Makan cukup + jalan santai 20 menit (pemulihan)' : 'Tue: Recovery walk 20 min',
        isId ? 'Rabu: Gym/strength 45-60 menit (punggung, bisep)' : 'Wed: Strength 45-60 min (back, biceps)',
        isId ? 'Kamis: Kardio ringan 20-30 menit / istirahat' : 'Thu: Light cardio 20-30 min / rest',
        isId ? 'Jumat: Gym/strength 45-60 menit (kaki, core)' : 'Fri: Strength 45-60 min (legs, core)',
        isId ? 'Sabtu: Opsional mobilitas/stretching 15-20 menit' : 'Sat: Optional mobility/stretching 15-20 min',
        isId ? 'Minggu: Istirahat penuh' : 'Sun: Full rest',
      ];
      tutorial = [
        _Step(isId ? 'Hitung target makan' : 'Set calorie target', isId ? 'Makan  kcal/hari (surplus +250-350 kcal). Protein  g/hari.' : 'Eat  kcal/day (+250-350 surplus). Protein  g/day.'),
        _Step(isId ? 'Pilih latihan kekuatan' : 'Do strength training', isId ? 'Mulai 3 hari/minggu. 5-8 latihan, 3 set x 8-12 repetisi. Istirahat 60-90 detik antar set.' : 'Start 3 days/week. 5-8 exercises, 3 sets x 8-12 reps. Rest 60-90s.'),
        _Step(isId ? 'Progresif tiap minggu' : 'Progress weekly', isId ? 'Jika 12 repetisi terasa mudah, tambah beban sedikit (1-2,5 kg) di minggu berikutnya.' : 'When 12 reps feel easy, add 1-2.5 kg next week.'),
        _Step(isId ? 'Pulihkan tubuh' : 'Recover', isId ? 'Tidur 7-9 jam, minum  ml air/hari, jangan latih otot yang sama 2 hari berturut-turut.' : 'Sleep 7-9h, drink  ml water/day, avoid same muscle 2 days in a row.'),
      ];
    } else if (isOver || goal == 'lose_weight') {
      goalText = isId ? 'Target: turunkan berat badan / diet rutin' : 'Goal: lose weight / regular diet';
      frequency = isId ? (isObese ? '1-2 sesi/hari • 5-6 hari/minggu (mulai ringan)' : '1-2 sesi/hari • 5-6 hari/minggu') : (isObese ? '1-2 sessions/day • 5-6 days/week (start light)' : '1-2 sessions/day • 5-6 days/week');
      weekly = [
        isId ? 'Senin: Jalan kaki 20-30 menit (pagi) + stretching 10 menit (sore)' : 'Mon: Walk 20-30 min (AM) + stretching 10 min (PM)',
        isId ? 'Selasa: Jalan kaki 20-30 menit + latihan kekuatan ringan 20 menit' : 'Tue: Walk 20-30 min + light strength 20 min',
        isId ? 'Rabu: Jalan kaki 20-30 menit' : 'Wed: Walk 20-30 min',
        isId ? 'Kamis: Jalan kaki 20-30 menit + latihan kekuatan ringan 20 menit' : 'Thu: Walk 20-30 min + light strength 20 min',
        isId ? 'Jumat: Jalan kaki 20-30 menit' : 'Fri: Walk 20-30 min',
        isId ? 'Sabtu: Aktivitas ringan (sepeda santai/berenang/jalan) 30 menit' : 'Sat: Light activity (easy bike/swim/walk) 30 min',
        isId ? 'Minggu: Pemulihan aktif / istirahat' : 'Sun: Active recovery / rest',
      ];
      tutorial = [
        _Step(isId ? 'Atur makan (defisit aman)' : 'Set safe deficit', isId ? 'Target  kcal/hari (defisit 300-500 kcal). Protein  g/hari. Minum  ml air/hari.' : 'Target  kcal/day (300-500 deficit). Protein  g/day. Water  ml/day.'),
        _Step(isId ? 'Mulai gerak low-impact' : 'Start low-impact movement', isId ? (isObese ? 'Minggu 1-2: jalan 10-15 menit, 1-2x/hari. Jika napas berat/nyeri sendi, kurangi.' : 'Minggu 1-2: jalan cepat 20 menit/hari. Jaga napas tetap bisa bicara.') : (isObese ? 'Weeks 1-2: walk 10-15 min, 1-2x/day. Reduce if breathless/joint pain.' : 'Weeks 1-2: brisk walk 20 min/day. Keep conversational pace.')),
        _Step(isId ? 'Tambah bertahap' : 'Progress gradually', isId ? 'Tambah 5 menit/minggu sampai 30-45 menit/sesi. Setelah 2 minggu, tambah kekuatan ringan 2-3 hari/minggu.' : 'Add 5 min/week up to 30-45 min/session. After 2 weeks, add light strength 2-3 days/week.'),
        _Step(isId ? 'Pantau & evaluasi' : 'Track & review', isId ? 'Timbang 1x/minggu, ukur lingkar pinggang. Target turun 0,25-1 kg/minggu. Evaluasi tiap 1-2 minggu.' : 'Weigh weekly, measure waist. Aim 0.25-1 kg/week. Review every 1-2 weeks.'),
        if (isObese) _Step(isId ? 'Keamanan (penting)' : 'Safety (important)', isId ? 'Obesitas: cek dokter sebelum latihan intens. Hentikan jika nyeri dada, sesak berat, pusing, atau pingsan.' : 'Obesity: get medical clearance before intense exercise. Stop for chest pain, severe breathlessness, dizziness, fainting.'),
      ];
    } else {
      goalText = isId ? 'Target: tambah otot & jaga kebugaran' : 'Goal: build muscle & stay fit';
      frequency = isId ? '1 sesi/hari • 4-5 hari/minggu' : '1 session/day • 4-5 days/week';
      weekly = [
        isId ? 'Senin: Gym/strength 45-60 menit (upper body)' : 'Mon: Gym/strength 45-60 min (upper body)',
        isId ? 'Selasa: Kardio/fitness 30 menit' : 'Tue: Cardio/fitness 30 min',
        isId ? 'Rabu: Gym/strength 45-60 menit (lower body)' : 'Wed: Gym/strength 45-60 min (lower body)',
        isId ? 'Kamis: Kardio/fitness 30 menit atau aktif santai' : 'Thu: Cardio/fitness 30 min or easy active',
        isId ? 'Jumat: Gym/strength 45-60 menit (full body/core)' : 'Fri: Gym/strength 45-60 min (full body/core)',
        isId ? 'Sabtu: Mobilitas/stretching 15-20 menit (opsional)' : 'Sat: Mobility/stretching 15-20 min (optional)',
        isId ? 'Minggu: Istirahat' : 'Sun: Rest',
      ];
      tutorial = [
        _Step(isId ? 'Target nutrisi' : 'Nutrition target', isId ? 'Kalori  kcal/hari. Protein  g/hari. Air  ml/hari.' : 'Calories  kcal/day. Protein  g/day. Water  ml/day.'),
        _Step(isId ? 'Sesi latihan' : 'Training session', isId ? 'Pemanasan 5-10 menit → latihan utama 30-45 menit → pendinginan/stretching 5-10 menit.' : 'Warm-up 5-10 min → main workout 30-45 min → cool-down/stretch 5-10 min.'),
        _Step(isId ? 'Progresif' : 'Progress', isId ? 'Tambah beban/repetisi perlahan tiap minggu. Catat sesi latihanmu.' : 'Increase load/reps gradually each week. Log your sessions.'),
        _Step(isId ? 'Pemulihan' : 'Recovery', isId ? 'Tidur 7-9 jam. Istirahatkan kelompok otot yang sama minimal 48 jam.' : 'Sleep 7-9h. Rest same muscle group at least 48h.'),
      ];
    }

    final bmiText = bmi == null ? null : 'BMI  ()';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.school_outlined, color: scheme.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(isId ? 'Panduan personal kamu' : 'Your personal guide', style: TextStyle(fontWeight: FontWeight.w700, color: scheme.primary))),
            ]),
            const SizedBox(height: 6),
            Text(goalText, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            if (bmiText != null) Text(bmiText, style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(color: scheme.primaryContainer.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(10)),
              child: Row(children:[Icon(Icons.calendar_month_outlined, size: 18, color: scheme.primary), const SizedBox(width: 8), Expanded(child: Text(frequency, style: const TextStyle(fontWeight: FontWeight.w600)))]),
            ),
            const SizedBox(height: 12),
            Text(isId ? 'Jadwal mingguan (contoh)' : 'Weekly schedule (example)', style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            for (final w in weekly)
              Padding(padding: const EdgeInsets.only(bottom: 4), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('• '), Expanded(child: Text(w, style: const TextStyle(fontSize: 13)))])),
            const SizedBox(height: 12),
            Text(isId ? 'Tutorial langkah demi langkah' : 'Step-by-step tutorial', style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            for (var i = 0; i < tutorial.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  CircleAvatar(radius: 12, backgroundColor: scheme.primaryContainer, child: Text('', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: scheme.primary))),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(tutorial[i].title, style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(tutorial[i].detail, style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant, height: 1.35)),
                  ])),
                ]),
              ),
            Text(
              isId ? 'Edukasi, bukan diagnosis medis. Hentikan jika nyeri dada/sesak/pusing.' : 'Educational, not medical diagnosis. Stop if chest pain/breathlessness/dizziness.',
              style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _Step {
  const _Step(this.title, this.detail);
  final String title;
  final String detail;
}
