import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../localization/generated/app_localizations.dart';
import '../../../../theme/app_motion.dart';
import '../../../../theme/app_tokens.dart';
import '../../../../theme/glass_theme.dart';
import '../../../../theme/museum_colors.dart';
import '../../../../widgets/glass/glass_button.dart';
import '../../../../widgets/glass/glass_container.dart';
import '../../../../widgets/glass/glass_loading_indicator.dart';
import '../../../../widgets/glass/glass_skeleton.dart';
import '../../../../widgets/glass/glass_states.dart';
import '../ds_page.dart';
import 'component_layout.dart';

/// Loading, skeleton, empty, error and success states. The error state's
/// retry really goes through a short loading phase and recovers.
class StatesDemo extends StatelessWidget {
  const StatesDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DsGrid(
          minChildWidth: 400,
          children: [
            _StateTile(
              label: l10n.stateLoading,
              child: const Center(child: GlassLoadingIndicator(size: 32)),
            ),
            _StateTile(
              label: l10n.stateSkeleton,
              child: Semantics(
                label: l10n.loadingLabel,
                child: const GlassSkeletonGroup(child: _SkeletonRow()),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        ComponentGrid(
          maxColumns: 3,
          minChildWidth: 170,
          children: [
            _StateTile(
              child: GlassEmptyState(
                key: const ValueKey('state-empty'),
                title: l10n.stateEmptyTitle,
                message: l10n.stateEmptyBody,
              ),
            ),
            const _StateTile(child: RecoveringErrorDemo()),
            _StateTile(
              child: GlassSuccessState(
                key: const ValueKey('state-success-static'),
                title: l10n.stateSuccessTitle,
                message: l10n.stateSuccessBody,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// A placeholder list row: an avatar and two lines of text.
class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        GlassSkeleton.circle(size: 44),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              GlassSkeleton(height: 14),
              SizedBox(height: AppSpacing.sm),
              FractionallySizedBox(
                widthFactor: 0.6,
                alignment: AlignmentDirectional.centerStart,
                child: GlassSkeleton(height: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One specimen in a quiet glass tile, with an optional caption.
class _StateTile extends StatelessWidget {
  const _StateTile({required this.child, this.label});

  final Widget child;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final String? caption = label;
    return GlassContainer(
      level: GlassLevel.subtle,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (caption != null) DsLabel(caption),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: child,
          ),
        ],
      ),
    );
  }
}

enum _ErrorDemoPhase { failed, retrying, recovered }

/// A [GlassErrorState] whose retry shows loading for about a second and
/// then a [GlassSuccessState]. "Replay" returns to the error.
class RecoveringErrorDemo extends StatefulWidget {
  const RecoveringErrorDemo({super.key});

  /// How long the simulated retry takes.
  static const Duration retryDuration = Duration(seconds: 1);

  @override
  State<RecoveringErrorDemo> createState() => _RecoveringErrorDemoState();
}

class _RecoveringErrorDemoState extends State<RecoveringErrorDemo> {
  _ErrorDemoPhase _phase = _ErrorDemoPhase.failed;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _retry() {
    _timer?.cancel();
    setState(() => _phase = _ErrorDemoPhase.retrying);
    _timer = Timer(RecoveringErrorDemo.retryDuration, () {
      if (mounted) setState(() => _phase = _ErrorDemoPhase.recovered);
    });
  }

  void _replay() {
    _timer?.cancel();
    setState(() => _phase = _ErrorDemoPhase.failed);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    return AnimatedSwitcher(
      duration: AppMotion.resolve(context, AppMotion.medium),
      child: switch (_phase) {
        _ErrorDemoPhase.failed => GlassErrorState(
            key: const ValueKey('state-error'),
            title: l10n.stateErrorTitle,
            message: l10n.stateErrorBody,
            onRetry: _retry,
          ),
        _ErrorDemoPhase.retrying => Semantics(
            key: const ValueKey('state-retrying'),
            liveRegion: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const GlassLoadingIndicator(size: 32),
                const SizedBox(height: AppSpacing.md),
                ExcludeSemantics(
                  child: Text(
                    l10n.loadingLabel,
                    style: text.bodyMedium?.copyWith(color: MuseumColors.of(context).mutedText),
                  ),
                ),
              ],
            ),
          ),
        _ErrorDemoPhase.recovered => GlassSuccessState(
            key: const ValueKey('state-recovered'),
            title: l10n.stateSuccessTitle,
            message: l10n.stateSuccessBody,
            action: GlassButton(
              key: const ValueKey('state-replay'),
              label: l10n.replay,
              icon: Icons.replay,
              variant: GlassButtonVariant.quiet,
              onPressed: _replay,
            ),
          ),
      },
    );
  }
}
