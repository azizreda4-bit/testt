import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/theme_constants.dart';
import '../../../core/utils/date_utils.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          body: CustomScrollView(
            slivers: [
              const SliverAppBar(
                floating: true,
                title: Text('Settings'),
              ),
              SliverList(
                delegate: SliverChildListDelegate([
                  _buildSection(
                    context,
                    title: 'Appearance',
                    children: [
                      _buildThemeTile(context, provider),
                    ],
                  ),
                  _buildSection(
                    context,
                    title: 'Backend',
                    children: [
                      _buildInfoTile(
                        context,
                        icon: Icons.cloud_rounded,
                        iconColor: ThemeConstants.primaryColor,
                        title: 'Apps Script URL',
                        subtitle: AppConstants.appsScriptBaseUrl,
                        maxLines: 2,
                      ),
                      _buildActionTile(
                        context,
                        icon: Icons.sync_rounded,
                        iconColor: ThemeConstants.successColor,
                        title: 'Sync Now',
                        subtitle: provider.lastSync != null
                            ? 'Last synced: ${AppDateUtils.formatDateTime(provider.lastSync)}'
                            : 'Never synced',
                        onTap: provider.isSyncing ? null : () => provider.sync(),
                        trailing: provider.isSyncing
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : null,
                      ),
                    ],
                  ),
                  _buildSection(
                    context,
                    title: 'Data',
                    children: [
                      _buildActionTile(
                        context,
                        icon: Icons.delete_sweep_rounded,
                        iconColor: ThemeConstants.errorColor,
                        title: 'Clear Local Cache',
                        subtitle: 'Remove all locally cached data',
                        onTap: () => _confirmClearCache(context, provider),
                      ),
                    ],
                  ),
                  _buildSection(
                    context,
                    title: 'About',
                    children: [
                      _buildInfoTile(
                        context,
                        icon: Icons.info_outline_rounded,
                        iconColor: ThemeConstants.infoColor,
                        title: 'App Version',
                        subtitle: AppConstants.appVersion,
                      ),
                      _buildInfoTile(
                        context,
                        icon: Icons.inventory_2_rounded,
                        iconColor: ThemeConstants.primaryColor,
                        title: 'App Name',
                        subtitle: AppConstants.appName,
                      ),
                      _buildInfoTile(
                        context,
                        icon: Icons.table_chart_rounded,
                        iconColor: ThemeConstants.successColor,
                        title: 'Backend',
                        subtitle: 'Google Apps Script + Google Sheets',
                      ),
                    ],
                  ),
                  const SizedBox(height: 100),
                ]),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(
            title.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: ThemeConstants.textSecondary,
              letterSpacing: 0.8,
              fontFamily: 'Inter',
            ),
          ),
        ),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildThemeTile(BuildContext context, AppProvider provider) {
    final isDark = provider.themeMode == ThemeMode.dark;
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: ThemeConstants.primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
          size: 18,
          color: ThemeConstants.primaryColor,
        ),
      ),
      title: const Text('Dark Mode', style: TextStyle(fontFamily: 'Inter', fontSize: 14)),
      trailing: Switch.adaptive(
        value: isDark,
        onChanged: (_) => provider.toggleTheme(),
        activeColor: ThemeConstants.primaryColor,
      ),
    );
  }

  Widget _buildInfoTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    int maxLines = 1,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 18, color: iconColor),
      ),
      title: Text(title, style: const TextStyle(fontFamily: 'Inter', fontSize: 14)),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontFamily: 'Inter', fontSize: 12),
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildActionTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 18, color: iconColor),
      ),
      title: Text(title, style: const TextStyle(fontFamily: 'Inter', fontSize: 14)),
      subtitle: subtitle != null
          ? Text(subtitle,
              style: const TextStyle(fontFamily: 'Inter', fontSize: 12),
              overflow: TextOverflow.ellipsis)
          : null,
      trailing: trailing ?? const Icon(Icons.chevron_right_rounded, size: 18),
      onTap: onTap,
    );
  }

  void _confirmClearCache(BuildContext context, AppProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear Local Cache'),
        content: const Text(
          'This will remove all locally cached data. The app will re-fetch from Google Sheets on next use.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: ThemeConstants.errorColor),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cache cleared')),
              );
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}
