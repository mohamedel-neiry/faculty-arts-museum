import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers/onboarding_provider.dart';
import '../../routing/app_routes.dart';
import '../../theme/app_tokens.dart';
import 'widgets/onboarding_layouts.dart';
import 'widgets/onboarding_step.dart';
import 'widgets/onboarding_top_bar.dart';

/// The first-visit introduction (`/welcome`): three short steps, then the
/// museum's start page.
///
/// * Phones and tablets swipe between pages; laptops and desktops show a
///   split layout whose text changes in place.
/// * Keyboard: the arrow keys move in the reading direction (in Arabic the
///   left arrow goes forward), Enter continues, Escape skips.
/// * Finishing or skipping stores the completion (the splash then goes
///   straight to the start page on later visits).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> with TickerProviderStateMixin {
  final FocusNode _focusNode = FocusNode(debugLabel: 'OnboardingScreen', skipTraversal: true);
  final FocusNode _backFocus = FocusNode(debugLabel: 'OnboardingScreen.back');
  final FocusNode _continueFocus = FocusNode(debugLabel: 'OnboardingScreen.continue');

  OnboardingStep _step = OnboardingStep.heritage;
  bool _forward = true;
  bool _leaving = false;

  @override
  void dispose() {
    _focusNode.dispose();
    _backFocus.dispose();
    _continueFocus.dispose();
    super.dispose();
  }

  void _goTo(OnboardingStep step) {
    if (step == _step || _leaving) return;
    final bool backHadFocus = _backFocus.hasPrimaryFocus;
    setState(() {
      _forward = step.index > _step.index;
      _step = step;
    });
    // A focused control may have left the tree (Back on the first step, Skip
    // on the last): keep keyboard use working.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _focusNode.hasFocus) return;
      (backHadFocus ? _continueFocus : _focusNode).requestFocus();
    });
  }

  void _next() {
    if (_step.isLast) {
      unawaited(_finish());
    } else {
      _goTo(OnboardingStep.at(_step.index + 1));
    }
  }

  void _previous() => _goTo(OnboardingStep.at(_step.index - 1));

  /// Finish or skip: remember it, then open the start page.
  Future<void> _finish() async {
    if (_leaving) return;
    // Not shown in the UI (completion is instant); it only ignores repeats.
    _leaving = true;
    try {
      await ref.read(onboardingProvider.notifier).complete();
    } on Object catch (error, stack) {
      // Storage failed: the introduction may show again on the next visit.
      // Report it (it must not surface as an unhandled async error).
      FlutterError.reportError(FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'onboarding',
        context: ErrorDescription('while saving that the introduction was completed'),
      ));
    } finally {
      // Even if storage fails, the visitor is not kept on this screen. The
      // start page replaces the introduction's browser history entry, so the
      // browser's Back button never returns to the finished introduction.
      if (mounted) Router.neglect(context, () => context.goNamed(AppRoute.home.name));
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowRight || key == LogicalKeyboardKey.arrowLeft) {
      final bool rtl = Directionality.of(context) == TextDirection.rtl;
      final bool towardsEnd = (key == LogicalKeyboardKey.arrowRight) != rtl;
      if (towardsEnd) {
        _goTo(OnboardingStep.at(_step.index + 1));
      } else {
        _previous();
      }
      return KeyEventResult.handled;
    }
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.escape) {
      unawaited(_finish());
      return KeyEventResult.handled;
    }
    // Enter on a focused button activates that button instead.
    if ((key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.numpadEnter) && node.hasPrimaryFocus) {
      _next();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final WindowClass windowClass = WindowClass.of(context);
    final double padding = AppSpacing.pagePadding(windowClass);
    final OnboardingLayoutData data = OnboardingLayoutData(
      step: _step,
      forward: _forward,
      windowClass: windowClass,
      onStepChanged: _goTo,
      onBack: _previous,
      onContinue: _next,
      backFocusNode: _backFocus,
      continueFocusNode: _continueFocus,
    );
    final Widget topBar = OnboardingTopBar(
      showTitle: windowClass != WindowClass.mobile,
      showSkip: !_step.isLast,
      onSkip: () => unawaited(_finish()),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Focus(
        focusNode: _focusNode,
        autofocus: true,
        onKeyEvent: _onKey,
        child: SafeArea(
          child: windowClass.isWide
              ? Padding(
                  padding: EdgeInsets.symmetric(horizontal: padding),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: AppBreakpoints.maxContentWidth),
                      child: Column(
                        children: [
                          topBar,
                          Expanded(child: WideOnboardingLayout(data: data)),
                        ],
                      ),
                    ),
                  ),
                )
              : Column(
                  children: [
                    Padding(padding: EdgeInsets.symmetric(horizontal: padding), child: topBar),
                    Expanded(child: CompactOnboardingLayout(data: data)),
                  ],
                ),
        ),
      ),
    );
  }
}
