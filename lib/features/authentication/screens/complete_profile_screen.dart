import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/common/widgets/app_options_sheet.dart';
import 'package:mobile/common/widgets/profile_avatar.dart';
import 'package:mobile/data/repositories/profile_service.dart';
import 'package:mobile/features/home/screens/home_screen.dart';

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({
    super.key,
    required this.user,
    required this.profileService,
  });

  final User user;
  final ProfileService profileService;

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
  final _bio = TextEditingController();
  String _gender = 'other';
  String _activityLevel = 'moderate';
  String _goal = 'maintain';
  String _locale = 'id';
  String _units = 'metric';
  String _avatarUrl = '';
  DateTime? _birthDate;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final names = (widget.user.displayName ?? '').trim().split(RegExp(r'\s+'));
    _firstName.text = names.isEmpty ? '' : names.first;
    _lastName.text = names.length > 1 ? names.last : '';
    _middleName.text = names.length > 2
        ? names.sublist(1, names.length - 1).join(' ')
        : '';
    _avatarUrl = widget.user.photoURL ?? '';
    final emailName = (widget.user.email ?? '').split('@').first;
    _username.text = emailName.replaceAll(RegExp(r'[^a-zA-Z0-9._]'), '');
  }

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
      _bio,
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
    final selected = await showDatePicker(
      context: context,
      firstDate: DateTime(1940),
      lastDate: DateTime.now().subtract(const Duration(days: 365 * 13)),
      initialDate: DateTime(2000),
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
      await widget.profileService.saveProfile(
        user: widget.user,
        firstName: _firstName.text,
        middleName: _middleName.text,
        lastName: _lastName.text,
        username: _username.text,
        birthPlace: _birthPlace.text,
        birthDate: _birthDate!,
        gender: _gender,
        heightCM: double.parse(_height.text),
        weightKG: double.parse(_weight.text),
        activityLevel: _activityLevel,
        goal: _goal,
        locale: _locale,
        units: _units,
        bio: _bio.text,
        avatarUrl: _avatarUrl,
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

  @override
  Widget build(BuildContext context) {
    final fullName = _fullName;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.completeProfile),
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
                  fontWeight: FontWeight.w800,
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
              _field(_firstName, l10n.firstName, required: true),
              const SizedBox(height: 12),
              _field(_middleName, l10n.middleName),
              const SizedBox(height: 12),
              _field(_lastName, l10n.lastName, required: true),
              const SizedBox(height: 12),
              _readonlyField(
                l10n.generatedFullName,
                fullName.isEmpty ? l10n.fullNameAuto : fullName,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: widget.user.email ?? '',
                readOnly: true,
                decoration: InputDecoration(
                  labelText: l10n.email,
                  prefixIcon: const Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 12),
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
              const SizedBox(height: 12),
              _field(_birthPlace, l10n.birthPlace, required: true),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _selectBirthDate,
                icon: const Icon(Icons.calendar_month_outlined),
                label: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _birthDate == null
                        ? l10n.birthDate
                        : '${_birthDate!.day}/${_birthDate!.month}/${_birthDate!.year}',
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  alignment: Alignment.centerLeft,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 12),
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
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _field(_height, l10n.height, number: true)),
                  const SizedBox(width: 12),
                  Expanded(child: _field(_weight, l10n.weight, number: true)),
                ],
              ),
              const SizedBox(height: 12),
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
              const SizedBox(height: 12),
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
              const SizedBox(height: 12),
              _field(_bio, l10n.bioOptional, maxLines: 3),
              const SizedBox(height: 18),
              _segmented(
                label: l10n.language,
                values: {'id': l10n.indonesian, 'en': l10n.english},
                selected: _locale,
                onChanged: (value) => setState(() => _locale = value),
              ),
              const SizedBox(height: 14),
              _segmented(
                label: l10n.units,
                values: {'metric': l10n.metric, 'imperial': l10n.imperial},
                selected: _units,
                onChanged: (value) => setState(() => _units = value),
              ),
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

  Widget _segmented({
    required String label,
    required Map<String, String> values,
    required String selected,
    required ValueChanged<String> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Colors.grey.shade700)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: values.entries
              .map(
                (entry) => ChoiceChip(
                  label: Text(entry.value),
                  selected: selected == entry.key,
                  onSelected: (_) => onChanged(entry.key),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}
