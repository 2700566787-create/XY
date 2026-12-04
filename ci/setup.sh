#!/usr/bin/env bash
# 生成 XcodeGen 工程与 Swift 源码（唯一来源，GitHub Actions 与 Codemagic 共用）
set -euo pipefail
mkdir -p Sources

cat > project.yml <<'EOF'
name: GameConsole
options:
  deploymentTarget:
    iOS: "15.0"
targets:
  GameConsole:
    type: application
    platform: iOS
    sources: [Sources]
    settings:
      base:
        PRODUCT_NAME: GameConsole
        PRODUCT_BUNDLE_IDENTIFIER: com.sketch.gameconsole
        MARKETING_VERSION: "1.0.0"
        CURRENT_PROJECT_VERSION: "1"
        GENERATE_INFOPLIST_FILE: YES
        INFOPLIST_KEY_CFBundleDisplayName: 游戏优化控制台
        INFOPLIST_KEY_UILaunchScreen_Generation: YES
        TARGETED_DEVICE_FAMILY: "1,2"
        CODE_SIGN_STYLE: Manual
        DEVELOPMENT_TEAM: ""
EOF

cat > Sources/App.swift <<'EOF'
import UIKit
import WebKit

final class WebVC: UIViewController, WKNavigationDelegate {
    private var webView: WKWebView!
    private let url = URL(string: "https://app-g848vol4lzpd.miaoda.online")!

    override func viewDidLoad() {
        super.viewDidLoad()
        webView = WKWebView(frame: view.bounds)
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        webView.allowsBackForwardNavigationGestures = true
        webView.navigationDelegate = self
        view.addSubview(webView)
        webView.load(URLRequest(url: url))
    }

    // 只让 miaoda.online 在 App 内打开，外链交给系统浏览器
    func webView(_ webView: WKWebView,
                 decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let target = action.request.url else {
            decisionHandler(.allow)
            return
        }
        if let host = target.host, host.hasSuffix("miaoda.online") {
            decisionHandler(.allow)
        } else if action.navigationType == .linkActivated {
            UIApplication.shared.open(target)
            decisionHandler(.cancel)
        } else {
            decisionHandler(.allow)
        }
    }
}

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        let w = UIWindow(frame: UIScreen.main.bounds)
        w.rootViewController = WebVC()
        w.makeKeyAndVisible()
        window = w
        return true
    }
}
EOF

echo "工程文件已生成："
ls -la project.yml Sources/App.swift
