import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_text.dart';
import 'app_icon_button.dart';

/// Common page frame: sticky top bar + scrolling `.content` + optional
/// floating action button pinned above the bottom navigation.
class PageScaffold extends StatelessWidget {
  const PageScaffold({
    super.key,
    required this.topBar,
    required this.children,
    this.floating,
  });

  final Widget topBar;
  final List<Widget> children;
  final Widget? floating;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              children: [
                topBar,
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      8,
                      20,
                      floating == null ? 24 : 90,
                    ),
                    children: children,
                  ),
                ),
              ],
            ),
            if (floating != null)
              Positioned(left: 20, right: 20, bottom: 15, child: floating!),
          ],
        ),
      ),
    );
  }
}

/// `.topbar` – 64px high, horizontal padding 20.
class AppTopBar extends StatelessWidget {
  const AppTopBar({super.key, this.leading, required this.title, this.trailing});

  final Widget? leading;
  final Widget title;
  final Widget? trailing;

  /// Top bar with a back chevron, centered title and an empty right slot.
  factory AppTopBar.back({
    Key? key,
    required BuildContext context,
    required String title,
    required VoidCallback onBack,
    Widget? trailing,
  }) {
    return AppTopBar(
      key: key,
      leading: AppIconButton(icon: AppIcons.chevronLeft, onTap: onBack),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: AppColors.text,
        ),
      ),
      trailing: trailing ?? const SizedBox(width: 42),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (leading != null) leading!,
            title,
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

/// `.brand` – "Med" + highlighted "Time".
class BrandTitle extends StatelessWidget {
  const BrandTitle(this.first, this.second, {super.key});

  final String first;
  final String second;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: AppText.brand,
        children: [
          TextSpan(text: first),
          TextSpan(
            text: second,
            style: const TextStyle(color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}
