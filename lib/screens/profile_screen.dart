import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/app_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_text.dart';
import '../widgets/app_card.dart';
import '../widgets/app_icon_button.dart';
import '../widgets/buttons.dart';
import '../widgets/list_row.dart';
import '../widgets/page_scaffold.dart';
import '../widgets/section_header.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _demo(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    const chevron = Icon(AppIcons.chevronRight, color: AppColors.muted);

    return PageScaffold(
      topBar: AppTopBar(
        title: const BrandTitle('My ', 'Profile'),
        trailing: AppIconButton(
          icon: AppIcons.settings,
          tooltip: 'Settings',
          onTap: () => context.push(AppRoutes.settings),
        ),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: AppColors.soft,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: const Icon(AppIcons.user, size: 32, color: AppColors.primary),
              ),
              const SizedBox(height: 12),
              Text('Your Name', style: AppText.h1.copyWith(fontSize: 23)),
              const SizedBox(height: 7),
              const Text('Manage your personal information', style: AppText.sub),
            ],
          ),
        ),
        SectionHeader(
          'Personal information',
          actionLabel: 'Edit',
          onAction: () => _demo(context, 'Edit profile – connect to your logic'),
        ),
        AppCard(
          child: Column(
            children: rowsWithoutLastDivider(const [
              ListRow(
                icon: AppIcons.user,
                title: 'Full name',
                subtitle: 'Your Name',
              ),
              ListRow(
                icon: AppIcons.mail,
                title: 'Email address',
                subtitle: 'you@example.com',
              ),
              ListRow(
                icon: AppIcons.smartphone,
                title: 'Phone number',
                subtitle: 'Add phone number',
              ),
            ]),
          ),
        ),
        const SectionHeader('Preferences'),
        AppCard(
          child: Column(
            children: rowsWithoutLastDivider([
              ListRow(
                icon: AppIcons.settings,
                title: 'Settings',
                subtitle: 'Notifications and app preferences',
                trailing: chevron,
                onTap: () => context.push(AppRoutes.settings),
              ),
              const ListRow(
                icon: AppIcons.help,
                title: 'Help & support',
                subtitle: 'Get help using MedTime',
                trailing: chevron,
              ),
              const ListRow(
                icon: AppIcons.info,
                title: 'About MedTime',
                subtitle: 'Version 1.0.0',
                trailing: chevron,
              ),
            ]),
          ),
        ),
        SecondaryButton(
          label: 'Log out',
          onPressed: () => _demo(context, 'Log out – connect to your auth logic'),
        ),
      ],
    );
  }
}
