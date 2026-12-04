import SwiftUI
import WebKit

struct WebView: UIViewRepresentable {
    let webView: WKWebView

    func makeUIView(context: Context) -> WKWebView { webView }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

struct ContentView: View {
    private static let homeURL = URL(string: "https://app-g848vol4lzpd.miaoda.online")!

    @StateObject private var model = WebViewModel(url: ContentView.homeURL)

    var body: some View {
        ZStack(alignment: .top) {
            WebView(webView: model.webView)
                .ignoresSafeArea(edges: .bottom)

            if model.isLoading {
                ProgressView(value: model.progress)
                    .progressViewStyle(.linear)
                    .tint(.accentColor)
                    .frame(height: 2)
            }

            if let error = model.errorMessage {
                VStack(spacing: 14) {
                    Image(systemName: "wifi.exclamationmark")
                        .font(.system(size: 40))
                        .foregroundStyle(.secondary)
                    Text("加载失败")
                        .font(.headline)
                    Text(error)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    Button {
                        model.reload()
                    } label: {
                        Text("重试").padding(.horizontal, 24).padding(.vertical, 8)
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding(24)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18))
                .padding(32)
            }
        }
        .onAppear { model.load() }
    }
}