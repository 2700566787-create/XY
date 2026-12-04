# 游戏优化控制台 · iOS 打包工程

把 `https://app-g848vol4lzpd.miaoda.online` 这个网页应用包成一个原生 App（WKWebView 壳），产出可自签的 IPA。

## 先说清楚这是什么

这个 IPA **不是原生应用**，它内部是一个网页容器，打开时加载你那个网址。所以：

- 秒哒那边一改，App 内容跟着变，这边不用重新打包
- **断网就打不开**（除非你自己把静态资源内嵌，秒哒的产物是动态生成的，做不到）
- **不能上架 App Store**，会被审核条款 4.2「最低功能要求」拒掉，纯网页壳是明确红线
- 只适合自己用、或者小范围自签分发

如果这几条能接受，继续。

## 目录结构

```
游戏优化控制台-iOS/
├── Sources/
│   ├── GameConsoleApp.swift    入口
│   ├── ContentView.swift       界面：网页 + 加载条 + 失败重试
│   └── WebViewModel.swift      WKWebView 封装、导航拦截
├── Resources/Info.plist        应用信息（名称、Bundle ID、方向）
├── project.yml                 XcodeGen 工程描述
├── .github/workflows/build-ipa.yml   一键云构建
└── README.md
```

`WebViewModel.swift` 里有一处安全设计：只有 `miaoda.online` 域名的跳转在 App 内打开，点外链会交给系统浏览器，避免被网页带着跳去别处。

## 路线一：添加到主屏幕（30 秒，不用签名）

如果你只是想在手机上有个图标点开就用，这个方案最实在：

1. Safari 打开该网址
2. 点底部「分享」→「添加到主屏幕」
3. 命名，完成

全屏、有图标、不用 7 天续签。缺点是启动时有个 Safari 的过渡动画，且不能离线。

## 路线二：有 Mac，直接出 IPA

```bash
brew install xcodegen
cd 游戏优化控制台-iOS
xcodegen generate
open GameConsole.xcodeproj
```

在 Xcode 里：

1. 选中 GameConsole target → Signing & Capabilities
2. Team 选你的 Apple ID（免费账号即可），Bundle Identifier 改成你自己的，比如 `com.你的名字.gameconsole`
3. 手机连上，选为运行目标，⌘R

想导出 IPA：Product → Archive → Distribute App → Development → Export。导出的是已签名 IPA，直接装。

## 路线三：没有 Mac，用 GitHub Actions 云构建

Mac 是硬性前提，Windows 上没法本地编译 iOS 应用。免费替代方案：

1. GitHub 新建仓库（Public 或 Private 都行，Public 的 macOS 分钟数免费）
2. 把本目录内容推到仓库根目录
3. 进 Actions 页面 → 选 "Build unsigned IPA" → Run workflow
4. 等 3～5 分钟，在 Artifacts 里下载 `GameConsole-unsigned-ipa`

产物是**未签名**的 IPA，接下来要自己签。

> 注意：`macos-14` runner 默认 Xcode 15，最低支持 iOS 15 部署目标，没问题。如果以后 runner 升级导致不可用，把 `runs-on` 改成 `macos-15` 即可。

## 签名安装（Windows 也能做）

拿到未签名 IPA 后，用 **Sideloadly**：

1. 电脑装 Sideloadly 和 iTunes（不要用微软商店版）
2. 手机连电脑，拖入 IPA，输入 Apple ID
3. Start，等它签完装机
4. 手机上「设置 → 通用 → VPN 与设备管理」信任你的证书
5. 第一次打开如果提示需要开发者模式，去「设置 → 隐私与安全性 → 开发者模式」打开并重启

免费账号限制：**7 天有效期、同时最多 3 个自签 App**。到期用 Sideloadly 再签一次，数据保留。

要长期不掉签，只有两条路：付费开发者账号（99 美元/年，一年有效期），或者用 SideStore 在手机上自动续签。

## 常见问题

**打开白屏**
先确认网址在 Safari 里能正常打开。秒哒的页面可能要求登录态，WKWebView 与 Safari 的 Cookie 是隔离的，需要你在 App 内重新登录一次。

**App 名称或图标想换**
名称：改 `Resources/Info.plist` 里的 `CFBundleDisplayName`。
图标：在 `Resources` 下加 `Assets.xcassets/AppIcon.appiconset`，再把 `project.yml` 里 `ASSETCATALOG_COMPILER_APPICON_NAME` 改成 `AppIcon`，并把 `sources` 加上 `Resources`。

**Bundle ID 冲突**
`com.example.gameconsole` 只是占位，务必改成你自己的反向域名，否则和别人的包可能冲突。

**想加返回手势/刷新**
已经在 `WebViewModel` 里开了 `allowsBackForwardNavigationGestures`，边缘右滑可返回。下拉刷新如果需要，在 `WebView` 里包一层 `UIRefreshControl` 即可。

## 一句实话

如果你的真实目标是「让这玩意儿真的能在系统层面优化游戏」，那打包成 IPA 只是换了个入口——壳里的网页做什么，它就做什么，拿不到任何 iOS 系统权限。前面聊过的那些限制，一条都不会因为装成 App 而消失。