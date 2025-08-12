import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show Platform;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Nécessaire pour iOS/Android
  if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
    await InAppWebViewController.setWebContentsDebuggingEnabled(true);
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MARKET 24',
      home: const Market24WebView(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class Market24WebView extends StatefulWidget {
  const Market24WebView({super.key});

  @override
  State<Market24WebView> createState() => _Market24WebViewState();
}

class _Market24WebViewState extends State<Market24WebView> {
  InAppWebViewController? webViewController;
  double progress = 0;

  // Gestion du bouton retour Android
  Future<bool> _onWillPop() async {
    if (webViewController != null && await webViewController!.canGoBack()) {
      webViewController!.goBack();
      return false; // Ne quitte pas l’app
    }
    return true; // Quitte l’app
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop, // Capture bouton retour
      child: Scaffold(
        body: Stack(
          children: [
            InAppWebView(
              initialUrlRequest: URLRequest(url: WebUri("https://market24.ci")),
              initialSettings: InAppWebViewSettings(
                javaScriptEnabled: true,
                mediaPlaybackRequiresUserGesture: false,
                useShouldOverrideUrlLoading: true,
                allowsInlineMediaPlayback: true,
                useHybridComposition: true,
              ),
              onWebViewCreated: (controller) => webViewController = controller,
              onProgressChanged: (controller, progressValue) =>
                  setState(() => progress = progressValue / 100),
              shouldOverrideUrlLoading:
                  (controller, navigationAction) async {
                // Permet la navigation normale (tu peux y ajouter des règles si besoin)
                return NavigationActionPolicy.ALLOW;
              },
            ),

            if (progress < 1.0)
              LinearProgressIndicator(
                value: progress,
                color: Colors.deepOrangeAccent,
              ),
          ],
        ),
      ),
    );
  }
}
