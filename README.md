# 海蓝航务｜离线原生应用工程

这是把现有「海蓝航务」短信画面封装为 Android / iOS 安装应用的 Capacitor 工程。

## 目标效果

- Android：生成可安装的 APK。
- iPhone：通过 Xcode 签名后安装（开发安装、Ad Hoc 或 TestFlight）。
- 短信页面、样式、SIM 1 标识全部来自 `www/index.html`。
- 页面资源内置在 App 包内；没有远程网址、第三方字体、外链图片、API 或登录。
- 安装完成后，打开短信界面不需要互联网。

> 本压缩包是可构建的源工程，不是已经签名的 APK / IPA。生成最终安装包需要在本机安装对应的原生开发工具并完成签名。

## 工程结构

```text
hailan-sms-native/
├── www/
│   └── index.html          # 完整短信界面（本地资源）
├── assets/
│   ├── icon-only.png       # 1024×1024 应用图标源文件
│   └── splash.png          # 启动画面源文件
├── capacitor.config.ts     # App 名称、包 ID、本地 webDir
├── package.json
├── prepare-android.bat     # Windows：准备并打开 Android 工程
└── prepare-ios.command     # macOS：准备并打开 iOS 工程
```

## Android 构建

### 环境

- Windows / macOS / Linux 均可。
- Node.js 22 或更高版本。
- Android Studio 2025.2.1 或更高版本，并安装 Android SDK（API 24+）。
- Capacitor 8 官方支持 Android 7+（API 24+），设备的 Android System WebView / Chrome WebView 也需要满足要求。

### 快速准备

Windows 用户双击 `prepare-android.bat`，或在项目目录运行：

```bash
npm install
npx cap add android
npx cap sync android
npx cap open android
```

首次创建平台只运行一次 `npx cap add android`。之后更新网页文件，运行 `npx cap sync android` 即可同步。

### 生成 APK

在 Android Studio 打开的工程中：

1. 等待 Gradle Sync 完成。
2. 选择 Build → Generate Signed Bundle / APK。
3. 选择 APK。
4. 首次创建签名密钥（keystore），并妥善保存密码和密钥文件。
5. 选择 release 构建并完成生成。

仅供快速自测时，也可以生成 debug APK：

```bash
cd android
# Windows:
gradlew.bat assembleDebug
# macOS / Linux:
./gradlew assembleDebug
```

输出通常位于 `android/app/build/outputs/apk/debug/app-debug.apk`。

### 严格离线（可选加固）

本工程没有配置 `server.url`，也没有远程资源，页面由 App 本地 WebView 加载。若希望 Android 安装包连互联网权限都不申请，在执行 `npx cap add android` 后打开 `android/app/src/main/AndroidManifest.xml`，如存在以下权限行则删除：

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

本项目没有联网功能，删除该权限后仍可显示内置页面。不要启用 Capacitor Live Reload（`server.url`），否则会改为访问开发服务器。


## GitHub Actions 云端编译 Android APK（无需本机安装 Android Studio）

工程已附带 `.github/workflows/build-android.yml`。将项目上传到 GitHub 仓库后，GitHub Actions 会在云端安装 Node.js、Java 和 Android SDK，自动生成可安装的 Debug APK。此流程不会要求你在自己的 Windows 电脑安装 Node.js 或 Android Studio。

### 上传到 GitHub

1. 登录 GitHub，创建一个新仓库，例如 `hailan-sms-native`。
2. 将本工程文件和文件夹上传到仓库根目录，保留 `www/`、`assets/`、`package.json`、`capacitor.config.ts` 和 `.github/workflows/build-android.yml` 的目录结构。
3. 默认分支使用 `main`。上传并提交后，工作流会自动开始一次构建。

如果通过 GitHub 网页上传文件，`.github` 是隐藏目录，注意让它一并上传。也可以在仓库中选择 Add file → Create new file，新建文件路径 `.github/workflows/build-android.yml`，将本工程根目录的 `GITHUB-ACTIONS-WORKFLOW.yml` 内容粘贴进去并提交。

### 手动运行并下载 APK

1. 打开仓库的 **Actions** 标签。
2. 选择 **Build Hailan Android APK**。
3. 点击 **Run workflow**，选择 `main` 分支并运行。
4. 等待任务显示绿色成功标记。
5. 打开这次运行记录，在页面底部 **Artifacts** 区域下载 `hailan-sms-android-debug-apk`。
6. 解压下载的文件，得到 `app-debug.apk`，传到 Android 手机安装。

### 关于离线

工作流会从生成的 Android Manifest 中移除 `INTERNET` 权限。短信界面随 APK 一同打包，安装后不需要访问网站或网络。构建过程本身仍需要 GitHub 云端访问 npm、Android SDK 和 Gradle 下载源。

### 重要说明

- 这是 Debug APK，适合剧组内部安装和拍摄测试，不是 Google Play 发布包。
- Android 首次安装时，可能需要允许浏览器或文件管理器“安装未知应用”。
- 此工作流只生成 Android APK。iPhone 仍需要 macOS/Xcode 和 Apple 签名流程；不能把 APK 安装到 iPhone。
- GitHub Actions 运行记录中的 APK Artifact 默认保留 14 天，请及时下载保存。

## iPhone 构建

### 环境

- 必须使用 macOS 和 Xcode；Windows / Linux 不能直接用本机 Xcode 编译 iOS。
- Node.js 22 或更高版本。
- Capacitor 8 要求 Xcode 26.0 或更高版本。

### 准备工程

macOS 用户双击 `prepare-ios.command`，或在终端运行：

```bash
npm install
npx cap add ios
npx cap sync ios
npx cap open ios
```

在 Xcode 中选择 `App` 项目 → Signing & Capabilities → Team，选择 Apple Account 对应团队，并开启 Automatically manage signing。连接 iPhone 后选择设备并运行。

### iPhone 安装与分发的限制

- 免费 Apple Account 的 Personal Team 可以通过 Xcode 安装到自己的测试设备，但 Apple 对免费 Personal Team 有限制：最多 3 台设备、最多 3 个已安装 App，开发配置文件 7 天到期；到期后需要重新签名并安装。
- 如果要给多位剧组成员的 iPhone 稳定分发，通常需要 Apple Developer Program（官方年费 99 美元），再选择 TestFlight 或 Ad Hoc。Ad Hoc 需要预先登记每台 iPhone 的设备标识。
- TestFlight / 下载和首次安装需要网络；安装完成后，应用界面本身不依赖网络。若采用开发或 Ad Hoc 签名，Apple 对部分新团队签名的 App 首次启动可能要求联网验证，请在开拍前先联网安装并首次启动验证，再切换飞行模式。

## 图标生成（可选）

工程已附带 1024×1024 图标源文件和启动图源文件。创建 Android / iOS 平台后，可用 Capacitor 官方资源工具生成原生图标：

```bash
npm install --save-dev @capacitor/assets
npx capacitor-assets generate
npx cap sync
```

## 离线验收

1. 先完成安装，并首次打开一次 App。
2. 开启飞行模式，确保 Wi-Fi 和移动数据都关闭。
3. 从桌面点击「海蓝航务」。
4. 检查短信内容、SIM 1 标识、底部输入栏和安全区域是否正常。
5. Android 与 iPhone 分别在实际拍摄设备上检查一次状态栏、底部手势条和字体换行。

## 修改短信

编辑 `www/index.html`：

- 顶部会话名：`.conversation-title`。
- 日期时间：`.date-row` 内的文字。
- 短信正文：`.message-bubble` 内的文字。
- SIM 标识：`.sim-date` 和 `.sim-badge`，当前均为 `1`。

修改后执行 `npx cap sync android` 或 `npx cap sync ios`，重新构建并安装新版本。
