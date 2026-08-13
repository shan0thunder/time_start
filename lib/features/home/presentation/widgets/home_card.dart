import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

/// 首页卡片通用组件
class HomeCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? accentColor;
  final List<Widget> children;

  const HomeCard({
    super.key,
    required this.title,
    required this.icon,
    this.trailing,
    this.onTap,
    this.accentColor,
    this.children = const [],
  });

  @override
  Widget build(BuildContext context) {
    final color = accentColor ?? AppColors.primary;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ──── 标题行 ────
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha:0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, color: color, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  if (trailing != null) trailing!,
                  if (onTap != null)
                    Icon(
                      Icons.chevron_right,
                      color: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.color,
                      size: 20,
                    ),
                ],
              ),

              // ──── 子内容 ────
              if (children.isNotEmpty) ...[
                const SizedBox(height: 12),
                ...children,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
