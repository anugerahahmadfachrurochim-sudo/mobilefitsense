import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../common/widgets/app_options_sheet.dart';
import '../../../../../../common/widgets/app_text_field.dart';
import '../../../../../../data/models/support_models.dart';
import '../../../../../../localization/app_localizations.dart';
import '../../../../../../utils/constants/app_sizes.dart';

/// Writes one support message and hands it to [onSubmit].
///
/// The parent owns delivery (the backend repository), so the form stays
/// testable without Firebase or HTTP.
class SupportForm extends StatefulWidget {
  const SupportForm({
    super.key,
    required this.onSubmit,
    this.initialCategory = 'general',
    this.showCategory = true,
  });

  final Future<void> Function(SupportRequestInput input) onSubmit;
  final String initialCategory;
  final bool showCategory;

  @override
  State<SupportForm> createState() => _SupportFormState();
}

class _SupportFormState extends State<SupportForm> {
  final _formKey = GlobalKey<FormState>();
  final _subject = TextEditingController();
  final _message = TextEditingController();
  late String _category = widget.initialCategory;
  bool _sending = false;

  @override
  void dispose() {
    _subject.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sending = true);
    try {
      await widget.onSubmit(
        SupportRequestInput(
          category: _category,
          subject: _subject.text.trim(),
          message: _message.text.trim(),
          platform: defaultTargetPlatform.name,
          appVersion: '1.0.0',
        ),
      );
      if (!mounted) return;
      _subject.clear();
      _message.clear();
      messenger.showSnackBar(SnackBar(content: Text(l10n.supportSent)));
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(l10n.supportFailed)));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.supportFormTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          if (widget.showCategory) ...[
            const SizedBox(height: AppSizes.small),
            AppSelectField<String>(
              label: l10n.supportCategory,
              value: _category,
              searchHint: l10n.search,
              noResultsLabel: l10n.noResults,
              options: [
                AppOption(value: 'general', label: l10n.supportCategoryGeneral),
                AppOption(
                  value: 'technical',
                  label: l10n.supportCategoryTechnical,
                ),
                AppOption(value: 'data', label: l10n.supportCategoryData),
                AppOption(value: 'account', label: l10n.supportCategoryAccount),
              ],
              onChanged: (value) => setState(() => _category = value),
            ),
          ],
          const SizedBox(height: AppSizes.small),
          AppTextField(
            controller: _subject,
            label: l10n.supportSubject,
            hint: l10n.supportSubjectHint,
            validator: (value) => (value == null || value.trim().isEmpty)
                ? l10n.supportSubjectRequired
                : null,
          ),
          const SizedBox(height: AppSizes.small),
          AppTextField(
            controller: _message,
            label: l10n.supportMessage,
            hint: l10n.supportMessageHint,
            maxLines: 5,
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) return l10n.supportMessageRequired;
              if (text.length < 10) return l10n.supportMessageTooShort;
              return null;
            },
          ),
          const SizedBox(height: AppSizes.medium),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _sending ? null : _submit,
              icon: _sending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send_outlined),
              label: Text(_sending ? l10n.supportSending : l10n.supportSend),
            ),
          ),
        ],
      ),
    );
  }
}
