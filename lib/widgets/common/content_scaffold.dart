import 'package:material_ui/material_ui.dart';

import '../glass/glass_scaffold.dart';

/// A page with a glass app bar and a centred, width-limited, scrollable
/// column of content (built on [GlassScaffold] and [GlassPageList]).
class ContentScaffold extends StatelessWidget {
  const ContentScaffold({
    super.key,
    required this.title,
    required this.children,
    this.actions = const [],
  });

  final String title;
  final List<Widget> children;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      title: Text(title),
      actions: actions,
      body: GlassPageList(children: children),
    );
  }
}
