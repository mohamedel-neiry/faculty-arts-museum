import 'package:material_ui/material_ui.dart';

/// The operating system's own "reduce motion" preference, as opposed to
/// [MediaQueryData.disableAnimations] below the app shell, which also folds in
/// the visitor's in-app setting (see `MuseumAppShell`).
///
/// The display options use it to lock the in-app toggle while the system
/// already reduces motion. It follows the system setting live, because the
/// shell reads it from [MediaQuery], which updates when the accessibility
/// features change.
class SystemReducedMotion extends InheritedWidget {
  const SystemReducedMotion({super.key, required this.reduces, required super.child});

  final bool reduces;

  /// The system preference. Outside the app shell (a widget test, for
  /// example) nothing has been folded in, so [MediaQuery] is the system value.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SystemReducedMotion>()?.reduces ??
      MediaQuery.maybeDisableAnimationsOf(context) ??
      false;

  @override
  bool updateShouldNotify(SystemReducedMotion oldWidget) => reduces != oldWidget.reduces;
}
