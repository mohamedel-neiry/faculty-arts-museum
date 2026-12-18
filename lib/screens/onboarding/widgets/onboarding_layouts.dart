import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../theme/app_motion.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/glass_theme.dart';
import '../../../widgets/glass/glass_container.dart';
import '../../../widgets/motion/entrance.dart';
import '../../../widgets/motion/parallax.dart';
import 'onboarding_controls.dart';
import 'onboarding_illustration.dart';
import 'onboarding_page_indicator.dart';
import 'onboarding_step.dart';
import 'onboarding_step_text.dart';

/// Everything the layouts need from the onboarding screen's state.
@immutable
class OnboardingLayoutData {
  const OnboardingLayoutData({
    required this.step,
    required this.forward,
    required this.windowClass,
    required this.onStepChanged,
    required this.onBack,
    required this.onContinue,
    required this.backFocusNode,
    required this.continueFocusNode,
  });

  final OnboardingStep step;

  /// Whether the last change moved towards the end (drives slide direction).
  final bool forward;
  final WindowClass windowClass;

  /// Called when the visitor swipes to another page.
  final ValueChanged<OnboardingStep> onStepChanged;
  final VoidCallback onBack;
  final VoidCallback onContinue;
  final FocusNode backFocusNode;
  final FocusNode continueFocusNode;

  Widget controls({required bool expand}) => OnboardingControls(
        step: step,
        expand: expand,
        onBack: onBack,
        onContinue: onContinue,
        backFocusNode: backFocusNode,
        continueFocusNode: continueFocusNode,
      );

  Widget indicator() => OnboardingPageIndicator(current: step.index, count: OnboardingStep.values.length);
}

// ---------------------------------------------------------------------------
// Phones and tablets
// ---------------------------------------------------------------------------

/// Phones and tablets: a swipeable [PageView] (it follows the reading
/// direction, so the next page is on the left in Arabic) with the
/// illustration above the text; indicator and buttons stay fixed below.
class CompactOnboardingLayout extends StatelessWidget {
  const CompactOnboardingLayout({super.key, required this.data});

  final OnboardingLayoutData data;

  @override
  Widget build(BuildContext context) {
    final double padding = AppSpacing.pagePadding(data.windowClass);
    return Column(
      children: [
        Expanded(
          child: OnboardingPager(
            page: data.step.index,
            count: OnboardingStep.values.length,
            onPageChanged: (index) => data.onStepChanged(OnboardingStep.at(index)),
            itemBuilder: (context, index) => _CompactPage(
              step: OnboardingStep.at(index),
              windowClass: data.windowClass,
            ),
          ),
        ),
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(padding, AppSpacing.md, padding, AppSpacing.lg),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppBreakpoints.readableWidth),
              child: Entrance(
                index: 3,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(alignment: AlignmentDirectional.centerStart, child: data.indicator()),
                    const SizedBox(height: AppSpacing.lg),
                    data.controls(expand: true),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CompactPage extends StatelessWidget {
  const _CompactPage({required this.step, required this.windowClass});

  final OnboardingStep step;
  final WindowClass windowClass;

  /// The text never takes more than this share of the page; longer text
  /// (large text sizes, small phones) scrolls inside it.
  static const double _maxTextShare = 0.6;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding(windowClass)),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppBreakpoints.readableWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    child: OnboardingIllustration(step: step),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: constraints.maxHeight * _maxTextShare),
                  child: SingleChildScrollView(
                    primary: false,
                    child: Entrance(
                      index: 1,
                      child: OnboardingStepText(step: step, windowClass: windowClass),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A [PageView] that follows [page] (animating, or jumping when motion is
/// reduced) and reports swipes through [onPageChanged]. Owns its controller.
class OnboardingPager extends StatefulWidget {
  const OnboardingPager({
    super.key,
    required this.page,
    required this.count,
    required this.onPageChanged,
    required this.itemBuilder,
  });

  final int page;
  final int count;
  final ValueChanged<int> onPageChanged;
  final IndexedWidgetBuilder itemBuilder;

  @override
  State<OnboardingPager> createState() => _OnboardingPagerState();
}

class _OnboardingPagerState extends State<OnboardingPager> {
  late final PageController _controller;

  /// The page the view is showing or moving to.
  late int _target;

  /// True while the view moves because [OnboardingPager.page] changed;
  /// the pages passed on the way are not reported back.
  bool _programmatic = false;

  /// Counts programmatic moves. A move that interrupts another one finishes
  /// the earlier animation early; only the latest move may clear
  /// [_programmatic], or the pages it passes would be reported as swipes.
  int _moves = 0;

  @override
  void initState() {
    super.initState();
    // Eager on purpose: a lazy initialiser would first run in
    // didUpdateWidget, after the page has already changed.
    _target = widget.page;
    _controller = PageController(initialPage: widget.page);
  }

  @override
  void didUpdateWidget(OnboardingPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.page == _target) return;
    _target = widget.page;
    if (!_controller.hasClients) return;
    if (AppMotion.reduced(context)) {
      _moves++;
      _programmatic = true;
      _controller.jumpToPage(_target);
      _programmatic = false;
    } else {
      unawaited(_animateTo(_target));
    }
  }

  Future<void> _animateTo(int page) async {
    final int move = ++_moves;
    _programmatic = true;
    try {
      await _controller.animateToPage(page, duration: AppMotion.emphasis, curve: AppMotion.standard);
    } finally {
      if (move == _moves) _programmatic = false;
    }
  }

  void _onPageChanged(int page) {
    if (_programmatic) return;
    _target = page;
    widget.onPageChanged(page);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: _controller,
      itemCount: widget.count,
      onPageChanged: _onPageChanged,
      itemBuilder: widget.itemBuilder,
    );
  }
}

// ---------------------------------------------------------------------------
// Laptops and desktops
// ---------------------------------------------------------------------------

/// Laptops and desktops: the text column at the reading start, the
/// illustration in a large glass frame at the reading end. Steps change with
/// a fade and a slight slide in the reading direction (a fade only when
/// motion is reduced).
class WideOnboardingLayout extends StatelessWidget {
  const WideOnboardingLayout({super.key, required this.data});

  final OnboardingLayoutData data;

  @override
  Widget build(BuildContext context) {
    final double gap = data.windowClass == WindowClass.desktop ? AppSpacing.section : AppSpacing.xxl;
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: AppSpacing.md, bottom: AppSpacing.xxl),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 5, child: _WideTextColumn(data: data)),
          SizedBox(width: gap),
          Expanded(flex: 6, child: Entrance(child: _IllustrationFrame(data: data))),
        ],
      ),
    );
  }
}

class _WideTextColumn extends StatelessWidget {
  const _WideTextColumn({required this.data});

  final OnboardingLayoutData data;

  /// Room around the content so focus rings are not clipped by the scroll view.
  static const double _ringRoom = AppSpacing.sm;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.all(_ringRoom),
        child: ConstrainedBox(
          // Never negative: very short windows leave less than the ring room.
          constraints: BoxConstraints(minHeight: math.max(0, constraints.maxHeight - _ringRoom * 2)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Entrance(index: 1, child: _SwitchingText(data: data)),
              const SizedBox(height: AppSpacing.xl),
              Entrance(index: 2, child: data.indicator()),
              const SizedBox(height: AppSpacing.xl),
              Entrance(index: 3, child: data.controls(expand: false)),
            ],
          ),
        ),
      ),
    );
  }
}

/// The current step's text, cross-fading and sliding between steps.
class _SwitchingText extends StatelessWidget {
  const _SwitchingText({required this.data});

  final OnboardingLayoutData data;

  /// Fraction of its width the text travels while it changes.
  static const double _slide = 0.05;

  @override
  Widget build(BuildContext context) {
    final bool reduced = AppMotion.reduced(context);
    final TextDirection direction = Directionality.of(context);
    final Duration duration = reduced ? AppMotion.reducedFade : AppMotion.medium;
    final Key currentKey = ValueKey<OnboardingStep>(data.step);

    Widget transition(Widget child, Animation<double> animation) {
      if (reduced) return FadeTransition(opacity: animation, child: child);
      // New text comes from the side it is moving towards and the old text
      // leaves the other way. SlideTransition mirrors the offset in RTL.
      final bool incoming = child.key == currentKey;
      final double towardsEnd = data.forward ? 1 : -1;
      final Offset from = Offset(_slide * towardsEnd * (incoming ? 1 : -1), 0);
      return FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(begin: from, end: Offset.zero).animate(animation),
          textDirection: direction,
          child: child,
        ),
      );
    }

    return Stack(
      alignment: AlignmentDirectional.topStart,
      children: [
        // Invisible copies of every step reserve the tallest text, so the
        // indicator and buttons below never jump between steps.
        for (final OnboardingStep step in OnboardingStep.values)
          Visibility(
            visible: false,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: OnboardingStepText(step: step, windowClass: data.windowClass),
          ),
        AnimatedSwitcher(
          duration: duration,
          switchInCurve: AppMotion.emphasizedDecelerate,
          switchOutCurve: AppMotion.emphasizedAccelerate,
          transitionBuilder: transition,
          layoutBuilder: (current, previous) => Stack(
            alignment: AlignmentDirectional.topStart,
            children: [...previous, ?current],
          ),
          child: OnboardingStepText(key: currentKey, step: data.step, windowClass: data.windowClass),
        ),
      ],
    );
  }
}

class _IllustrationFrame extends StatelessWidget {
  const _IllustrationFrame({required this.data});

  final OnboardingLayoutData data;

  static const double _maxHeight = 680;
  static const double _aspectRatio = 0.96;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: _maxHeight),
        child: AspectRatio(
          aspectRatio: _aspectRatio,
          child: GlassContainer(
            level: GlassLevel.regular,
            borderRadius: BorderRadius.circular(AppRadii.xl),
            child: PointerParallax(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: AnimatedSwitcher(
                  duration: AppMotion.resolve(context, AppMotion.medium),
                  layoutBuilder: (current, previous) => Stack(
                    fit: StackFit.expand,
                    children: [...previous, ?current],
                  ),
                  child: KeyedSubtree(
                    key: ValueKey<OnboardingStep>(data.step),
                    child: OnboardingIllustration(step: data.step),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
