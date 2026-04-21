import 'package:flutter/material.dart';

import '../admin_dashboard_screen.dart';
import '../announcement_list_screen.dart';
import '../announcement_screen.dart';
import '../bulk_sms_screen.dart';
import '../core/navigation/app_page_route.dart';
import '../l10n/generated/app_localizations.dart';
import '../login_screen.dart';
import '../main.dart';
import '../member_list_screen.dart';
import '../profile_screen.dart';
import '../register_screen.dart';
import '../services/session_service.dart';

class AppDrawer extends StatelessWidget {
  final bool isAdmin;

  const AppDrawer({super.key, required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [scheme.primary, scheme.secondary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(Icons.favorite, color: Colors.white),
                ),
                const Spacer(),
                Text(
                  l10n.appTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  "Member management made calm and clear.",
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          if (isAdmin)
            _DrawerTile(
              icon: Icons.dashboard_rounded,
              label: l10n.dashboard,
              onTap: () {
                AppPageRoute.replace(
                  context,
                  const AdminDashboardScreen(),
                );
              },
            ),
          if (isAdmin)
            _DrawerTile(
              icon: Icons.person_add_alt_1_rounded,
              label: l10n.register,
              onTap: () {
                AppPageRoute.replace(
                  context,
                  const RegisterScreen(isAdmin: true),
                );
              },
            ),
          _DrawerTile(
            icon: Icons.list_alt_rounded,
            label: l10n.memberList,
            onTap: () {
              AppPageRoute.replace(
                context,
                MemberListScreen(isAdmin: isAdmin),
              );
            },
          ),
          _DrawerTile(
            icon: Icons.campaign_rounded,
            label: l10n.announcement,
            onTap: () {
              AppPageRoute.replace(
                context,
                AnnouncementListScreen(isAdmin: isAdmin),
              );
            },
          ),
          if (isAdmin)
            _DrawerTile(
              icon: Icons.send_rounded,
              label: l10n.sendAnnouncement,
              onTap: () {
                AppPageRoute.replace(
                  context,
                  const AnnouncementScreen(),
                );
              },
            ),
          if (isAdmin)
            _DrawerTile(
              icon: Icons.sms_rounded,
              label: l10n.bulkSms,
              onTap: () {
                AppPageRoute.replace(
                  context,
                  const BulkSmsScreen(),
                );
              },
            ),
          _DrawerTile(
            icon: Icons.person_rounded,
            label: "My Profile",
            onTap: () {
              AppPageRoute.replace(
                context,
                const ProfileScreen(),
              );
            },
          ),
          _DrawerTile(
            icon: Icons.language_rounded,
            label: l10n.switchLanguage,
            subtitle: Localizations.localeOf(context).languageCode == "mr"
                ? l10n.marathi
                : l10n.english,
            onTap: () {
              showDialog(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: Text(l10n.selectLanguage),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        title: Text(l10n.english),
                        onTap: () {
                          MyApp.of(context).changeLanguage("en");
                          Navigator.pop(dialogContext);
                          Navigator.pop(context);
                        },
                      ),
                      ListTile(
                        title: Text(l10n.marathi),
                        onTap: () {
                          MyApp.of(context).changeLanguage("mr");
                          Navigator.pop(dialogContext);
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Divider(),
          ),
          _DrawerTile(
            icon: Icons.logout_rounded,
            label: l10n.logout,
            onTap: () async {
              await SessionService.clear();

              if (!context.mounted) return;

              AppPageRoute.replaceAll(
                context,
                const LoginScreen(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback onTap;

  const _DrawerTile({
    required this.icon,
    required this.label,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: Theme.of(context).colorScheme.primary),
      ),
      title: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}
