import 'package:material_ui/material_ui.dart';

import '../../../common/widgets/app_expansion_tile.dart';
import '../../../common/widgets/error_state.dart';
import '../../../common/widgets/loading_skeleton.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/locale/reload_on_locale.dart';
import '../controllers/symptom_checker_controller.dart';
import '../models/health_intelligence_models.dart';

class SymptomCheckerScreen extends StatefulWidget {
  const SymptomCheckerScreen({super.key, this.loader});

  final Future<List<SymptomItem>> Function()? loader;

  @override
  State<SymptomCheckerScreen> createState() => _SymptomCheckerScreenState();
}

class _SymptomCheckerScreenState extends State<SymptomCheckerScreen>
    with ReloadOnLocaleChange<SymptomCheckerScreen> {
  late final SymptomCheckerController _controller;
  final Set<String> _selected = <String>{};
  final TextEditingController _duration = TextEditingController(text: '1');
  String _severity = 'mild';

  @override
  void initState() {
    super.initState();
    _controller = SymptomCheckerController(loader: widget.loader);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (shouldReloadForLocale(context)) _controller.load();
  }

  @override
  void dispose() {
    _controller.dispose();
    _duration.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (_selected.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.selectAtLeastOneSymptom)));
      return;
    }
    try {
      await _controller.submit(
        SymptomCheckInput(
          symptomIds: _selected.toList(growable: false),
          severity: _severity,
          durationDays: int.tryParse(_duration.text.trim()) ?? 0,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.loadFailedMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(l10n.symptomChecker))),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final state = _controller.state;
          if (state.isLoading || state.isIdle) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                children: [
                  FitSenseLoadingSkeleton(height: 40),
                  SizedBox(height: 12),
                  FitSenseLoadingSkeleton(height: 120),
                  SizedBox(height: 12),
                  FitSenseLoadingSkeleton(height: 120),
                ],
              ),
            );
          }
          if (state.hasError) {
            return FitSenseErrorState(
              title: l10n.loadFailedTitle,
              message: l10n.loadFailedMessage,
              retryLabel: l10n.retry,
              onRetry: _controller.load,
            );
          }
          final catalog = state.data ?? const [];
          final grouped = <String, List<SymptomItem>>{};
          for (final symptom in catalog) {
            grouped.putIfAbsent(symptom.system, () => []).add(symptom);
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              Text(
                l10n.selectSymptoms,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (final entry in grouped.entries) ...[
                      if (entry.key != grouped.keys.first)
                        const Divider(height: 1),
                      AppExpansionTile(
                        title: Text(entry.key),
                        subtitle: Text(l10n.symptomsCount(entry.value.length)),
                        childrenPadding: const EdgeInsets.fromLTRB(
                          12,
                          0,
                          12,
                          12,
                        ),
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              for (final symptom in entry.value)
                                FilterChip(
                                  label: Text(symptom.label),
                                  selected: _selected.contains(symptom.id),
                                  avatar: symptom.redFlag
                                      ? Icon(
                                          Icons.warning_amber,
                                          size: 18,
                                          color: theme.colorScheme.error,
                                        )
                                      : null,
                                  onSelected: (selected) {
                                    setState(() {
                                      if (selected) {
                                        _selected.add(symptom.id);
                                      } else {
                                        _selected.remove(symptom.id);
                                      }
                                    });
                                  },
                                ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.severity,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final option in [
                    ('mild', l10n.severityMild),
                    ('moderate', l10n.severityModerate),
                    ('severe', l10n.severitySevere),
                  ])
                    ChoiceChip(
                      label: Text(option.$2),
                      selected: _severity == option.$1,
                      onSelected: (_) => setState(() => _severity = option.$1),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _duration,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.durationDays,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _controller.submitting ? null : _submit,
                icon: const Icon(Icons.search),
                label: Text(l10n.analyzeSymptoms),
              ),
              if (_controller.result != null) ...[
                const SizedBox(height: 20),
                _ResultView(result: _controller.result!),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({required this.result});

  final SymptomCheckResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final urgent = result.urgency == 'emergency' || result.urgency == 'urgent';
    final color = urgent ? theme.colorScheme.error : theme.colorScheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color),
          ),
          child: Row(
            children: [
              Icon(
                urgent ? Icons.warning_amber : Icons.info_outline,
                color: color,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  result.urgencyLabel,
                  style: TextStyle(color: color, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        if (result.redFlags.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            l10n.redFlags,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          for (final flag in result.redFlags)
            Text('• $flag', style: TextStyle(color: theme.colorScheme.error)),
        ],
        const SizedBox(height: 16),
        Text(
          l10n.possibleConditions,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        for (final condition in result.conditions)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          condition.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Text(
                        '${condition.matchPercent}% ${l10n.matchingPercent}',
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: condition.matchPercent / 100,
                    minHeight: 6,
                  ),
                  if (condition.note.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      condition.note,
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),
        Text(
          l10n.affectedBodySystems,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        for (final system in result.bodySystems)
          ListTile(
            dense: true,
            leading: const Icon(Icons.accessibility_new),
            title: Text(system.system),
            subtitle: Text(system.organs.join(', ')),
          ),
        const SizedBox(height: 12),
        Text(
          l10n.recommendations,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        for (final recommendation in result.recommendations)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text('• $recommendation'),
          ),
        const SizedBox(height: 10),
        Text(
          result.disclaimer.isEmpty
              ? l10n.medicalDisclaimer
              : result.disclaimer,
          style: TextStyle(
            fontSize: 12,
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
