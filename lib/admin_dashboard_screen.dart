import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'announcement_list_screen.dart';
import 'announcement_screen.dart';
import 'bulk_sms_screen.dart';
import 'core/navigation/app_page_route.dart';
import 'core/theme/app_theme.dart';
import 'l10n/generated/app_localizations.dart';
import 'member_list_screen.dart';
import 'register_screen.dart';
import 'services/backup_restore_service.dart';
import 'services/member_export_service.dart';
import 'widgets/app_drawer.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _exportService = MemberExportService();
  final _backupService = BackupRestoreService();
  bool _isExporting = false;
  bool _isBackingUp = false;
  bool _isRestoring = false;

  Future<void> _exportMembers(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);

    setState(() {
      _isExporting = true;
    });

    try {
      final result = await _exportService.exportMembersToExcel();

      if (!mounted) return;

      if (result.memberCount == 0) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.noMembersToExport)),
        );
        return;
      }

      await _exportService.shareExportedFile(result);

      if (!mounted) return;

      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.membersExported(result.memberCount)),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      messenger.showSnackBar(
        SnackBar(content: Text(l10n.exportFailed)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
        });
      }
    }
  }

  Future<void> _exportBackup(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);

    setState(() {
      _isBackingUp = true;
    });

    try {
      final result = await _backupService.exportBackup();

      if (!mounted) return;

      await _backupService.shareBackup(result);

      if (!mounted) return;

      messenger.showSnackBar(
        SnackBar(
          content: Text(
            "Backup ready: ${result.membersCount} members, ${result.announcementsCount} announcements",
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      messenger.showSnackBar(
        const SnackBar(content: Text("Failed to create backup")),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isBackingUp = false;
        });
      }
    }
  }

  Future<void> _restoreBackup(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Restore backup?"),
        content: const Text(
          "This will merge members, announcements, and users from the selected backup file.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text("Restore"),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _isRestoring = true;
    });

    try {
      final result = await _backupService.importBackupFromPicker();

      if (!mounted || result == null) return;

      messenger.showSnackBar(
        SnackBar(
          content: Text(
            "Restore complete: ${result.membersCount} members, ${result.announcementsCount} announcements, ${result.usersCount} users",
          ),
        ),
      );
    } on FormatException {
      if (!mounted) return;

      messenger.showSnackBar(
        const SnackBar(content: Text("Selected file is not a valid backup")),
      );
    } catch (_) {
      if (!mounted) return;

      messenger.showSnackBar(
        const SnackBar(content: Text("Failed to restore backup")),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isRestoring = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).extension<AppColors>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      drawer: const AppDrawer(isAdmin: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.secondary,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.24),
                  blurRadius: 24,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Admin Workspace",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  "Keep your community records, messages, and backups in one calm place.",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _CountCard(
                  title: l10n.totalMembers,
                  accentColor:
                      colors?.success ?? Theme.of(context).colorScheme.primary,
                  stream: FirebaseFirestore.instance.collection("members").snapshots(),
                  countFromSnapshot: (snapshot) => snapshot.size,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CountCard(
                  title: l10n.announcementsCount,
                  accentColor:
                      colors?.warning ?? Theme.of(context).colorScheme.secondary,
                  stream: FirebaseFirestore.instance
                      .collection("announcements")
                      .snapshots(),
                  countFromSnapshot: (snapshot) => snapshot.size,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.08,
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            children: [
              _QuickActionCard(
                title: l10n.memberList,
                subtitle: "Browse all members",
                icon: Icons.groups_rounded,
                color: const Color(0xFF0F766E),
                onTap: () => AppPageRoute.push(
                  context,
                  const MemberListScreen(isAdmin: true),
                ),
              ),
              _QuickActionCard(
                title: l10n.register,
                subtitle: "Add new record",
                icon: Icons.person_add_alt_1_rounded,
                color: const Color(0xFF2563EB),
                onTap: () => AppPageRoute.push(
                  context,
                  const RegisterScreen(isAdmin: true),
                ),
              ),
              _QuickActionCard(
                title: l10n.bulkSms,
                subtitle: "Reach many members",
                icon: Icons.sms_rounded,
                color: const Color(0xFFEA580C),
                onTap: () => AppPageRoute.push(
                  context,
                  const BulkSmsScreen(),
                ),
              ),
              _QuickActionCard(
                title: l10n.announcement,
                subtitle: "Share updates",
                icon: Icons.campaign_rounded,
                color: const Color(0xFF7C3AED),
                onTap: () => AppPageRoute.push(
                  context,
                  const AnnouncementListScreen(isAdmin: true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _SectionCard(
            title: "Operations",
            child: Column(
              children: [
                _ActionTile(
                  icon: Icons.send_rounded,
                  title: l10n.sendAnnouncement,
                  onTap: () => AppPageRoute.push(
                    context,
                    const AnnouncementScreen(),
                  ),
                ),
                const SizedBox(height: 12),
                _ActionTile(
                  icon: Icons.table_chart_rounded,
                  title: _isExporting ? l10n.exportingExcel : l10n.exportExcel,
                  onTap: _isExporting ? null : () => _exportMembers(context),
                ),
                const SizedBox(height: 12),
                _ActionTile(
                  icon: Icons.backup_rounded,
                  title: _isBackingUp ? "Creating Backup..." : "Export Backup JSON",
                  onTap: _isBackingUp ? null : () => _exportBackup(context),
                ),
                const SizedBox(height: 12),
                _ActionTile(
                  icon: Icons.restore_page_rounded,
                  title: _isRestoring ? "Restoring Backup..." : "Restore Backup JSON",
                  onTap: _isRestoring ? null : () => _restoreBackup(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onTap;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.lightImpact();
                onTap?.call();
              },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: Theme.of(context).colorScheme.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              Icon(
                onTap == null ? Icons.hourglass_top : Icons.chevron_right_rounded,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountCard extends StatelessWidget {
  final String title;
  final Color accentColor;
  final Stream<QuerySnapshot<Map<String, dynamic>>> stream;
  final int Function(QuerySnapshot<Map<String, dynamic>> snapshot)
      countFromSnapshot;

  const _CountCard({
    required this.title,
    required this.accentColor,
    required this.stream,
    required this.countFromSnapshot,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: stream,
          builder: (context, snapshot) {
            final count = snapshot.hasData ? countFromSnapshot(snapshot.data!) : null;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(Icons.insights_rounded, color: accentColor),
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.color
                        ?.withValues(alpha: 0.72),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  count == null ? "—" : "$count",
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(26),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withValues(alpha: 0.15), color.withValues(alpha: 0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: color.withValues(alpha: 0.14)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, color: color),
            ),
            const Spacer(),
            Text(
              title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.68),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}
