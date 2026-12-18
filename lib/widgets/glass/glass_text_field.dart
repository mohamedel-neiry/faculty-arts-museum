import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';

/// A form field with its label above the input (DESIGN_SYSTEM.md §7.17),
/// for use inside a [Form] with validators.
///
/// The label and the field are merged into one accessible element, so
/// screen readers announce "Name, text field" rather than two items.
class GlassTextFormField extends StatelessWidget {
  const GlassTextFormField({
    super.key,
    required this.label,
    this.controller,
    this.hintText,
    this.helperText,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.obscureText = false,
    this.onFieldSubmitted,
    this.prefixIcon,
    this.textDirection,
    this.maxLines = 1,
  });

  final String label;
  final TextEditingController? controller;
  final String? hintText;
  final String? helperText;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final bool obscureText;
  final ValueChanged<String>? onFieldSubmitted;
  final IconData? prefixIcon;

  /// Force a direction, e.g. left-to-right for e-mail addresses in Arabic pages.
  final TextDirection? textDirection;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: theme.textTheme.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: controller,
            validator: validator,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            autofillHints: autofillHints,
            obscureText: obscureText,
            onFieldSubmitted: onFieldSubmitted,
            textDirection: textDirection,
            maxLines: maxLines,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            style: theme.textTheme.bodyLarge,
            decoration: InputDecoration(
              hintText: hintText,
              helperText: helperText,
              helperMaxLines: 2,
              errorMaxLines: 2,
              prefixIcon: prefixIcon == null ? null : Icon(prefixIcon, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}
