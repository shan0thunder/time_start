import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/providers/theme_provider.dart';

/// 设置页面
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = true;
  bool _vibrationEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = prefs.getBool('setting_notifications') ?? true;
      _vibrationEnabled = prefs.getBool('setting_vibration') ?? true;
    });
  }

  Future<void> _toggleNotifications(bool value) async {
    setState(() => _notificationsEnabled = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('setting_notifications', value);
  }

  Future<void> _toggleVibration(bool value) async {
    setState(() => _vibrationEnabled = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('setting_vibration', value);

    if (value) {
      HapticFeedback.mediumImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('设置'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        children: [
          // ──── 外观设置 ────
          _buildSectionHeader(context, '外观'),
          const SizedBox(height: 8),
          _buildThemeSelector(context),
          const SizedBox(height: 24),

          // ──── 通知设置 ────
          _buildSectionHeader(context, '通知'),
          const SizedBox(height: 8),
          _buildSettingsTile(
            context,
            icon: Icons.notifications_outlined,
            title: '推送通知',
            subtitle: '开启后接收任务提醒',
            trailing: Switch(
              value: _notificationsEnabled,
              onChanged: (value) => _toggleNotifications(value),
              activeThumbColor: AppColors.primary,
            ),
          ),
          const Divider(height: 1),
          _buildSettingsTile(
            context,
            icon: Icons.vibration_outlined,
            title: '震动反馈',
            subtitle: '完成任务时震动提醒',
            trailing: Switch(
              value: _vibrationEnabled,
              onChanged: (value) => _toggleVibration(value),
              activeThumbColor: AppColors.primary,
            ),
          ),
          const SizedBox(height: 24),

          // ──── 数据管理 ────
          _buildSectionHeader(context, '数据'),
          const SizedBox(height: 8),
          _buildSettingsTile(
            context,
            icon: Icons.backup_outlined,
            title: '数据备份',
            subtitle: '备份数据到云端',
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // TODO: 数据备份页面
            },
          ),
          const Divider(height: 1),
          _buildSettingsTile(
            context,
            icon: Icons.delete_outline,
            title: '清除数据',
            subtitle: '清除所有本地数据',
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showClearDataDialog(context),
          ),
          const SizedBox(height: 24),

          // ──── 关于 ────
          _buildSectionHeader(context, '关于'),
          const SizedBox(height: 8),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha:0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.info_outline,
                        color: AppColors.primary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Time Start',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text(
                          'v${AppConstants.appVersion}  ·  数据仅保存在本地',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // ──── 底部版本信息 ────
          Center(
            child: Column(
              children: [
                Text(
                  'Time Start v${AppConstants.appVersion}',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontSize: 12, color: AppColors.textMutedLight),
                ),
                const SizedBox(height: 2),
                Text(
                  '用 Flutter 构建  ·  Android',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontSize: 11, color: AppColors.textMutedLight),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }

  Widget _buildSettingsTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha:0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: trailing,
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }

  Widget _buildThemeSelector(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            _buildThemeOption(
              context,
              icon: Icons.light_mode,
              title: '浅色模式',
              isSelected: themeProvider.themeMode == AppThemeMode.light,
              onTap: () => themeProvider.setThemeMode(AppThemeMode.light),
            ),
            const Divider(height: 1, indent: 56),
            _buildThemeOption(
              context,
              icon: Icons.dark_mode,
              title: '深色模式',
              isSelected: themeProvider.themeMode == AppThemeMode.dark,
              onTap: () => themeProvider.setThemeMode(AppThemeMode.dark),
            ),
            const Divider(height: 1, indent: 56),
            _buildThemeOption(
              context,
              icon: Icons.settings_brightness,
              title: '跟随系统',
              isSelected: themeProvider.themeMode == AppThemeMode.system,
              onTap: () => themeProvider.setThemeMode(AppThemeMode.system),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primary : null,
            ),
            const SizedBox(width: 16),
            Text(
              title,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? AppColors.primary : null,
              ),
            ),
            const Spacer(),
            if (isSelected)
              const Icon(Icons.check, color: AppColors.primary, size: 20),
          ],
        ),
      ),
    );
  }

  void _showClearDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('清除数据'),
        content: const Text('确定要清除所有本地数据吗？此操作不可恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // TODO: 执行清除数据逻辑
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('数据已清除')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('确定清除'),
          ),
        ],
      ),
    );
  }
}
