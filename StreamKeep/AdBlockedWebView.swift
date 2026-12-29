import SwiftUI
import WebKit

private let blockedDomains = [
    "2mdn.net", "doubleclick.net", "doubleclick.com", "googlesyndication.com",
    "googletagservices.com", "googleadservices.com", "googleads.com", "moatads.com",
    "innovid.com", "fwmrm.net", "adform.net", "adsafeprotected.com", "fastclick.net",
    "tubemogul.com", "cc-dt.com", "flashtalking.com", "doubleclick.de", "doubleclick-cn.net",
    "doubleclick.host", "doubleclick.ne.jp", "doubleclickads.net", "doubleclickbygoogle.com",
    "doubleclicksearch.com", "googlesyndication-cn.com", "tpc.googlesyndication-cn.com",
    "googletagservices-cn.com", "googleadservices-cn.com", "googleadsserving.cn", "2mdn-cn.net",
    "2mdnsys.com", "ad.youtube.com", "ads.youtube.com", "adservice.google"
]

@MainActor
final class WebViewModel: ObservableObject {
    @Published var webView: WKWebView?
    @Published var isLoading = false
    @Published var canGoBack = false
    @Published var canGoForward = false
    @Published var address = "https://www.youtube.com"

    func makeWebView() -> WKWebView {
        let config = WKWebViewConfiguration()
        let controller = WKUserContentController()
        let rules = blockedDomains.map { domain in
            "{\"trigger\":{\"url-filter\":\".*\",\"if-domain\":[\"\(domain)\",\"*.\(domain)\"]},\"action\":{\"type\":\"block\"}}"
        }.joined(separator: ",")
        let source = "[\(rules)]"
        config.userContentController = controller
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        let view = WKWebView(frame: .zero, configuration: config)
        view.allowsBackForwardNavigationGestures = true
        webView = view
        WKContentRuleListStore.default().compileContentRuleList(forIdentifier: "StreamKeepBlocklist", encodedContentRuleList: source) { [weak self, weak view] list, _ in
            Task { @MainActor in
                guard let view else { return }
                if let list {
                    view.configuration.userContentController.add(list)
                }
                self?.address = "https://www.youtube.com"
                view.load(URLRequest(url: URL(string: "https://www.youtube.com")!))
            }
        }
        return view
    }

    func loadAddress() {
        let raw = address.trimmingCharacters(in: .whitespacesAndNewlines)
        let value = raw.contains("://") ? raw : "https://\(raw)"
        guard let url = URL(string: value), ["http", "https"].contains(url.scheme?.lowercased() ?? "") else { return }
        address = url.absoluteString
        webView?.load(URLRequest(url: url))
    }
}

struct WebContainer: UIViewRepresentable {
    @ObservedObject var model: WebViewModel
    func makeCoordinator() -> Coordinator { Coordinator(model: model) }
    func makeUIView(context: Context) -> WKWebView {
        let view = model.makeWebView()
        view.navigationDelegate = context.coordinator
        return view
    }
    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate {
        private let model: WebViewModel
        init(model: WebViewModel) { self.model = model }
        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            Task { @MainActor in model.isLoading = true; model.canGoBack = webView.canGoBack; model.canGoForward = webView.canGoForward }
        }
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            Task { @MainActor in
                model.isLoading = false
                model.canGoBack = webView.canGoBack
                model.canGoForward = webView.canGoForward
                model.address = webView.url?.absoluteString ?? model.address
            }
        }
        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            Task { @MainActor in model.isLoading = false }
        }
        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            Task { @MainActor in model.isLoading = false }
        }
    }
}

struct YouTubeBrowserView: View {
    @StateObject private var model = WebViewModel()

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Button { model.webView?.goBack() } label: { Image(systemName: "chevron.left") }
                    .disabled(!model.canGoBack)
                Button { model.webView?.goForward() } label: { Image(systemName: "chevron.right") }
                    .disabled(!model.canGoForward)
                TextField("Search or enter URL", text: $model.address)
                    .textInputAutocapitalization(.never).keyboardType(.URL).submitLabel(.go)
                    .onSubmit { model.loadAddress() }
                    .padding(.horizontal, 12).padding(.vertical, 9)
                    .background(Color.white.opacity(0.1), in: Capsule())
                Button { model.loadAddress() } label: { Image(systemName: "arrow.clockwise") }
            }
            .buttonStyle(.plain).padding(.horizontal, 14).padding(.vertical, 10)
            WebContainer(model: model).ignoresSafeArea(edges: .bottom)
        }
        .background(Color.black)
    }
}
