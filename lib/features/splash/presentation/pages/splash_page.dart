import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';

/// 启动页面
///
/// 应用启动时展示，可在此执行初始化逻辑（权限检查、登录状态检测等）。
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _initApp();
  }

  Future<void> _initApp() async {
    // TODO: 在此处执行初始化逻辑
    // - 检查登录状态
    // - 请求必要权限
    // - 加载配置
    // - 检查版本更新

    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppColors.primaryGradient,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ──── Logo 图标 ────
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha:0.2),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Icon(
                Icons.timer_outlined,
                size: 56,
                color: AppColors.primary,
              ),
            ),

            const SizedBox(height: 24),

            // ──── 应用名称 ────
            const Text(
              AppConstants.appName,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.2,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              '高效管理你的时间',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withValues(alpha:0.85),
                letterSpacing: 0.5,
              ),
            ),

            const SizedBox(height: 48),

            // ──── 加载动画 ────
            SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(
                  Colors.white.withValues(alpha:0.9),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
