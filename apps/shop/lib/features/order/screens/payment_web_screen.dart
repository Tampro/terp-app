import 'package:get/get.dart';
import 'package:homeplus_express/features/order/domain/models/pay_result.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// C-10 card payment: shows the backend's Smartro pay page (`payUrl`) in a WebView and closes with a [PayResult]
/// when the page sends the app to `homeplus-express://pay-result`. Card / bank apps (ISP, Kakao Pay, …) are opened
/// outside the WebView (Smartro mobileModule); `intent://` links fall back to the Play Store.
class PaymentWebScreen extends StatefulWidget {
  final String payUrl;
  const PaymentWebScreen({super.key, required this.payUrl});

  @override
  State<PaymentWebScreen> createState() => _PaymentWebScreenState();
}

class _PaymentWebScreenState extends State<PaymentWebScreen> {
  late final WebViewController _controller;
  int _progress = 0;
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: _onNavigation,
          onProgress: (p) => setState(() => _progress = p),
        ),
      )
      ..loadRequest(Uri.parse(widget.payUrl));
  }

  Future<NavigationDecision> _onNavigation(NavigationRequest request) async {
    final url = request.url;
    final result = PayResult.tryParse(url);
    if (result != null) {
      _close(result);
      return NavigationDecision.prevent;
    }
    if (url.startsWith('http://') ||
        url.startsWith('https://') ||
        url.startsWith('about:') ||
        url.startsWith('data:') ||
        url.startsWith('javascript:')) {
      return NavigationDecision.navigate;
    }
    await openPayApp(url);
    return NavigationDecision.prevent;
  }

  void _close(PayResult result) {
    if (_closed) return;
    _closed = true;
    Get.back(result: result);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _controller.canGoBack()) {
          await _controller.goBack();
        } else {
          _close(const PayResult(PayOutcome.stopped));
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('ord_pay_title'.tr),
          leading: IconButton(
            icon: const Icon(Icons.close),
            tooltip: 'close'.tr,
            onPressed: () => _close(const PayResult(PayOutcome.stopped)),
          ),
          bottom: _progress < 100
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(2),
                  child: LinearProgressIndicator(value: _progress / 100),
                )
              : null,
        ),
        body: SafeArea(child: WebViewWidget(controller: _controller)),
      ),
    );
  }
}

/// Opens a card / bank app link. `intent://host#Intent;scheme=x;package=p;end` becomes `x://host`; when the app is
/// missing, the store page of `p`.
Future<void> openPayApp(String url) async {
  final target = payIntentTarget(url);
  try {
    if (await launchUrl(
      Uri.parse(target.url),
      mode: LaunchMode.externalApplication,
    )) {
      return;
    }
  } catch (_) {}
  final package = target.package;
  if (package != null) {
    try {
      await launchUrl(
        Uri.parse('market://details?id=$package'),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {}
  }
}

({String url, String? package}) payIntentTarget(String url) {
  if (!url.startsWith('intent:')) return (url: url, package: null);
  final hash = url.indexOf('#Intent;');
  if (hash < 0) return (url: url, package: null);
  final params = <String, String>{};
  for (final part in url.substring(hash + 8).split(';')) {
    final eq = part.indexOf('=');
    if (eq > 0) params[part.substring(0, eq)] = part.substring(eq + 1);
  }
  final rest = url
      .substring(0, hash)
      .replaceFirst(RegExp(r'^intent:(//)?'), '');
  final scheme = params['scheme'];
  return (
    url: scheme == null ? url : '$scheme://$rest',
    package: params['package'],
  );
}
