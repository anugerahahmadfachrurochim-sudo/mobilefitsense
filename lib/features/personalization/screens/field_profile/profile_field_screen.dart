import 'package:material_ui/material_ui.dart';

import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/common/styles/app_styles.dart';
import 'package:mobile/common/widgets/app_button.dart';
import 'package:mobile/common/widgets/app_snackbar.dart';
import 'package:mobile/common/widgets/app_text_field.dart';
import 'package:mobile/data/repositories/personalization_repository.dart';
import 'package:mobile/data/repositories/repository_support.dart';
import 'package:mobile/features/personalization/controllers/personalization_controller.dart';
import 'package:mobile/features/personalization/models/profile_models.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/constants/app_sizes.dart';
import 'package:mobile/utils/validators/app_validators.dart';

class ProfileFieldScreen extends StatefulWidget {
  const ProfileFieldScreen({
    super.key,
    required this.fieldKey,
    this.initialValue,
    this.profile,
    this.repository,
  });

  final String fieldKey;
  final String? initialValue;
  final ProfileDraft? profile;
  final PersonalizationRepository? repository;

  @override
  State<ProfileFieldScreen> createState() => _ProfileFieldScreenState();
}

class _ProfileFieldScreenState extends State<ProfileFieldScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;
  PersonalizationController? _personalization;
  ProfileDraft? _baseProfile;
  bool _resolved = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _baseProfile = widget.profile;
    _controller = TextEditingController(
      text: widget.initialValue ?? _readField(widget.profile),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_resolved) return;
    _resolved = true;
    final repo =
        widget.repository ??
        AppBindingsScope.maybeOf(context)?.personalizationRepository;
    if (repo != null) {
      _personalization = PersonalizationController(repository: repo);
      if (_baseProfile == null) {
        _loadExistingProfile();
      }
    }
  }

  Future<void> _loadExistingProfile() async {
    final controller = _personalization;
    if (controller == null) return;
    await controller.loadCached();
    if (!mounted) return;
    final loaded = controller.state.data;
    if (loaded == null) return;
    _baseProfile = loaded;
    if (_controller.text.trim().isEmpty) {
      setState(() => _controller.text = _readField(loaded));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _personalization?.dispose();
    super.dispose();
  }

  String _readField(ProfileDraft? profile) {
    if (profile == null) return '';
    return switch (widget.fieldKey) {
      'gender' => profile.gender,
      'username' => profile.username,
      'birthPlace' => profile.birthPlace,
      _ => '',
    };
  }

  ProfileDraft _applyField(ProfileDraft base, String value) {
    return ProfileDraft(
      email: base.email,
      firstName: base.firstName,
      middleName: base.middleName,
      lastName: base.lastName,
      username: widget.fieldKey == 'username' ? value : base.username,
      birthPlace: widget.fieldKey == 'birthPlace' ? value : base.birthPlace,
      birthDate: base.birthDate,
      gender: widget.fieldKey == 'gender' ? value : base.gender,
      heightCm: base.heightCm,
      weightKg: base.weightKg,
      activityLevel: base.activityLevel,
      goal: base.goal,
      bio: base.bio,
      avatarUrl: base.avatarUrl,
    );
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final value = _controller.text.trim();
    if (widget.fieldKey == 'gender' && value.isEmpty) {
      AppSnackBar.show(context, l10n.fillRequired);
      return;
    }

    final personalization = _personalization;
    if (personalization == null) {
      AppSnackBar.show(context, l10n.saveFailed, type: AppSnackBarType.error);
      return;
    }

    setState(() => _saving = true);
    try {
      final updated = _applyField(_baseProfile ?? const ProfileDraft(), value);
      await personalization.saveProfile(updated);
      if (!mounted) return;
      AppSnackBar.show(
        context,
        l10n.profileUpdated,
        type: AppSnackBarType.success,
      );
      Navigator.of(context).maybePop(true);
    } on QueuedWriteException {
      if (!mounted) return;
      AppSnackBar.show(
        context,
        l10n.changesQueued,
        type: AppSnackBarType.success,
      );
      Navigator.of(context).maybePop(true);
    } catch (_) {
      if (!mounted) return;
      AppSnackBar.show(context, l10n.saveFailed, type: AppSnackBarType.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = _title(l10n);
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(title))),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: AppStyles.pagePadding,
          children: [
            Text(
              widget.fieldKey == 'gender' ? l10n.chooseGender : title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSizes.large),
            if (widget.fieldKey == 'gender')
              RadioGroup<String>(
                groupValue: _controller.text.isEmpty ? null : _controller.text,
                onChanged: (value) =>
                    setState(() => _controller.text = value ?? ''),
                child: Column(
                  children: [
                    _option(l10n.male, 'male'),
                    _option(l10n.female, 'female'),
                    _option(l10n.other, 'other'),
                  ],
                ),
              )
            else
              AppTextField(
                controller: _controller,
                label: title,
                validator: (value) =>
                    AppValidators.required(value, message: l10n.fillRequired),
              ),
            const SizedBox(height: AppSizes.extraLarge),
            AppButton(
              label: l10n.save,
              icon: Icons.check,
              loading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }

  RadioListTile<String> _option(String label, String value) {
    return RadioListTile<String>(
      value: value,
      title: Text(label),
      contentPadding: EdgeInsets.zero,
    );
  }

  String _title(AppLocalizations l10n) => switch (widget.fieldKey) {
    'gender' => l10n.gender,
    'username' => l10n.username,
    'birthPlace' => l10n.birthPlace,
    _ => l10n.profileDetails,
  };
}
