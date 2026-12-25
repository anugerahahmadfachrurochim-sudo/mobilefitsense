import 'package:material_ui/material_ui.dart';

import 'package:mobile/utils/constants/app_sizes.dart';
import 'package:mobile/common/widgets/app_button.dart';
import 'package:mobile/common/widgets/app_snackbar.dart';
import 'package:mobile/common/widgets/app_text_field.dart';
import 'package:mobile/localization/app_localizations.dart';

class ProfileFieldScreen extends StatefulWidget {
  const ProfileFieldScreen({super.key, required this.fieldKey});

  final String fieldKey;

  @override
  State<ProfileFieldScreen> createState() => _ProfileFieldScreenState();
}

class _ProfileFieldScreenState extends State<ProfileFieldScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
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
          padding: AppSizes.pagePadding,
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
                validator: (value) => value == null || value.trim().isEmpty
                    ? l10n.fillRequired
                    : null,
              ),
            const SizedBox(height: AppSizes.extraLarge),
            AppButton(
              label: l10n.save,
              icon: Icons.check,
              onPressed: () {
                if (_formKey.currentState?.validate() ?? false) {
                  AppSnackBar.show(
                    context,
                    l10n.profileUpdated,
                    type: AppSnackBarType.success,
                  );
                }
              },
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
    'bio' => l10n.bioOptional,
    _ => l10n.profileDetails,
  };
}
