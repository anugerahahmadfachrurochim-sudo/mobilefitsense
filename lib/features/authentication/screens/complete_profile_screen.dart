import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/common/widgets/app_options_sheet.dart';
import 'package:mobile/common/widgets/app_sheets.dart';
import 'package:mobile/common/widgets/profile_avatar.dart';
import 'package:mobile/data/models/account_identity.dart';
import 'package:mobile/data/repositories/profile_service.dart';
import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/features/body_metrics/models/body_metric_models.dart';
import 'package:mobile/features/home/screens/home_screen.dart';

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({
    super.key,
    required this.user,
    required this.profileService,
    this.accountEmail,
    this.accountDisplayName,
    this.accountPhotoUrl,
    this.accountGender,
    this.accountBirthDate,
  });

  final User user;
  final ProfileService profileService;
  final String? accountEmail;
  final String? accountDisplayName;
  final String? accountPhotoUrl;
  final String? accountGender;
  final DateTime? accountBirthDate;

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _middleName = TextEditingController();
  final _lastName = TextEditingController();
  final _username = TextEditingController();
  final _birthPlace = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  String _gender = 'other';
  String _activityLevel = 'moderate';
  String _goal = 'maintain';
  String _avatarUrl = '';
  DateTime? _birthDate;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final names =
        (widget.accountDisplayName ?? AccountIdentity.displayName(widget.user))
            .trim()
            .split(RegExp(r'\s+'));
    _firstName.text = names.isEmpty ? '' : names.first;
    _lastName.text = names.length > 1 ? names.last : '';
    _middleName.text = names.length > 2
        ? names.sublist(1, names.length - 1).join(' ')
        : '';
    _avatarUrl =
        widget.accountPhotoUrl ?? AccountIdentity.photoUrl(widget.user) ?? '';
    final emailName = _accountEmail.split('@').first;
    _username.text = emailName.replaceAll(RegExp(r'[^a-zA-Z0-9._]'), '');
    _gender = widget.accountGender ?? 'other';
    _birthDate = widget.accountBirthDate;
  }

  String get _accountEmail =>
      widget.accountEmail ?? AccountIdentity.email(widget.user);

  @override
  void dispose() {
    for (final controller in [
      _firstName,
      _middleName,
      _lastName,
      _username,
      _birthPlace,
      _height,
      _weight,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  String get _fullName => [
    _firstName.text,
    _middleName.text,
    _lastName.text,
  ].map((value) => value.trim()).where((value) => value.isNotEmpty).join(' ');

  Future<void> _selectBirthDate() async {
    final l10n = AppLocalizations.of(context);
    final selected = await showAppDatePickerSheet(
      context: context,
      title: l10n.birthDate,
      firstDate: DateTime(1940),
      lastDate: DateTime.now().subtract(const Duration(days: 365 * 13)),
      initialDate: DateTime(2000),
      saveLabel: l10n.save,
      cancelLabel: l10n.cancel,
    );
    if (selected != null) setState(() => _birthDate = selected);
  }

  Future<void> _pickAvatar() async {
    final avatar = await pickProfileAvatar();
    if (avatar != null && mounted) setState(() => _avatarUrl = avatar);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_birthDate == null) {
      setState(
        () => _errorMessage = AppLocalizations.of(context).chooseBirthDate,
      );
      return;
    }
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    try {
      final heightCm = double.tryParse(_height.text.trim());
      final weightKg = double.tryParse(_weight.text.trim());
      await widget.profileService.saveProfile(
        user: widget.user,
        email: _accountEmail,
        firstName: _firstName.text,
        middleName: _middleName.text,
        lastName: _lastName.text,
        username: _username.text,
        birthPlace: _birthPlace.text,
        birthDate: _birthDate!,
        gender: _gender,
        heightCM: heightCm,
        weightKG: weightKg,
        activityLevel: _activityLevel,
        goal: _goal,
        locale: Localizations.localeOf(context).languageCode,
        bio: '',
        avatarUrl: _avatarUrl,
      );
      await _syncBodyProfile(
        heightCm: heightCm,
        weightKg: weightKg,
        gender: _gender,
        birthDate: _birthDate!,
        activityLevel: _activityLevel,
      );
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => HomeScreen(user: widget.user)),
        (route) => false,
      );
    } catch (_) {
      if (mounted) {
        setState(() => _errorMessage = AppLocalizations.of(context).saveFailed);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _syncBodyProfile({
    required double? heightCm,
    required double? weightKg,
    required String gender,
    required DateTime birthDate,
    required String? activityLevel,
  }) async {
    final bindings = AppBindingsScope.maybeOf(context);
    if (bindings == null) return;
    try {
      BodyProfile? existing;
      try { existing = await bindings.bodyProfileRepository.get(); } catch (_) {}

      final resolvedHeight = (heightCm != null && heightCm > 0)
          ? heightCm
          : (existing?.heightCm != null && existing!.heightCm! > 0 ? existing.heightCm : null);
      final resolvedWeight = (weightKg != null && weightKg > 0)
          ? weightKg
          : (existing?.weightKg != null && existing!.weightKg! > 0 ? existing.weightKg : null);
      if (resolvedHeight == null || resolvedWeight == null) return;

      final fitnessLevel = _mapActivityToFitnessLevel(activityLevel) ?? existing?.fitnessLevel ?? 'beginner';
      final waistCm = (existing?.waistCm != null && existing!.waistCm! > 0) ? existing.waistCm! : 75.0;
      final handDominance = (existing?.handDominance?.trim().isNotEmpty ?? false) ? existing!.handDominance! : 'right';
      final exerciseTarget = (existing?.exerciseTarget?.trim().isNotEmpty ?? false) ? existing!.exerciseTarget! : 'general_fitness';

      await bindings.bodyProfileRepository.save(BodyProfileInput(
        gender: gender,
        birthDate: birthDate,
        heightCm: resolvedHeight,
        weightKg: resolvedWeight,
        waistCm: waistCm,
        fitnessLevel: fitnessLevel,
        handDominance: handDominance,
        exerciseTarget: exerciseTarget,
      ));

      if (weightKg != null && weightKg > 0) {
        try { await bindings.bodyMetricsRepository.add(BodyMetricInput(weightKg: weightKg)); } catch (_) {}
      }
    } catch (_) {}
  }

  String? _mapActivityToFitnessLevel(String? activityLevel) {
    final v = activityLevel?.trim().toLowerCase();
    if (v == null || v.isEmpty) return null;
    switch (v) {
      case 'sedentary':
      case 'low':
      case 'light':
        return 'beginner';
      case 'moderate':
      case 'active':
        return 'intermediate';
      case 'very_active':
      case 'extreme':
        return 'advanced';
      default:
        return v;
    }
  }
  @override
  Widget build(BuildContext context) {
    final fullName = _fullName;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(titleCase(l10n.completeProfile)),
        titleSpacing: 16,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 18),
            child: Center(
              child: Text('1/1', style: TextStyle(color: Colors.grey.shade600)),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            children: [
              Text(
                l10n.tellUsAboutYou,
                style: TextStyle(
                  color: Color(0xFF0D1930),
                  fontSize: 30,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.profileSubtitle,
                style: TextStyle(color: Color(0xFF6B7890), height: 1.4),
              ),
              const SizedBox(height: 26),
              Center(
                child: Column(
                  children: [
                    ProfileAvatar(avatarUrl: _avatarUrl, radius: 44),
                    TextButton.icon(
                      onPressed: _pickAvatar,
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: Text(l10n.changeProfilePhoto),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _formGroup(context, [
                _field(_firstName, l10n.firstName, required: true),
                _field(_middleName, l10n.middleName),
                _field(_lastName, l10n.lastName, required: true),
                _readonlyField(
                  l10n.generatedFullName,
                  fullName.isEmpty ? l10n.fullNameAuto : fullName,
                ),
                TextFormField(
                  initialValue: _accountEmail,
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: l10n.email,
                    prefixIcon: const Icon(Icons.email_outlined),
                  ),
                ),
                _field(
                  _username,
                  l10n.username,
                  required: true,
                  prefixText: '@ ',
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.required;
                    }
                    if (value.contains(' ')) return l10n.usernameNoSpace;
                    return null;
                  },
                ),
                _field(_birthPlace, l10n.birthPlace, required: true),
                _birthDateRow(context),
                _dropdown(
                  label: l10n.gender,
                  value: _gender,
                  items: {
                    'male': l10n.male,
                    'female': l10n.female,
                    'other': l10n.other,
                  },
                  onChanged: (value) => setState(() => _gender = value),
                ),
                _field(_height, l10n.height, number: true),
                _field(_weight, l10n.weight, number: true),
                _dropdown(
                  label: l10n.activityLevel,
                  value: _activityLevel,
                  items: {
                    'sedentary': l10n.sedentary,
                    'light': l10n.lowActivity,
                    'moderate': l10n.moderate,
                    'active': l10n.active,
                    'extreme': l10n.extreme,
                  },
                  onChanged: (value) => setState(() => _activityLevel = value),
                ),
                _dropdown(
                  label: l10n.fitnessGoal,
                  value: _goal,
                  items: {
                    'lose': l10n.loseWeight,
                    'maintain': l10n.maintain,
                    'gain': l10n.buildMuscle,
                    'endurance': l10n.endurance,
                  },
                  onChanged: (value) => setState(() => _goal = value),
                ),
              ]),
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Text(
                  _errorMessage!,
                  style: TextStyle(color: Colors.red.shade700),
                ),
              ],
              const SizedBox(height: 26),
              SizedBox(
                height: 56,
                child: FilledButton(
                  onPressed: _isSaving ? null : _save,
                  child: _isSaving
                      ? const CircularProgressIndicator()
                      : Text(l10n.saveContinue),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool required = false,
    bool number = false,
    String? prefixText,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: number ? TextInputType.number : TextInputType.text,
      textCapitalization: number
          ? TextCapitalization.none
          : TextCapitalization.words,
      maxLines: maxLines,
      decoration: InputDecoration(labelText: label, prefixText: prefixText),
      validator:
          validator ??
          (required
              ? (value) => value == null || value.trim().isEmpty
                    ? AppLocalizations.of(context).required
                    : null
              : null),
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _readonlyField(String label, String value) {
    return TextFormField(
      initialValue: value,
      readOnly: true,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.auto_awesome_outlined),
      ),
    );
  }

  Widget _dropdown({
    required String label,
    required String value,
    required Map<String, String> items,
    required ValueChanged<String> onChanged,
  }) {
    final l10n = AppLocalizations.of(context);
    return AppSelectField<String>(
      label: label,
      value: value,
      searchHint: l10n.search,
      noResultsLabel: l10n.noResults,
      options: items.entries
          .map(
            (entry) => AppOption<String>(value: entry.key, label: entry.value),
          )
          .toList(growable: false),
      onChanged: onChanged,
    );
  }

  /// Wraps the form rows in one shared surface: the fields themselves are
  /// borderless and separated by thin dividers.
  Widget _formGroup(BuildContext context, List<Widget> rows) {
    final colors = Theme.of(context).colorScheme;
    return Theme(
      data: Theme.of(context).copyWith(
        inputDecorationTheme: const InputDecorationTheme(
          filled: false,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest.withValues(alpha: .45),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colors.outline),
        ),
        child: Column(
          children: [
            for (var index = 0; index < rows.length; index++) ...[
              if (index > 0) const Divider(height: 1),
              rows[index],
            ],
          ],
        ),
      ),
    );
  }

  Widget _birthDateRow(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return InkWell(
      onTap: _selectBirthDate,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: l10n.birthDate,
          prefixIcon: const Icon(Icons.calendar_month_outlined),
          suffixIcon: const Icon(Icons.chevron_right),
        ),
        child: Text(
          _birthDate == null
              ? '--'
              : '${_birthDate!.day}/${_birthDate!.month}/${_birthDate!.year}',
        ),
      ),
    );
  }
}
