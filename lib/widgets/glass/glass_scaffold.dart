import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';
import 'glass_app_bar.dart';
import 'glass_navigation.dart';

/// Page scaffold with adaptive navigation (DESIGN_SYSTEM.md §8):
///
/// | Window | Navigation |
/// |---|---|
/// | mobile (< 600) | floating glass bar at the bottom |
/// | tablet (600–1023) | compact glass rail on the start side |
/// | laptop / desktop (≥ 1024) | extended glass rail with labels |
///
/// The page itself is transparent: the gallery backdrop painted behind the
/// navigator shows through. The body extends behind the glass bars, so its
/// [MediaQuery] padding includes them; [GlassPageList] applies it.
class GlassScaffold extends StatelessWidget {
  const GlassScaffold({
    super.key,
    required this.body,
    this.title,
    this.actions = const [],
    this.leading,
    this.destinations = const [],
    this.selectedIndex = 0,
    this.onDestinationSelected,
    this.railHeader,
    this.railFooter,
  });

  final Widget body;
  final Widget? title;
  final List<Widget> actions;
  final Widget? leading;
  final List<GlassNavigationDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int>? onDestinationSelected;
  final Widget? railHeader;
  final Widget? railFooter;

  @override
  Widget build(BuildContext context) {
    final WindowClass window = WindowClass.of(context);
    final bool navigation = destinations.isNotEmpty && onDestinationSelected != null;
    final PreferredSizeWidget appBar = GlassAppBar(title: title, actions: actions, leading: leading);

    if (!navigation) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        appBar: appBar,
        body: body,
      );
    }

    if (window.isMobile) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        extendBody: true,
        appBar: appBar,
        body: body,
        bottomNavigationBar: GlassNavigationBar(
          destinations: destinations,
          selectedIndex: selectedIndex,
          onDestinationSelected: onDestinationSelected!,
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: appBar,
      body: Builder(
        builder: (context) {
          final EdgeInsets padding = MediaQuery.paddingOf(context);
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsetsDirectional.only(
                  start: AppSpacing.md,
                  top: padding.top + AppSpacing.md,
                  bottom: padding.bottom + AppSpacing.md,
                ),
                child: GlassNavigationRail(
                  destinations: destinations,
                  selectedIndex: selectedIndex,
                  onDestinationSelected: onDestinationSelected!,
                  extended: window.isWide,
                  header: window.isWide ? railHeader : null,
                  footer: window.isWide ? railFooter : null,
                ),
              ),
              Expanded(child: body),
            ],
          );
        },
      ),
    );
  }
}

/// Scrolling page content: centred, width-limited, padded for the window
/// class and for the glass bars around it.
///
/// Glass surfaces in the list share one backdrop capture ([BackdropGroup]),
/// which keeps many cards cheap to blur.
class GlassPageList extends StatelessWidget {
  const GlassPageList({
    super.key,
    required this.children,
    this.maxWidth = AppBreakpoints.maxContentWidth,
    this.spacing = AppSpacing.xl,
    this.controller,
  });

  final List<Widget> children;
  final double maxWidth;
  final double spacing;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final double horizontal = AppSpacing.pagePadding(WindowClass.of(context));
    return BackdropGroup(
      child: ListView.separated(
        controller: controller,
        padding: EdgeInsets.only(top: safe.top + AppSpacing.lg, bottom: safe.bottom + AppSpacing.xxl),
        itemCount: children.length,
        separatorBuilder: (context, index) => SizedBox(height: spacing),
        itemBuilder: (context, index) => Align(
          alignment: AlignmentDirectional.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontal),
              child: _KeepAlive(child: children[index]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Keeps a page item alive once built, so its entrance plays only once and
/// its state survives scrolling out of view.
class _KeepAlive extends StatefulWidget {
  const _KeepAlive({required this.child});

  final Widget child;

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
