@echo off
chcp 65001 >nul
echo ========================================
echo    Time Start - APK 构建脚本
echo ========================================
echo.

REM 设置国内镜像
set FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn
set PUB_HOSTED_URL=https://pub.flutter-io.cn

REM 检查 flutter 是否可用
where flutter >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [错误] 找不到 flutter 命令
    echo.
    echo 请确保已将 Flutter 添加到系统 PATH
    echo 当前 PATH:
    echo %PATH%
    pause
    exit /b 1
)

echo [1/3] 安装依赖...
call flutter pub get
if %ERRORLEVEL% NEQ 0 (
    echo [错误] flutter pub get 失败
    pause
    exit /b 1
)

echo.
echo [2/3] 构建 APK（debug 版）...
call flutter build apk --debug
if %ERRORLEVEL% NEQ 0 (
    echo [错误] 构建失败
    pause
    exit /b 1
)

echo.
echo ========================================
echo   ✅ 构建成功！
echo.
echo   安装包位置：
echo   build\app\outputs\flutter-apk\app-debug.apk
echo.
echo   将其传到手机安装即可
echo ========================================

pause
