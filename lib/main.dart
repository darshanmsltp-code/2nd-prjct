import 'dart:io';
import 'dart:ui';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shimmer/shimmer.dart';
import 'package:share_plus/share_plus.dart';

// -----------------------------------------------------------------------------
// MAIN ENTRY POINT
// -----------------------------------------------------------------------------

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kReleaseMode) {
    await InAppWebViewController.setWebContentsDebuggingEnabled(true);
  }

  // Lock orientation
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Transparent status bar for modern look
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
    ),
  );

  runApp(const MyApp());
}

// -----------------------------------------------------------------------------
// APP ROOT & THEME
// -----------------------------------------------------------------------------

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lux Browser',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorSchemeSeed: const Color(0xFF1E293B), // Midnight Blue
        scaffoldBackgroundColor: const Color(0xFFF1F5F9), // Cloud White
        fontFamily: Platform.isIOS ? 'SF Pro Display' : 'Roboto',
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: ZoomPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          },
        ),
      ),
      home: const LandingPage(),
    );
  }
}

// -----------------------------------------------------------------------------
// HELPER: LUXURY BACKGROUND (Animated Blobs)
// -----------------------------------------------------------------------------

class LuxuryBackground extends StatelessWidget {
  const LuxuryBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Base Gradient
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFF8FAFC), // White
                Color(0xFFE2E8F0), // Slate 200
                Color(0xFFCBD5E1), // Slate 300
              ],
            ),
          ),
        ),
        // Decorative Orbs
        Positioned(
          top: -100,
          right: -100,
          child: _blurOrb(
            300,
            const Color(0xFF6366F1).withOpacity(0.15),
          ), // Indigo
        ),
        Positioned(
          bottom: -50,
          left: -50,
          child: _blurOrb(
            250,
            const Color(0xFFEC4899).withOpacity(0.15),
          ), // Pink
        ),
        Positioned(
          top: 200,
          left: -80,
          child: _blurOrb(
            150,
            const Color(0xFFF59E0B).withOpacity(0.1),
          ), // Amber
        ),
      ],
    );
  }

  Widget _blurOrb(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
        child: Container(color: Colors.transparent),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// HELPER: BOUNCY BUTTON ANIMATION
// -----------------------------------------------------------------------------

class BouncyButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const BouncyButton({super.key, required this.child, required this.onTap});

  @override
  State<BouncyButton> createState() => _BouncyButtonState();
}

class _BouncyButtonState extends State<BouncyButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final double _scaleTransformValue = 0.96;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.0,
      upperBound: 0.1,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        HapticFeedback.lightImpact();
        _controller.forward();
      },
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final scale = 1 - (_controller.value * (1 - _scaleTransformValue));
          return Transform.scale(scale: scale, child: widget.child);
        },
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// LANDING PAGE (Premium UI)
// -----------------------------------------------------------------------------

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const LuxuryBackground(),
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Premium Logo Container
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.8),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 30,
                            offset: const Offset(0, 15),
                          ),
                        ],
                      ),
                      child: ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          colors: [Color(0xFF0F172A), Color(0xFF334155)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ).createShader(bounds),
                        child: const Icon(
                          Icons.public,
                          size: 64,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 48),

                    // Title
                    Text(
                      "Welcome Back",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueGrey.shade800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Experience the web in luxury.",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.blueGrey.shade500,
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Premium Buttons
                    _buildPremiumButton(
                      context: context,
                      title: "YouTube",
                      subtitle: "Watch videos",
                      icon: Icons.play_arrow_rounded,
                      gradientColors: [Color(0xFFFF4B4B), Color(0xFFFF0000)],
                      url: "https://www.youtube.com",
                    ),
                    const SizedBox(height: 16),
                    _buildPremiumButton(
                      context: context,
                      title: "GitHub",
                      subtitle: "View repositories",
                      icon: Icons.code_rounded,
                      gradientColors: [Color(0xFF333333), Color(0xFF000000)],
                      url: "https://www.github.com",
                    ),
                    const SizedBox(height: 16),
                    _buildPremiumButton(
                      context: context,
                      title: "Start Browsing",
                      subtitle: "Search the web",
                      icon: Icons.search_rounded,
                      gradientColors: [Color(0xFF6366F1), Color(0xFF4F46E5)],
                      autoFocus: true,
                      isPrimary: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumButton({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> gradientColors,
    String? url,
    bool autoFocus = false,
    bool isPrimary = false,
  }) {
    return BouncyButton(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                ChromeHomeScreen(autoFocusKeyboard: autoFocus, initialUrl: url),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          color: isPrimary ? null : Colors.white,
          gradient: isPrimary
              ? LinearGradient(
                  colors: gradientColors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: isPrimary
                  ? gradientColors.last.withOpacity(0.3)
                  : Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
          border: isPrimary ? null : Border.all(color: Colors.white, width: 2),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isPrimary
                    ? Colors.white.withOpacity(0.2)
                    : gradientColors.first.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isPrimary ? Colors.white : gradientColors.first,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isPrimary ? Colors.white : Colors.black87,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: isPrimary
                        ? Colors.white.withOpacity(0.8)
                        : Colors.grey.shade500,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: isPrimary
                  ? Colors.white.withOpacity(0.5)
                  : Colors.grey.shade300,
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// MAIN BROWSER SCREEN
// -----------------------------------------------------------------------------

class ChromeHomeScreen extends StatefulWidget {
  final bool autoFocusKeyboard;
  final String? initialUrl;

  const ChromeHomeScreen({
    super.key,
    this.autoFocusKeyboard = false,
    this.initialUrl,
  });
  @override
  State<ChromeHomeScreen> createState() => _ChromeHomeScreenState();
}

class _ChromeHomeScreenState extends State<ChromeHomeScreen> {
  InAppWebViewController? webViewController;

  final TextEditingController userInputController = TextEditingController();
  final TextEditingController loadedUrlController = TextEditingController();
  late PullToRefreshController pullToRefreshController;

  // State variables
  double pageProgress = 0.0;
  bool isBookmarked = false;
  final FocusNode topSearchFocusNode = FocusNode();
  bool desktopMode = false;
  Key webViewKey = UniqueKey();
  String? lastUrl;

  // ------------------------- USER AGENTS -------------------------
  String get mobileUA {
    if (Platform.isIOS) {
      return 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) '
          'AppleWebKit/605.1.15 (KHTML, like Gecko) '
          'Version/17.0 Mobile/15E148 Safari/604.1';
    }
    return 'Mozilla/5.0 (Linux; Android 14; Pixel 7) '
        'AppleWebKit/537.36 (KHTML, like Gecko) '
        'Chrome/120.0.0.0 Mobile Safari/537.36';
  }

  String get desktopUA =>
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) '
      'AppleWebKit/537.36 (KHTML, like Gecko) '
      'Chrome/120.0.0.0 Safari/537.36';

  InAppWebViewSettings get webSettings => InAppWebViewSettings(
    userAgent: desktopMode ? desktopUA : mobileUA,
    javaScriptEnabled: true,
    thirdPartyCookiesEnabled: true,
    domStorageEnabled: true,
    databaseEnabled: true,
    supportZoom: true,
    useWideViewPort: desktopMode,
    loadWithOverviewMode: desktopMode,
    builtInZoomControls: desktopMode,
    displayZoomControls: false,
    mediaPlaybackRequiresUserGesture: false,
    allowsInlineMediaPlayback: true,
    useShouldOverrideUrlLoading: true,
    cacheEnabled: true,
    allowsBackForwardNavigationGestures: true,
    safeBrowsingEnabled: true,
    useHybridComposition: true,
    allowFileAccess: true,
    allowContentAccess: true,
  );

  // ------------------------- TOGGLE DESKTOP MODE -------------------------
  Future<void> toggleDesktopMode() async {
    if (webViewController == null) return;
    setState(() => desktopMode = !desktopMode);
    await webViewController!.setSettings(
      settings: InAppWebViewSettings(
        userAgent: desktopMode ? desktopUA : mobileUA,
      ),
    );
    final currentUrl = await webViewController!.getUrl();
    if (currentUrl != null) {
      await webViewController!.loadUrl(urlRequest: URLRequest(url: currentUrl));
    }
  }

  @override
  void initState() {
    super.initState();

    pullToRefreshController = PullToRefreshController(
      settings: PullToRefreshSettings(
        color: const Color(0xFF6366F1), // Indigo
        backgroundColor: Colors.white,
      ),
      onRefresh: () async {
        if (webViewController == null) {
          pullToRefreshController.endRefreshing();
          return;
        }
        if (Theme.of(context).platform == TargetPlatform.android) {
          webViewController!.reload();
        } else {
          final url = await webViewController!.getUrl();
          if (url != null) {
            webViewController!.loadUrl(urlRequest: URLRequest(url: url));
          }
        }
      },
    );

    if (widget.autoFocusKeyboard) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        FocusScope.of(context).requestFocus(topSearchFocusNode);
        SystemChannels.textInput.invokeMethod('TextInput.show');
      });
    }
  }

  // ------------------------- SEARCH LOGIC -------------------------
  void onSearch(String value) {
    final query = value.trim();
    if (query.isEmpty) return;

    String finalUrl;
    final uri = Uri.tryParse(query);
    final hasScheme = uri?.hasScheme ?? false;
    final looksLikeUrl =
        uri != null &&
        (hasScheme || (uri.host.isNotEmpty && uri.host.contains('.')));

    if (looksLikeUrl) {
      finalUrl = hasScheme ? query : 'https://$query';
    } else {
      finalUrl =
          'https://www.google.com/search?q=${Uri.encodeComponent(query)}';
    }

    webViewController?.loadUrl(urlRequest: URLRequest(url: WebUri(finalUrl)));
    loadedUrlController.text = finalUrl;
    userInputController.text = query;
    setState(() {});
  }

  @override
  void dispose() {
    topSearchFocusNode.dispose();
    userInputController.dispose();
    loadedUrlController.dispose();
    super.dispose();
  }

  // ------------------------- BACK HANDLER -------------------------
  Future<bool> _handleBackPressed() async {
    if (topSearchFocusNode.hasFocus) {
      topSearchFocusNode.unfocus();
      SystemChannels.textInput.invokeMethod('TextInput.hide');
      return false;
    }
    if (webViewController != null && await webViewController!.canGoBack()) {
      await webViewController!.goBack();
      return false;
    }
    Navigator.pop(context);
    return false;
  }

  // ------------------------- PROGRESS BAR (Premium Gradient) -------------------------
  Widget chromeProgressBar() {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 400),
      opacity: pageProgress < 1.0 ? 1.0 : 0.0, // fade out when fully loaded
      child: Container(
        height: 2,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(2),
          color: Colors.transparent,
        ),
        child: Stack(
          children: [
            // Background bar (subtle)
            Container(
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Main progress bar
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: MediaQuery.of(context).size.width * pageProgress,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.blueGrey.shade300,
                    const Color.fromARGB(255, 14, 152, 215),
                  ],
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Pushing animation inside progress bar
            if (pageProgress < 1.0)
              Positioned(
                left: MediaQuery.of(context).size.width * pageProgress - 40,
                child: SizedBox(
                  width: 40,
                  height: 4,
                  child: LinearProgressIndicator(
                    value: null, // indeterminate
                    backgroundColor: Colors.transparent,
                    valueColor: AlwaysStoppedAnimation(
                      Colors.white.withOpacity(0.6),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _handleBackPressed,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: SafeArea(
          child: Column(
            children: [
              // ---------------- HEADER SECTION (Glass Effect) ----------------
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(20),
                  ),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    // Padding(14) preserved strictly
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: TopSearchBar(
                        focusNode: topSearchFocusNode,
                        controller: userInputController,
                        onSearch: onSearch,
                      ),
                    ),
                    LoadedUrlBar(
                      url: loadedUrlController.text,
                      progress: pageProgress,
                      isBookmarked: isBookmarked,
                      desktopMode: desktopMode,
                      webViewController: webViewController,
                      onToggleBookmark: () {
                        HapticFeedback.selectionClick();
                        setState(() => isBookmarked = !isBookmarked);
                      },
                      onToggleDesktop: toggleDesktopMode,
                    ),
                    const SizedBox(height: 4),
                  ],
                ),
              ),

              chromeProgressBar(),

              // ---------------- WEBVIEW CONTENT ----------------
              Expanded(
                child: Container(
                  color: Colors.black,
                  child: InAppWebView(
                    key: webViewKey,
                    pullToRefreshController: pullToRefreshController,
                    initialUrlRequest: URLRequest(
                      url: WebUri(
                        lastUrl?.isNotEmpty == true
                            ? lastUrl!
                            : (widget.initialUrl ?? 'https://www.google.com'),
                      ),
                    ),
                    initialSettings: webSettings,
                    onCreateWindow: (controller, request) async {
                      webViewController?.loadUrl(
                        urlRequest: URLRequest(url: request.request.url),
                      );
                      return true;
                    },
                    onWebViewCreated: (controller) =>
                        webViewController = controller,
                    shouldOverrideUrlLoading: (controller, navigationAction) async {
                      final uri = navigationAction.request.url;
                      if (uri == null) return NavigationActionPolicy.CANCEL;

                      final urlString = uri.toString();
                      final externalSchemes = [
                        'tel',
                        'mailto',
                        'sms',
                        'market',
                        'intent',
                        'myapp',
                      ];

                      if (externalSchemes.contains(uri.scheme) ||
                          urlString.endsWith('.pdf') ||
                          urlString.endsWith('.apk') ||
                          urlString.endsWith('.zip')) {
                        final open = await _showExternalLinkDialog(
                          context,
                          urlString,
                        );

                        if (open == true) {
                          try {
                            Uri launchUri = uri;
                            if (uri.scheme == 'market' ||
                                uri.scheme == 'intent') {
                              final id = uri.queryParameters['id'] ?? '';
                              if (id.isNotEmpty) {
                                launchUri = Uri.parse(
                                  'https://play.google.com/store/apps/details?id=$id',
                                );
                              }
                            }
                            await launchUrl(
                              launchUri,
                              mode: LaunchMode.externalApplication,
                            );
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error: $e')),
                            );
                          }
                        }
                        return NavigationActionPolicy.CANCEL;
                      }

                      loadedUrlController.text = urlString;
                      setState(() {});
                      return NavigationActionPolicy.ALLOW;
                    },
                    onLoadStart: (controller, url) {
                      pageProgress = 0.01;
                      if (url != null)
                        loadedUrlController.text = url.toString();
                      setState(() {});
                    },
                    onProgressChanged: (controller, progressValue) {
                      final newProgress = progressValue / 100;
                      if ((newProgress - pageProgress).abs() > 0.05 ||
                          progressValue == 100) {
                        setState(() => pageProgress = newProgress);
                      }
                    },
                    onLoadStop: (controller, url) async {
                      if (!mounted) return;
                      pullToRefreshController.endRefreshing();
                      setState(() {
                        pageProgress = 1.0;
                        loadedUrlController.text = url?.toString() ?? '';
                        lastUrl = url?.toString();
                      });
                    },
                    onLoadError: (controller, url, code, message) async {
                      if (mounted) pullToRefreshController.endRefreshing();
                    },
                    onLoadHttpError:
                        (controller, url, statusCode, description) async {
                          if (mounted) pullToRefreshController.endRefreshing();
                        },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------- PREMIUM DIALOG -------------------------
  Future<bool?> _showExternalLinkDialog(
    BuildContext context,
    String urlString,
  ) {
    return showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) => Container(),
      transitionBuilder: (context, anim1, anim2, child) {
        return Transform.scale(
          scale: CurvedAnimation(
            parent: anim1,
            curve: Curves.easeOutBack,
          ).value,
          child: Opacity(
            opacity: anim1.value,
            child: AlertDialog(
              backgroundColor: Colors.white.withOpacity(0.95),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: BorderSide(color: Colors.grey.shade100),
              ),
              title: const Row(
                children: [
                  Icon(Icons.launch_rounded, color: Color(0xFF6366F1)),
                  SizedBox(width: 12),
                  Text(
                    'Leaving App',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('This link opens in an external application:'),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Text(
                      urlString,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blueGrey.shade700,
                        fontFamily: 'Courier',
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6366F1),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Open Link'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// -----------------------------------------------------------------------------
// UI COMPONENT: TOP SEARCH BAR (Strict 36px Height, Premium Look)
// -----------------------------------------------------------------------------

class TopSearchBar extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<String> onSearch;
  final FocusNode focusNode;

  const TopSearchBar({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onSearch,
  });

  @override
  State<TopSearchBar> createState() => _TopSearchBarState();
}

class _TopSearchBarState extends State<TopSearchBar>
    with SingleTickerProviderStateMixin {
  bool showClear = false;
  bool isFocused = false;
  late AnimationController animationController;
  late Animation<double> scaleAnimation;

  @override
  void initState() {
    super.initState();

    widget.focusNode.addListener(() {
      setState(() {
        isFocused = widget.focusNode.hasFocus;
        if (isFocused) {
          animationController.forward();
        } else {
          animationController.reverse();
        }
      });
    });

    widget.controller.addListener(() {
      final shouldShow = widget.controller.text.isNotEmpty;
      if (showClear != shouldShow) {
        setState(() => showClear = shouldShow);
      }
    });

    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );

    scaleAnimation = Tween<double>(begin: 1.0, end: 1.0).animate(
      CurvedAnimation(parent: animationController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: scaleAnimation.value,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            height: 36, // 🔴 STRICTLY ORIGINAL HEIGHT
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
            ), // 🔴 STRICTLY ORIGINAL PADDING
            decoration: BoxDecoration(
              color: isFocused ? Colors.white : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(
                12, // Slightly more rounded for luxury
              ),
              border: Border.all(
                color: isFocused
                    ? const Color(0xFF6366F1) // Indigo focus
                    : Colors.transparent,
                width: 1,
              ),
              boxShadow: isFocused
                  ? [
                      BoxShadow(
                        color: const Color(0xFF6366F1).withOpacity(0.15),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 2,
                        offset: const Offset(0, 1),
                      ),
                    ],
            ),
            child: Row(
              children: [
                // Animated Search Icon (Gold/Indigo)
                AnimatedScale(
                  scale: isFocused ? 1.1 : 1.0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    Icons.search_rounded,
                    size: 18, // 🔴 ORIGINAL ICON SIZE
                    color: isFocused
                        ? const Color(0xFF6366F1)
                        : Colors.blueGrey.shade400,
                  ),
                ),
                const SizedBox(width: 8),

                Expanded(
                  child: TextField(
                    controller: widget.controller,
                    focusNode: widget.focusNode,
                    onSubmitted: widget.onSearch,
                    textInputAction: TextInputAction.search,
                    style: TextStyle(
                      fontSize: 13, // 🔴 ORIGINAL FONT SIZE
                      fontWeight: FontWeight.w500,
                      color: Colors.blueGrey.shade900,
                      fontFamily: Platform.isIOS ? 'SF Pro Text' : null,
                    ),
                    decoration: InputDecoration(
                      hintText: "Search or enter website",
                      hintStyle: TextStyle(
                        fontSize: 12, // 🔴 ORIGINAL FONT SIZE
                        fontWeight: FontWeight.w400,
                        color: Colors.blueGrey.shade300,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    onTap: () {
                      if (widget.controller.text.isNotEmpty) {
                        widget.controller.selection = TextSelection(
                          baseOffset: 0,
                          extentOffset: widget.controller.text.length,
                        );
                      }
                    },
                  ),
                ),

                if (showClear)
                  InkWell(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      widget.controller.clear();
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        widget.focusNode.requestFocus();
                      });
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      margin: const EdgeInsets.only(right: 6),
                      decoration: BoxDecoration(
                        color: Colors.blueGrey.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),

                Icon(
                  Icons.mic_none_rounded,
                  size: 18,
                  color: Colors.blueGrey.shade400,
                ), // 🔴 ORIGINAL ICON SIZE
              ],
            ),
          ),
        );
      },
    );
  }
}

// -----------------------------------------------------------------------------
// UI COMPONENT: LOADED URL BAR (Strict 24px Height, Premium Look)
// -----------------------------------------------------------------------------

class LoadedUrlBar extends StatefulWidget {
  final String url;
  final double progress;
  final bool isBookmarked;
  final bool desktopMode;
  final VoidCallback onToggleBookmark;
  final VoidCallback onToggleDesktop;
  final InAppWebViewController? webViewController;

  const LoadedUrlBar({
    super.key,
    required this.url,
    required this.progress,
    required this.isBookmarked,
    required this.desktopMode,
    required this.onToggleBookmark,
    required this.onToggleDesktop,
    required this.webViewController,
  });

  @override
  State<LoadedUrlBar> createState() => _LoadedUrlBarState();
}

class _LoadedUrlBarState extends State<LoadedUrlBar> {
  String? get faviconUrl {
    try {
      final uri = Uri.parse(widget.url);
      if (uri.host.isNotEmpty) {
        return 'https://www.google.com/s2/favicons?sz=64&domain=${uri.host}';
      }
    } catch (_) {}
    return null;
  }

  ({IconData icon, Color color}) get securityStatus {
    try {
      final uri = Uri.parse(widget.url);
      if (uri.scheme == 'https') {
        return (icon: Icons.lock_rounded, color: const Color(0xFF10B981));
      }
      if (uri.scheme == 'http') {
        return (icon: Icons.lock_open_rounded, color: const Color(0xFFF59E0B));
      }
    } catch (_) {}
    return (icon: Icons.warning_amber_rounded, color: const Color(0xFFEF4444));
  }

  Widget _loadingFavicon() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.white,
      child: Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }

  Widget _defaultFavicon() {
    return Icon(Icons.public, size: 16, color: Colors.blueGrey.shade300);
  }

  @override
  Widget build(BuildContext context) {
    final status = securityStatus;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 24, // 🔴 STRICTLY ORIGINAL HEIGHT
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 4,
      ), // 🔴 STRICTLY ORIGINAL MARGIN
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
      ), // 🔴 STRICTLY ORIGINAL PADDING
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8), // Slightly more rounded
        border: Border.all(color: Colors.blueGrey.shade100, width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            status.icon,
            size: 14,
            color: status.color,
          ), // 🔴 ORIGINAL ICON SIZE
          const SizedBox(width: 8),

          // FAVICON
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              width: 16,
              height: 16, // 🔴 ORIGINAL SIZE
              child: widget.progress < 1.0
                  ? _loadingFavicon()
                  : (faviconUrl != null
                        ? Image.network(
                            faviconUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _defaultFavicon(),
                          )
                        : _defaultFavicon()),
            ),
          ),
          const SizedBox(width: 8),

          // URL TEXT
          Expanded(
            child: GestureDetector(
              onTap: () => _openUrlDialog(context),
              child: Text(
                widget.url.isEmpty ? 'Loading...' : widget.url,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12, // 🔴 ORIGINAL FONT SIZE
                  color: Colors.blueGrey.shade600,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Courier', // Tech feel
                ),
              ),
            ),
          ),

          // Desktop Indicator (Premium Badge)
          if (widget.desktopMode)
            Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFFDBEAFE)),
              ),
              child: const Text(
                'DESKTOP',
                style: TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF3B82F6),
                  letterSpacing: 0.5,
                ),
              ),
            ),

          // BOOKMARK
          InkWell(
            onTap: widget.onToggleBookmark,
            borderRadius: BorderRadius.circular(12),
            child: Icon(
              widget.isBookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              size: 18, // 🔴 ORIGINAL ICON SIZE
              color: widget.isBookmarked
                  ? const Color(0xFFF59E0B) // Amber for bookmarks
                  : Colors.blueGrey.shade300,
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------- PREMIUM DIALOG (Glass + Bounce) -------------------------
  Future<void> _openUrlDialog(BuildContext context) async {
    final controller = TextEditingController(text: widget.url);
    bool dialogBookmark = widget.isBookmarked;

    await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) => Container(),
      transitionBuilder: (context, anim1, anim2, child) {
        return Transform.scale(
          scale: CurvedAnimation(parent: anim1, curve: Curves.elasticOut).value,
          child: Opacity(
            opacity: anim1.value,
            child: Dialog(
              backgroundColor: Colors.transparent,
              elevation: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Settings',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: controller,
                      style: const TextStyle(fontSize: 14),
                      decoration: InputDecoration(
                        labelText: 'URL',
                        filled: true,
                        fillColor: Colors.grey.shade50,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        prefixIcon: const Icon(Icons.link_rounded),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      alignment: WrapAlignment.center,
                      children: [
                        _action(
                          Icons.arrow_forward_rounded,
                          'Go',
                          const Color(0xFF3B82F6),
                          () {
                            widget.webViewController?.loadUrl(
                              urlRequest: URLRequest(
                                url: WebUri(controller.text),
                              ),
                            );
                            Navigator.pop(context);
                          },
                        ),
                        _action(
                          dialogBookmark
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          'Save',
                          const Color(0xFFF59E0B),
                          () {
                            setState(() => dialogBookmark = !dialogBookmark);
                            widget.onToggleBookmark();
                          },
                        ),
                        _action(
                          widget.desktopMode
                              ? Icons.smartphone_rounded
                              : Icons.desktop_windows_rounded,
                          widget.desktopMode ? 'Mobile' : 'Desktop',
                          const Color(0xFF8B5CF6),
                          widget.onToggleDesktop,
                        ),
                        _action(
                          Icons.ios_share_rounded,
                          'Share',
                          const Color(0xFF10B981),
                          () async {
                            await Share.share(controller.text);
                            Navigator.pop(context);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _action(IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.blueGrey.shade700,
            ),
          ),
        ],
      ),
    );
  }
}
