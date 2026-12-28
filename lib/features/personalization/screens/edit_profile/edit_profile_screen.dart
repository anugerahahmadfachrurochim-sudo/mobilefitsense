import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mobile/utils/constants/app_sizes.dart';
import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/common/widgets/app_button.dart';
import 'package:mobile/common/widgets/app_options_sheet.dart';
import 'package:mobile/common/widgets/app_sheets.dart';
import 'package:mobile/common/widgets/profile_avatar.dart';
import 'package:mobile/common/widgets/app_snackbar.dart';
import 'package:mobile/common/widgets/app_text_field.dart';
import 'package:mobile/data/models/account_identity.dart';
import 'package:mobile/features/personalization/models/profile_models.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/data/repositories/profile_service.dart';
import 'package:mobile/features/body_metrics/models/body_metric_models.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({
    super.key,
    this.user,
    this.profileService,
    this.profileLoader,
  });

  final User? user;
  final ProfileService? profileService;
  final ProfileLoader? profileLoader;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstName;
  late final TextEditingController _middleName;
  late final TextEditingController _lastName;
  late final TextEditingController _email;
  late final TextEditingController _username;
  late final TextEditingController _birthPlace;
  late final TextEditingController _height;
  late final TextEditingController _weight;
  DateTime? _birthDate;
  String? _gender;
  String? _activityLevel;
  String? _goal;
  String _avatarUrl = '';
  bool _saving = false;
  bool _loadingProfile = false;
  ProfileService? _resolvedService;
  bool _resolvedDependencies = false;
  bool _profileLoadStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_resolvedDependencies) return;
    _resolvedDependencies = true;
    _resolvedService =
        widget.profileService ??
        AppBindingsScope.maybeOf(context)?.profileService;
    if (_profileLoadStarted) return;
    _profileLoadStarted = true;
    final loader = widget.profileLoader ?? _serviceProfileLoader();
    if (loader == null) return;
    _loadingProfile = true;
    unawaited(_loadProfile(loader));
  }

  ProfileLoader? _serviceProfileLoader() {
    final user = widget.user ?? _currentUserOrNull();
    if (user == null) return null;
    return () async {
      final service = _resolvedService ?? ProfileService();
      return (await service.getProfileCached()).data;
    };
  }

  Future<void> _loadProfile(ProfileLoader loader) async {
    try {
      final profile = await loader();
      if (!mounted) return;
      _applyProfile(profile);
    } catch (_) {
      // The form remains usable with Firebase's display name and empty fields.
    } finally {
      if (mounted) setState(() => _loadingProfile = false);
    }
  }

  void _applyProfile(ProfileDraft profile) {
    if (profile.email.isNotEmpty) _email.text = profile.email;
    _firstName.text = profile.firstName.isEmpty
        ? _firstName.text
        : profile.firstName;
    _middleName.text = profile.middleName;
    _lastName.text = profile.lastName.isEmpty
        ? _lastName.text
        : profile.lastName;
    _username.text = profile.username.isEmpty
        ? _username.text
        : profile.username;
    _birthPlace.text = profile.birthPlace;
    _height.text = profile.heightCm?.toString() ?? '';
    _weight.text = profile.weightKg?.toString() ?? '';
    setState(() {
      _birthDate = profile.birthDate;
      _gender = _emptyToNull(profile.gender);
      _activityLevel = _emptyToNull(profile.activityLevel);
      _goal = _emptyToNull(profile.goal);
      _avatarUrl = profile.avatarUrl.isNotEmpty
          ? profile.avatarUrl
          : (AccountIdentity.photoUrl(widget.user) ?? _avatarUrl);
    });
  }

  User? _currentUserOrNull() {
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  String? _emptyToNull(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  void initState() {
    super.initState();
    final name = AccountIdentity.displayName(widget.user)
        .trim()
        .split(RegExp(r'\s+'));
    _firstName = TextEditingController(text: name.isEmpty ? '' : name.first);
    _middleName = TextEditingController();
    _lastName = TextEditingController(
      text: name.length > 1 ? name.sublist(1).join(' ') : '',
    );
    _username = TextEditingController(
      text: AccountIdentity.email(widget.user)
          .split('@')
          .first
          .replaceAll(RegExp(r'[^a-zA-Z0-9._]'), ''),
    );
    _email = TextEditingController(text: AccountIdentity.email(widget.user));
    _birthPlace = TextEditingController();
    _height = TextEditingController();
    _weight = TextEditingController();
  }

  @override
  void dispose() {
    for (final controller in [
      _firstName,
      _middleName,
      _lastName,
      _email,
      _username,
      _birthPlace,
      _height,
      _weight,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(l10n.editProfile))),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: AppSizes.pagePadding,
          children: [
            Text(l10n.profileSubtitle),
            if (_loadingProfile) ...[
              const SizedBox(height: AppSizes.small),
              const LinearProgressIndicator(),
            ],
            const SizedBox(height: AppSizes.large),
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
            const SizedBox(height: AppSizes.medium),
            TextFormField(
              controller: _email,
              readOnly: true,
              decoration: InputDecoration(
                labelText: l10n.email,
                prefixIcon: const Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: AppSizes.medium),
            AppTextField(
              controller: _firstName,
              label: l10n.firstName,
              icon: Icons.person_outline,
              validator: _required(l10n),
            ),
            const SizedBox(height: AppSizes.medium),
            AppTextField(
              controller: _middleName,
              label: l10n.middleName,
              icon: Icons.person_outline,
            ),
            const SizedBox(height: AppSizes.medium),
            AppTextField(
              controller: _lastName,
              label: l10n.lastName,
              icon: Icons.person_outline,
            ),
            const SizedBox(height: AppSizes.medium),
            AppTextField(
              controller: _username,
              label: l10n.username,
              icon: Icons.alternate_email,
              validator: _required(l10n),
            ),
            const SizedBox(height: AppSizes.medium),
            AppTextField(
              controller: _birthPlace,
              label: l10n.birthPlace,
              icon: Icons.location_on_outlined,
            ),
            const SizedBox(height: AppSizes.medium),
            _DateField(
              label: l10n.birthDate,
              value: _birthDate,
              onTap: _selectBirthDate,
            ),
            const SizedBox(height: AppSizes.medium),
            _ChoiceField(
              label: l10n.gender,
              value: _gender == null ? l10n.chooseGender : _genderLabel(l10n),
              onTap: () => _chooseGender(l10n),
            ),
            const SizedBox(height: AppSizes.medium),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _height,
                    label: l10n.height,
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: AppSizes.medium),
                Expanded(
                  child: AppTextField(
                    controller: _weight,
                    label: l10n.weight,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.medium),
            _ChoiceField(
              label: l10n.activityLevel,
              value: _activityLabel(l10n),
              onTap: () => _chooseActivityLevel(l10n),
            ),
            const SizedBox(height: AppSizes.medium),
            _ChoiceField(
              label: l10n.fitnessGoal,
              value: _goalLabel(l10n),
              onTap: () => _chooseGoal(l10n),
            ),
            const SizedBox(height: AppSizes.extraLarge),
            AppButton(
              label: l10n.saveChanges,
              icon: Icons.check,
              loading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }

  FormFieldValidator<String> _required(AppLocalizations l10n) {
    return (value) =>
        value == null || value.trim().isEmpty ? l10n.fillRequired : null;
  }

  String _genderLabel(AppLocalizations l10n) => switch (_gender) {
    'male' => l10n.male,
    'female' => l10n.female,
    _ => l10n.other,
  };

  String _activityLabel(AppLocalizations l10n) => switch (_activityLevel) {
    'sedentary' => l10n.sedentary,
    'low' || 'light' => l10n.lowActivity,
    'moderate' => l10n.moderate,
    'active' => l10n.active,
    'extreme' => l10n.extreme,
    _ => l10n.activityLevel,
  };

  String _goalLabel(AppLocalizations l10n) => switch (_goal) {
    'lose_weight' || 'lose' => l10n.loseWeight,
    'maintain' => l10n.maintain,
    'build_muscle' || 'gain' => l10n.buildMuscle,
    'endurance' => l10n.endurance,
    _ => l10n.fitnessGoal,
  };

  Future<void> _selectBirthDate() async {
    final l10n = AppLocalizations.of(context);
    final selected = await showAppDatePickerSheet(
      context: context,
      title: l10n.birthDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      initialDate:
          _birthDate ?? DateTime.now().subtract(const Duration(days: 365 * 25)),
      saveLabel: l10n.save,
      cancelLabel: l10n.cancel,
    );
    if (selected != null) setState(() => _birthDate = selected);
  }

  Future<void> _chooseGender(AppLocalizations l10n) async {
    final value = await _choose<String>(l10n.gender, [
      (l10n.male, 'male'),
      (l10n.female, 'female'),
      (l10n.other, 'other'),
    ]);
    if (value != null) setState(() => _gender = value);
  }

  Future<void> _chooseActivityLevel(AppLocalizations l10n) async {
    final value = await _choose<String>(l10n.activityLevel, [
      (l10n.sedentary, 'sedentary'),
      (l10n.lowActivity, 'low'),
      (l10n.moderate, 'moderate'),
      (l10n.active, 'active'),
      (l10n.extreme, 'extreme'),
    ]);
    if (value != null) setState(() => _activityLevel = value);
  }

  Future<void> _chooseGoal(AppLocalizations l10n) async {
    final value = await _choose<String>(l10n.fitnessGoal, [
      (l10n.loseWeight, 'lose_weight'),
      (l10n.maintain, 'maintain'),
      (l10n.buildMuscle, 'build_muscle'),
      (l10n.endurance, 'endurance'),
    ]);
    if (value != null) setState(() => _goal = value);
  }

  Future<T?> _choose<T>(String title, List<(String, T)> options) {
    final l10n = AppLocalizations.of(context);
    return showAppOptionsSheet<T>(
      context: context,
      title: title,
      searchHint: l10n.search,
      noResultsLabel: l10n.noResults,
      options: [
        for (final option in options)
          AppOption(value: option.$2, label: option.$1),
      ],
    );
  }

  Future<void> _pickAvatar() async {
    final avatar = await pickProfileAvatar();
    if (avatar != null && mounted) setState(() => _avatarUrl = avatar);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final user = widget.user ?? FirebaseAuth.instance.currentUser;
    if (user == null || _birthDate == null || _gender == null) {
      if (mounted) {
        AppSnackBar.show(context, AppLocalizations.of(context).fillRequired);
      }
      return;
    }
    setState(() => _saving = true);
    try {
      final heightCm = double.tryParse(_height.text.trim());
      final weightKg = double.tryParse(_weight.text.trim());
      final result = await (_resolvedService ?? ProfileService()).saveProfile(
        user: user,
        email: _email.text.trim(),
        firstName: _firstName.text.trim(),
        middleName: _middleName.text.trim(),
        lastName: _lastName.text.trim(),
        username: _username.text.trim(),
        birthPlace: _birthPlace.text.trim(),
        birthDate: _birthDate!,
        gender: _gender!,
        heightCM: heightCm,
        weightKG: weightKg,
        activityLevel: _activityLevel ?? 'moderate',
        goal: _goal ?? 'maintain',
        locale: Localizations.localeOf(context).languageCode,
        bio: '',
        avatarUrl: _avatarUrl,
      );
      await _syncBodyProfile(
        heightCm: heightCm,
        weightKg: weightKg,
        gender: _gender!,
        birthDate: _birthDate!,
        activityLevel: _activityLevel,
      );
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        AppSnackBar.show(
          context,
          result.queued ? l10n.changesQueued : l10n.profileUpdated,
          type: AppSnackBarType.success,
        );
      }
    } catch (_) {
      if (mounted) {
        AppSnackBar.show(context, AppLocalizations.of(context).saveFailed);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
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
      try {
        existing = await bindings.bodyProfileRepository.get();
      } catch (_) {}

      final resolvedHeight = (heightCm != null && heightCm > 0)
          ? heightCm
          : (existing?.heightCm != null && existing!.heightCm! > 0 ? existing.heightCm : null);
      final resolvedWeight = (weightKg != null && weightKg > 0)
          ? weightKg
          : (existing?.weightKg != null && existing!.weightKg! > 0 ? existing.weightKg : null);
      if (resolvedHeight == null || resolvedWeight == null) return;

      final fitnessLevel = _mapActivityToFitnessLevel(activityLevel) ??
          existing?.fitnessLevel ??
          'beginner';
      final waistCm = (existing?.waistCm != null && existing!.waistCm! > 0)
          ? existing.waistCm!
          : 75.0; // sensible default; user can update in body metrics
      final handDominance = (existing?.handDominance?.trim().isNotEmpty ?? false)
          ? existing!.handDominance!
          : 'right';
      final exerciseTarget = (existing?.exerciseTarget?.trim().isNotEmpty ?? false)
          ? existing!.exerciseTarget!
          : 'general_fitness';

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

      // Also record weight as a body metric entry when provided.
      if (weightKg != null && weightKg > 0) {
        try {
          await bindings.bodyMetricsRepository.add(BodyMetricInput(
            weightKg: weightKg,
          ));
        } catch (_) {
          // Non-fatal: profile sync already succeeded.
        }
      }
    } catch (_) {
      // Best-effort sync; canonical profile is already saved.
    }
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
}
class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.inputRadius),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.calendar_today_outlined),
        ),
        child: Text(
          value == null
              ? label
              : '${value!.day}/${value!.month}/${value!.year}',
        ),
      ),
    );
  }
}

class _ChoiceField extends StatelessWidget {
  const _ChoiceField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.inputRadius),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.expand_more),
        ),
        child: Text(value),
      ),
    );
  }
}
