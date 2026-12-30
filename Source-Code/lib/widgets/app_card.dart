import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = AppSpacing.cardPadding,
    this.onTap,
    this.color,
    this.radius,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    final shape = radius == null
        ? null
        : RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius!));

    return Card(
      margin: EdgeInsets.zero,
      color: color,
      elevation: 0,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
  }
}
