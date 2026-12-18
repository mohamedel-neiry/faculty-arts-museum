import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../theme/app_motion.dart';
import '../../../widgets/common/section_card.dart';
import '../widgets/ds_page.dart';
import '../widgets/motion_demos/hover_demo.dart';
import '../widgets/motion_demos/motion_status_panel.dart';
import '../widgets/motion_demos/motion_token_samples.dart';
import '../widgets/motion_demos/parallax_demo.dart';
import '../widgets/motion_demos/reveal_demo.dart';
import '../widgets/motion_demos/staggered_entrance_demo.dart';

/// "03 Motion": the motion tokens and techniques of the design system, each
/// as a live sample that follows the reduced-motion setting.
class MotionSection extends StatelessWidget {
  const MotionSection({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return DsPage(
      index: '03',
      eyebrow: l10n.dsMotionEyebrow,
      title: l10n.dsMotionTitle,
      intro: l10n.dsMotionIntro,
      children: [
        SectionCard(title: l10n.motionStatusTitle, child: const MotionStatusPanel()),
        SectionCard(
          title: l10n.motionTokensTitle,
          subtitle: l10n.motionTokensNote,
          child: const MotionTokenSamples(),
        ),
        SectionCard(
          title: l10n.motionEntranceTitle,
          subtitle: l10n.motionEntranceNote(
            AppMotion.staggerStep.inMilliseconds,
            AppMotion.staggerMax.inMilliseconds,
          ),
          child: const StaggeredEntranceDemo(),
        ),
        SectionCard(title: l10n.motionParallaxTitle, child: const ParallaxDemo()),
        SectionCard(title: l10n.motionHoverTitle, subtitle: l10n.motionHoverNote, child: const HoverDemo()),
        SectionCard(title: l10n.motionRevealTitle, subtitle: l10n.motionRevealNote, child: const RevealDemo()),
      ],
    );
  }
}
