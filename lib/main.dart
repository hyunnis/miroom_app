import 'package:flutter/material.dart';
import 'screens/auth_screens.dart';
import 'screens/home_screen.dart';
import 'store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final store = await MiRoomStore.load();

  // 개발 중에는 매번 온보딩부터 시작!
  store.onboarded = false;
  store.signedIn = false;

  runApp(MiRoomApp(store: store));
}

class MiRoomApp extends StatelessWidget {
  const MiRoomApp({super.key, required this.store});
  final MiRoomStore store;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: store,
        builder: (context, _) => MaterialApp(
          title: 'MI+ROOM',
          debugShowCheckedModeBanner: false,
          theme: miRoomTheme(),
          home: !store.onboarded
              ? OnboardingScreen(store: store)
              : !store.signedIn
                  ? AuthScreen(store: store)
                  : HomeShell(store: store),
        ),
      );
}
