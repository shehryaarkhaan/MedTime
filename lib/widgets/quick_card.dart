import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// `.quick` tile. Provide either [icon] (Home) or [overline] (Details).
class QuickCard extends StatelessWidget {
  const QuickCard({
    super.key,
    this.icon,
    this.overline,
    required this.value,
    required this.caption,
  });

  final IconData? icon;
  final String? overline;
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 21, color: AppColors.text),
            const SizedBox(height: 9),
          ],
          if (overline != null)
            Text(
              overline!,
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          Text(
            caption,
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

/// `.quick-grid` – two equal columns with a 10px gap.
class QuickGrid extends StatelessWidget {
  const QuickGrid({super.key, required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: left),
          const SizedBox(width: 10),
          Expanded(child: right),
        ],
      ),
    );
  }
}
