import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_tokens.dart';

/// Shows [message] in a snack bar. A newer message replaces the one on
/// screen, so quick presses on several specimens do not queue up.
void showDemoSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..removeCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// The validation message under a custom form field (dropdown, checkbox),
/// styled like the error text of the theme's text fields.
class DemoFieldError extends StatelessWidget {
  const DemoFieldError(this.message, {super.key, this.indent = AppSpacing.md});

  final String message;

  /// Distance from the start edge, to line up with the field's own text.
  final double indent;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: EdgeInsetsDirectional.only(start: indent, top: AppSpacing.xs),
      child: Semantics(
        liveRegion: true,
        child: Text(
          message,
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
        ),
      ),
    );
  }
}
