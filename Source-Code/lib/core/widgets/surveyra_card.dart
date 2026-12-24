import 'package:material_ui/material_ui.dart';

class SurveyraCard extends StatelessWidget {
  const SurveyraCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final cardChild = padding == null
        ? child
        : Padding(padding: padding!, child: child);
    final card = Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: onTap == null
          ? cardChild
          : InkWell(onTap: onTap, child: cardChild),
    );

    if (semanticLabel == null) return card;
    return Semantics(label: semanticLabel, child: card);
  }
}
