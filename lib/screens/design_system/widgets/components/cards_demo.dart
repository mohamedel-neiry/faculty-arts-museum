import 'package:material_ui/material_ui.dart';

import '../../../../localization/generated/app_localizations.dart';
import '../../../../theme/app_tokens.dart';
import '../../../../theme/glass_theme.dart';
import '../../../../theme/museum_colors.dart';
import '../../../../widgets/glass/glass_card.dart';
import '../ds_page.dart';
import 'demo_feedback.dart';

/// An interactive [GlassCard] (lifts on hover and focus, reports the press)
/// next to a static one.
class CardsDemo extends StatelessWidget {
  const CardsDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return DsGrid(
      minChildWidth: 240,
      children: [
        GlassCard(
          key: const ValueKey('card-interactive'),
          level: GlassLevel.subtle,
          onTap: () => showDemoSnackBar(context, l10n.actionTriggered(l10n.cardInteractiveTitle)),
          child: _CardContent(
            icon: Icons.touch_app_outlined,
            title: l10n.cardInteractiveTitle,
            body: l10n.cardInteractiveBody,
          ),
        ),
        GlassCard(
          key: const ValueKey('card-static'),
          level: GlassLevel.subtle,
          child: _CardContent(
            icon: Icons.layers_outlined,
            title: l10n.cardStaticTitle,
            body: l10n.cardStaticBody,
          ),
        ),
      ],
    );
  }
}

class _CardContent extends StatelessWidget {
  const _CardContent({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final MuseumColors colors = MuseumColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: Icon(icon, size: 24, color: colors.accentGold)),
        const SizedBox(height: AppSpacing.smd),
        Text(title, style: text.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        Text(body, style: text.bodyMedium?.copyWith(color: colors.mutedText)),
      ],
    );
  }
}
