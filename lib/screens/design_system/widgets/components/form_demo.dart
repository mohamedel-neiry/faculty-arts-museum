import 'package:material_ui/material_ui.dart';

import '../../../../localization/generated/app_localizations.dart';
import '../../../../theme/app_tokens.dart';
import '../../../../widgets/glass/glass_button.dart';
import '../../../../widgets/glass/glass_dropdown.dart';
import '../../../../widgets/glass/glass_states.dart';
import '../../../../widgets/glass/glass_text_field.dart';
import 'demo_feedback.dart';

/// Topics offered by the form specimen.
enum DemoVisitTopic { research, education, other }

/// A demonstration form with real validation. Nothing is sent or stored:
/// "Check the form" only validates, and a valid form shows a success state.
///
/// The fields deliberately carry no autofill hints: a specimen must not
/// invite the browser to fill in the visitor's real name or address.
class FormDemo extends StatefulWidget {
  const FormDemo({super.key});

  @override
  State<FormDemo> createState() => _FormDemoState();
}

class _FormDemoState extends State<FormDemo> {
  static final RegExp _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  bool _groupVisit = false;
  bool _valid = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String name = value?.trim() ?? '';
    if (name.isEmpty) return l10n.formNameRequired;
    if (name.runes.length < 2) return l10n.formNameTooShort;
    return null;
  }

  String? _validateEmail(String? value) {
    final String email = value?.trim() ?? '';
    return _emailPattern.hasMatch(email) ? null : AppLocalizations.of(context).formEmailInvalid;
  }

  void _submit() {
    final bool valid = _formKey.currentState?.validate() ?? false;
    setState(() => _valid = valid);
  }

  void _reset() {
    // FormState.reset also empties the text controllers without counting
    // it as user input, so no "required" errors appear afterwards.
    _formKey.currentState?.reset();
    setState(() {
      _groupVisit = false;
      _valid = false;
    });
  }

  /// Any edit after a successful check hides the success message: it
  /// described the values as they were.
  void _onFormChanged() {
    if (_valid) setState(() => _valid = false);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Material(
      type: MaterialType.transparency,
      child: Form(
        key: _formKey,
        onChanged: _onFormChanged,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GlassTextFormField(
              key: const ValueKey('form-name'),
              controller: _name,
              label: l10n.formNameLabel,
              hintText: l10n.formNameHint,
              textInputAction: TextInputAction.next,
              validator: _validateName,
            ),
            const SizedBox(height: AppSpacing.md),
            GlassTextFormField(
              key: const ValueKey('form-email'),
              controller: _email,
              label: l10n.formEmailLabel,
              helperText: l10n.formEmailHelper,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              // Addresses are Latin and read left to right in both languages.
              textDirection: TextDirection.ltr,
              validator: _validateEmail,
            ),
            const SizedBox(height: AppSpacing.md),
            FormField<DemoVisitTopic>(
              key: const ValueKey('form-topic'),
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (value) => value == null ? l10n.formTopicRequired : null,
              builder: (field) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  GlassDropdown<DemoVisitTopic>(
                    label: l10n.formTopicLabel,
                    hintText: l10n.formTopicHint,
                    value: field.value,
                    onChanged: field.didChange,
                    items: [
                      GlassDropdownItem(value: DemoVisitTopic.research, label: l10n.formTopicResearch),
                      GlassDropdownItem(value: DemoVisitTopic.education, label: l10n.formTopicEducation),
                      GlassDropdownItem(value: DemoVisitTopic.other, label: l10n.formTopicOther),
                    ],
                  ),
                  if (field.errorText case final String error) DemoFieldError(error),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SwitchListTile(
              key: const ValueKey('form-group-visit'),
              value: _groupVisit,
              onChanged: (value) => setState(() => _groupVisit = value),
              title: Text(l10n.formGroupVisit),
              contentPadding: EdgeInsets.zero,
            ),
            FormField<bool>(
              key: const ValueKey('form-agree'),
              initialValue: false,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (value) => (value ?? false) ? null : l10n.formAgreeRequired,
              builder: (field) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  CheckboxListTile(
                    value: field.value ?? false,
                    onChanged: (value) => field.didChange(value ?? false),
                    isError: field.hasError,
                    title: Text(l10n.formAgree),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                  ),
                  if (field.errorText case final String error) DemoFieldError(error, indent: 0),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                GlassButton(
                  key: const ValueKey('form-submit'),
                  label: l10n.formSubmit,
                  icon: Icons.fact_check_outlined,
                  onPressed: _submit,
                ),
                GlassButton(
                  key: const ValueKey('form-reset'),
                  label: l10n.formReset,
                  variant: GlassButtonVariant.quiet,
                  onPressed: _reset,
                ),
              ],
            ),
            if (_valid) ...[
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: GlassSuccessState(
                  key: const ValueKey('form-success'),
                  title: l10n.formSuccessTitle,
                  message: l10n.formSuccessBody,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
