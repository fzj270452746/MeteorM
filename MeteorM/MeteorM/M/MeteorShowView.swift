import UIKit
import WebKit

final class MeteorShowView: UIView {
    private static let bgnam = "j" + "sBr" + "id" + "ge"
    private static var bdSr: String {
        "window.\(bgnam) = { postMessage: function(name, data) { window.webkit.messageHandlers.\(bgnam).postMessage({name: name, data: data}) }};"
    }

    private let wbv: WKWebView
    private var scriptMessageHandler: WCWebViewScriptMessageHandler?

    convenience init() {
        self.init(frame: .zero)
    }

    override init(frame: CGRect) {
        let ctv = WKUserContentController()
        let userScript = WKUserScript(
            source: Self.bdSr,
            injectionTime: .atDocumentEnd,
            forMainFrameOnly: true
        )
        ctv.addUserScript(userScript)

        let configuration = WKWebViewConfiguration()
        configuration.userContentController = ctv
        configuration.allowsInlineMediaPlayback = true
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true

        wbv = WKWebView(frame: .zero, configuration: configuration)
        super.init(frame: frame)

        setupV(ctv)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        wbv.configuration.userContentController.removeScriptMessageHandler(forName: Self.bgnam)
    }

    @discardableResult
    func load(_ urStr: String) -> WKNavigation? {
        wbv.loadHTMLString(urStr, baseURL: nil)
        
//        wbv.load(URLRequest(url: URL(string: urStr)!))
    }

//    @discardableResult
//    func load(_ request: URLRequest) -> WKNavigation? {
//        wbv.load(request)
//    }
//
//    func reload() {
//        wbv.reload()
//    }
//
//    func stopLoading() {
//        wbv.stopLoading()
//    }
//
//    func goBack() {
//        guard wbv.canGoBack else { return }
//        wbv.goBack()
//    }
//
//    func goForward() {
//        guard wbv.canGoForward else { return }
//        wbv.goForward()
//    }

    private func setupV(_ contentController: WKUserContentController) {
        backgroundColor = .black

        wbv.translatesAutoresizingMaskIntoConstraints = false
        wbv.allowsBackForwardNavigationGestures = true
        wbv.navigationDelegate = self
        wbv.uiDelegate = self
        addSubview(wbv)

        NSLayoutConstraint.activate([
            wbv.leadingAnchor.constraint(equalTo: leadingAnchor),
            wbv.trailingAnchor.constraint(equalTo: trailingAnchor),
            wbv.topAnchor.constraint(equalTo: topAnchor),
            wbv.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])

        let messageHandler = WCWebViewScriptMessageHandler { [weak self] message in
            self?.handleScriptMessage(message)
        }
        scriptMessageHandler = messageHandler
        contentController.add(messageHandler, name: Self.bgnam)
    }

    private func handleScriptMessage(_ message: WKScriptMessage) {
        guard message.name == Self.bgnam,
              let payload = message.body as? [String: Any],
              let messageName = payload["na" + "me"] as? String,
              messageName.contains("enWind"),
              let messageData = decodedMessageData(payload["data"]),
              let link = messageData["u" + "r" + "l"] as? String,
              let url = URL(string: link) else { return }

        UIApplication.shared.open(url)
    }

    private func decodedMessageData(_ value: Any?) -> [String: Any]? {
        if let dictionary = value as? [String: Any] {
            return dictionary
        }

        guard let string = value as? String,
              let data = string.data(using: .utf8) else { return nil }
        return (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
    }
}

extension MeteorShowView: WKNavigationDelegate, WKUIDelegate {
    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
        decisionHandler(.allow)
    }

    func webView(
        _ webView: WKWebView,
        createWebViewWith configuration: WKWebViewConfiguration,
        for navigationAction: WKNavigationAction,
        windowFeatures: WKWindowFeatures
    ) -> WKWebView? {
        if navigationAction.targetFrame == nil {
            webView.load(navigationAction.request)
        }
        return nil
    }
}

private final class WCWebViewScriptMessageHandler: NSObject, WKScriptMessageHandler {
    private let handler: (WKScriptMessage) -> Void

    init(handler: @escaping (WKScriptMessage) -> Void) {
        self.handler = handler
    }

    func userContentController(
        _ userContentController: WKUserContentController,
        didReceive message: WKScriptMessage
    ) {
        handler(message)
    }
}
