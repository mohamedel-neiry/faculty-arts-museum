import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';
import '../glass/glass_card.dart';
import '../glass/glass_section_header.dart';

/// A titled glass card that groups related content.
///
/// Phase 1 used a plain Material card here; Phase 2 keeps the API and draws
/// it as a [GlassCard] with a [GlassSectionHeader].
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.title,
    this.subtitle,
    this.eyebrow,
    this.trailing,
    required this.child,
  });

  final String title;
  final String? subtitle;
  final String? eyebrow;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: EdgeInsets.all(WindowClass.of(context).isMobile ? AppSpacing.md : AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassSectionHeader(title: title, eyebrow: eyebrow, subtitle: subtitle, trailing: trailing),
          const SizedBox(height: AppSpacing.lg),
          child,
        ],
      ),
    );
  }
}
