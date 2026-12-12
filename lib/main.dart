import 'dart:async';
import 'package:flutter/material.dart';
import 'screens/auth_screens.dart';
import 'screens/home_screen.dart';
import 'store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Load existing missions, XP, and judgment records without clearing them.
  final store = await MiRoomStore.load();
  // UX requirement: show the sign-in screen after onboarding on every launch.
  // logout() only clears the saved sign-in flag (and selected bottom tab).
  // It does not reset tasks, missions, judgments, XP, or profile details.
  await store.logout();
  runApp(MiRoomApp(store: store));
}

class MiRoomApp extends StatelessWidget {
  const MiRoomApp({super.key, required this.store});
  final MiRoomStore store;

  @override
  Widget build(BuildContext context) {
    // Keep MaterialApp and Navigator mounted while app data changes.
    return MaterialApp(
      title: 'MI+ROOM',
      debugShowCheckedModeBanner: false,
      theme: miRoomTheme(),
      home: _EntryFlow(store: store),
    );
  }
}

class _EntryFlow extends StatefulWidget {
  const _EntryFlow({required this.store});
  final MiRoomStore store;

  @override
  State<_EntryFlow> createState() => _EntryFlowState();
}

class _EntryFlowState extends State<_EntryFlow> {
  Timer? _splashTimer;
  bool _isSplashVisible = true;
  // Show all three onboarding pages on every fresh app launch.
  bool _isOnboardingVisible = true;
  late bool _signedIn;

  @override
  void initState() {
    super.initState();
    _signedIn = widget.store.signedIn;
    widget.store.addListener(_onStoreChanged);
    _splashTimer = Timer(const Duration(milliseconds: 15000), () {
      if (mounted) setState(() => _isSplashVisible = false);
    });
  }

  void _onStoreChanged() {
    if (!mounted) return;
    final signedIn = widget.store.signedIn;
    if (signedIn != _signedIn) {
      setState(() => _signedIn = signedIn);
    }
  }

  @override
  void didUpdateWidget(covariant _EntryFlow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store) {
      oldWidget.store.removeListener(_onStoreChanged);
      widget.store.addListener(_onStoreChanged);
      _signedIn = widget.store.signedIn;
    }
  }

  void _finishOnboarding() {
    if (!mounted) return;
    setState(() => _isOnboardingVisible = false);
    // Retain the saved first-time onboarding flag; login remains required.
    if (!widget.store.onboarded) {
      widget.store.finishOnboarding();
    }
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    widget.store.removeListener(_onStoreChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isSplashVisible) return const _LogoSplashScreen();
    if (_isOnboardingVisible) {
      return OnboardingScreen(
        store: widget.store,
        onFinished: _finishOnboarding,
      );
    }
    if (!_signedIn) return AuthScreen(store: widget.store);
    return HomeShell(store: widget.store);
  }
}

class _LogoSplashScreen extends StatefulWidget {
  const _LogoSplashScreen();

  @override
  State<_LogoSplashScreen> createState() => _LogoSplashScreenState();
}

class _LogoSplashScreenState extends State<_LogoSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation;
  late final Animation<double> _opacity;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _animation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    _opacity = CurvedAnimation(parent: _animation, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.93, end: 1.0).animate(
      CurvedAnimation(parent: _animation, curve: Curves.easeOutCubic),
    );
    _animation.forward();
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final availableWidth = MediaQuery.sizeOf(context).width - 48;
    final logoWidth = availableWidth < 310 ? availableWidth : 310.0;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F2FE),
      body: SafeArea(
        child: Center(
          child: FadeTransition(
            opacity: _opacity,
            child: ScaleTransition(
              scale: _scale,
              child: Image.asset(
                'assets/images/logo.png',
                width: logoWidth,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
                semanticLabel: 'MI+ROOM 로고',
              ),
            ),
          ),
        ),
      ),
    );
  }
}
