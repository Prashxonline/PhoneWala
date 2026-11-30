import UIKit
import WebKit

final class ViewController: UIViewController, WKNavigationDelegate, WKUIDelegate {
    private var webView: WKWebView!
    private let spinner = UIActivityIndicatorView(style: .large)
    private let statusLabel = UILabel()
    private let retryButton = UIButton(type: .system)
    private var loadingTimer: Timer?
    private var renderCheckAttempts = 0
    private let targetURL = URL(string: "https://zimbolaclux.shop/")!

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white

        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        config.preferences.javaScriptCanOpenWindowsAutomatically = true
        webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.translatesAutoresizingMaskIntoConstraints = false
        webView.isOpaque = false
        webView.backgroundColor = .white
        webView.scrollView.backgroundColor = .white
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.allowsBackForwardNavigationGestures = true
        view.addSubview(webView)

        spinner.translatesAutoresizingMaskIntoConstraints = false
        spinner.color = .gray
        view.addSubview(spinner)

        statusLabel.text = "Website load ho rahi hai…"
        statusLabel.textAlignment = .center
        statusLabel.numberOfLines = 0
        statusLabel.font = .systemFont(ofSize: 16)
        statusLabel.textColor = .darkGray
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(statusLabel)

        retryButton.setTitle("Retry", for: .normal)
        retryButton.titleLabel?.font = .boldSystemFont(ofSize: 18)
        retryButton.translatesAutoresizingMaskIntoConstraints = false
        retryButton.isHidden = true
        retryButton.addTarget(self, action: #selector(retry), for: .touchUpInside)
        view.addSubview(retryButton)

        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            spinner.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            spinner.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -24),
            statusLabel.topAnchor.constraint(equalTo: spinner.bottomAnchor, constant: 16),
            statusLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            statusLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            retryButton.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 16),
            retryButton.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
        loadWebsite()
    }

    private func loadWebsite() {
        loadingTimer?.invalidate()
        renderCheckAttempts = 0
        retryButton.isHidden = true
        statusLabel.text = "Website load ho rahi hai…"
        statusLabel.isHidden = false
        spinner.startAnimating()
        view.bringSubviewToFront(spinner)
        view.bringSubviewToFront(statusLabel)

        loadingTimer = Timer.scheduledTimer(withTimeInterval: 45, repeats: false) { [weak self] _ in
            guard let self = self else { return }
            self.webView.stopLoading()
            self.showError("Website load hone mein zyada samay lag raha hai. Internet check karke Retry karein.")
        }
        webView.load(URLRequest(url: targetURL, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 45))
    }

    @objc private func retry() { loadWebsite() }

    private func showError(_ message: String) {
        loadingTimer?.invalidate()
        spinner.stopAnimating()
        statusLabel.text = message
        statusLabel.isHidden = false
        retryButton.isHidden = false
        view.bringSubviewToFront(statusLabel)
        view.bringSubviewToFront(retryButton)
    }

    private func verifyPageRendered() {
        renderCheckAttempts += 1
        let script = """
        (() => {
          const body = document.body;
          const root = document.documentElement;
          const text = body ? (body.innerText || '').trim() : '';
          const bodyHeight = body ? Math.max(body.scrollHeight, body.offsetHeight) : 0;
          const rootHeight = root ? Math.max(root.scrollHeight, root.offsetHeight) : 0;
          const visible = body && getComputedStyle(body).display !== 'none' &&
            getComputedStyle(body).visibility !== 'hidden';
          return {
            ready: document.readyState,
            hasBody: !!body,
            visible: !!visible,
            textLength: text.length,
            bodyHeight: bodyHeight,
            rootHeight: rootHeight,
            title: document.title || ''
          };
        })();
        """
        webView.evaluateJavaScript(script) { [weak self] result, error in
            guard let self = self else { return }
            if let error = error {
                print("PhoneWala render check error: \(error.localizedDescription)")
                self.retryOrReportRenderFailure()
                return
            }
            let info = result as? [String: Any] ?? [:]
            let textLength = info["textLength"] as? Int ?? 0
            let bodyHeight = info["bodyHeight"] as? Int ?? 0
            let rootHeight = info["rootHeight"] as? Int ?? 0
            let visible = info["visible"] as? Bool ?? false
            let ready = info["ready"] as? String ?? "unknown"
            print("PhoneWala page diagnostics: \(info)")

            // A body may intentionally contain mostly images/canvas, so accept
            // either visible text or a non-trivial rendered document height.
            if ready == "complete" && visible && (textLength > 0 || max(bodyHeight, rootHeight) > 100) {
                self.loadingTimer?.invalidate()
                self.spinner.stopAnimating()
                self.statusLabel.isHidden = true
                self.retryButton.isHidden = true
            } else {
                self.retryOrReportRenderFailure()
            }
        }
    }

    private func retryOrReportRenderFailure() {
        if renderCheckAttempts < 4 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
                self?.verifyPageRendered()
            }
        } else {
            showError("Website open hui, lekin content display nahi hua. Retry karein ya website owner se check karwayein.")
        }
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        spinner.startAnimating()
        retryButton.isHidden = true
        statusLabel.isHidden = false
        statusLabel.text = "Website load ho rahi hai…"
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        // Do not hide the loading UI just because navigation finished.
        // Give the site's JavaScript a moment to hydrate/render, then inspect DOM.
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.verifyPageRendered()
        }
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        print("PhoneWala navigation error: \(error.localizedDescription)")
        showError("Website load nahi hui: \(error.localizedDescription)")
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        print("PhoneWala provisional navigation error: \(error.localizedDescription)")
        showError("Website load nahi hui: \(error.localizedDescription)")
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        print("PhoneWala: WebKit content process terminated")
        showError("Website process band ho gaya. Retry karke dobara kholein.")
    }

    func webView(_ webView: WKWebView, didReceiveServerRedirectForProvisionalNavigation navigation: WKNavigation!) {
        print("PhoneWala redirect: \(webView.url?.absoluteString ?? "unknown")")
    }

    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
        let alert = UIAlertController(title: "Website", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler() })
        present(alert, animated: true)
    }
}