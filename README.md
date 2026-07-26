# Time Start ⏱️

一个高效的时间管理与效率工具应用。

## 技术栈

| 技术 | 用途 |
|------|------|
| **Flutter 3.x** | 跨平台 UI 框架 |
| **Dart 3.x** | 编程语言 |
| **Provider** | 状态管理 |
| **GoRouter** | 声明式路由 |
| **SharedPreferences** | 本地数据持久化 |

## 项目结构

```
lib/
├── main.dart                  # 应用入口
├── app.dart                   # MaterialApp 配置
│
├── core/                      # 核心基础设施
│   ├── constants/             # 常量定义（颜色、尺寸等）
│   ├── theme/                 # 主题配置（亮/暗）
│   ├── utils/                 # 工具类（扩展方法、验证器）
│   └── router/                # 路由配置
│
├── features/                  # 功能模块（按业务拆分）
│   ├── splash/                # 启动页
│   ├── home/                  # 首页 - 概览、快捷操作
│   └── settings/              # 设置页 - 主题、通知等
│
├── shared/                    # 共享层
│   ├── widgets/               # 公共 UI 组件
│   └── providers/             # 全局状态管理
│
assets/
├── images/                    # 图片资源
└── icons/                     # 图标资源
```

## 快速开始

### 前置要求

- Flutter SDK >= 3.2.0
- Dart SDK >= 3.2.0

### 安装运行

```bash
# 获取依赖
flutter pub get

# 运行应用
flutter run

# 运行测试
flutter test

# 构建 APK (Android)
flutter build apk
```

### 代码生成（如需）

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

## 功能特性

- 📊 **今日概览** — 一览今日任务完成情况与专注时长
- ✅ **任务管理** — 创建、管理待办事项
- 🎯 **专注模式** — 番茄钟/专注计时
- 📈 **统计报告** — 查看效率趋势与数据
- 🌓 **深色模式** — 支持亮色/暗色/跟随系统
- 📝 **日记记录** — 记录每日心得

## 架构设计

采用 **Feature-first** 分层架构：

```
UI (Pages/Widgets)
    ↕ 状态监听
Provider (状态管理)
    ↕ 数据读写
Repository (数据仓库) — 可选
    ↕ 数据源切换
Data Source (本地/远程)
```

- 每个功能模块独立，高内聚低耦合
- 通过 Provider 实现状态和 UI 分离
- 核心层提供主题、常量、工具等公共能力
- 共享层提供可复用 UI 组件

## 自定义主题

主题主色调定义在 `lib/core/constants/app_colors.dart`，修改 `primary` 颜色即可全局更换主题色。

## License

MIT
