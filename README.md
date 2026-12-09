# Puppy Blog · 个人博客

一个 **纯前端** 的个人博客 + 课程表 Flutter 应用。后端（Go）已部署在云服务器上，本仓库只保留 Flutter 客户端代码，运行时连接云端 API。

支持文章的发布、编辑、删除、详情浏览，以及课程表查看；文章内容采用 Markdown 编写并支持实时预览。发布 / 编辑 / 删除需登录鉴权。

## 功能

- **博客文章**：发布、编辑、删除文章，列表按「置顶优先 + 时间倒序」展示
- **Markdown 支持**：文章内容使用 Markdown 编写，发布 / 编辑时实时预览渲染效果
- **文章详情**：点击列表项查看完整内容，支持代码块、列表、标题等 Markdown 语法
- **置顶与分类**：支持文章置顶、标签（tag）与分区（section：xuexi / jishu / official）
- **课程表**：查看个人课表信息
- **登录鉴权**：发布 / 编辑 / 删除帖子需登录，token 本地持久化并自动附加到请求
- **服务器地址可配置**：在「设置」页运行时修改后端 host，无需重新编译；默认连接云端服务器
- **跨端**：一套 Flutter 代码可运行在 Android、macOS、Web 等平台

## 技术栈

- [Flutter](https://flutter.dev/) / Dart — 跨端 UI
- [go_router](https://pub.dev/packages/go_router) — 声明式路由
- [dio](https://pub.dev/packages/dio) — 网络请求
- [flutter_markdown_plus](https://pub.dev/packages/flutter_markdown_plus) — Markdown 渲染
- [shared_preferences](https://pub.dev/packages/shared_preferences) — 本地持久化（host / token / 用户信息）
- Material 3 主题

> 后端为独立部署的 Go 服务，不在本仓库内。接口约定见根目录 [`api.md`](./api.md)。

### 项目结构

```
puppy_blog/
├── lib/
│   ├── main.dart             # 入口：初始化 host + 安装 token 拦截器
│   ├── app.dart              # MaterialApp 外壳
│   ├── views/                # 页面（首页/帖子/详情/发布/编辑/课表/登录/设置）
│   │   ├── homeview.dart         # 首页
│   │   ├── listview.dart         # 列表清单页面（后端没做）
│   │   ├── loginview.dart        # 登录页面（仅管理员）
│   │   ├── notfoundview.dart     # 页面未找到
│   │   ├── postdetailsview.dart  # 帖子详细页面
│   │   ├── postview.dart         # 帖子页面 
│   │   ├── scheduleview.dart     # 课程表页面 
│   │   ├── settingsview.dart     # 设置页面 
│   │   ├── updateview.dart       # 更新帖子页面 
│   │   └── uploadview.dart       # 上传页面
│   ├── services/
│   │   ├── api_client.dart       # Dio 单例 + baseUrl + Bearer token 拦截器
│   │   ├── storage_service.dart  # SharedPreferences 封装（host / token / user）
│   │   ├── post_service.dart     # 帖子接口
│   │   └── schedule_service.dart # 课表接口
│   ├── models/               # 数据模型（Post / Schedule）
│   ├── router/               # go_router 路由配置
│   └── widgets/              # 通用组件（MainScaffold 底部导航）
└── android/                  # Android 平台
```

## 快速开始

### 环境要求

- Flutter SDK（`flutter doctor` 检查通过）
- Dart SDK

### 1. 安装依赖

```bash
cd puppy_blog
flutter pub get
```

### 2. 运行

服务器地址默认指向 `http://127.0.0.1:8080`

```bash
# 查看可用设备
flutter devices

# 运行（任选平台）
flutter run -d <device_id>
```

如需更换后端地址，启动后在 App 的「设置」页修改即可，修改即时生效并持久化。

### 3. 登录

浏览帖子 / 课表无需登录；发布、编辑、删除帖子时会跳转登录页。登录成功后 token 保存在本地，后续请求自动携带。退出登录可在「设置」页操作。

### 4. 构建产物

**Android APK：**

```bash
flutter build apk --release
```
产物位于 `build/app/outputs/flutter-apk/app-release.apk`。

**Web：**

```bash
flutter build web
```

## 后端接口

全部接口为 `POST`，鉴权通过请求头 `Authorization: Bearer <token>`。
