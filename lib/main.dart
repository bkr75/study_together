import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'screens/intro_screen.dart';
import 'screens/main_tabs.dart';
import 'screens/welcome_screen.dart';
import 'services/lamp_color.dart';
import 'services/motion_settings.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // Wait for Firebase to restore the saved login (on web this is async), so a
  // signed-in account goes straight to the app and never gets a new guest.
  final user = await FirebaseAuth.instance.authStateChanges().first;
  await loadReduceMotion(); // local "Reduce motion" switch
  await loadLampHue(); // local "Lamp colour", before the first frame

  runApp(MyApp(signedIn: user != null && !user.isAnonymous));
}

class MyApp extends StatefulWidget {
  final bool signedIn;
  const MyApp({super.key, required this.signedIn});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    lampHue.addListener(_recolour);
  }

  @override
  void dispose() {
    lampHue.removeListener(_recolour);
    super.dispose();
  }

  /// A new lamp colour: rebuild the theme AND every widget that reads
  /// AppColors.lamp directly. Marking each element dirty keeps all state
  /// (the open screen, scroll positions, a running session).
  void _recolour() {
    setState(() {});
    void mark(Element e) {
      e.markNeedsBuild();
      e.visitChildren(mark);
    }

    (context as Element).visitChildren(mark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // The whole app is the room at night (DESIGN.md 15): every screen,
      // including Settings and the account screens, uses the ink theme.
      theme: inkTheme(),
      // No Android "stretch" overscroll anywhere: it stretched the whole
      // Profile/Home/History content. Clamping stops scrolling at the edges.
      scrollBehavior: const MaterialScrollBehavior()
          .copyWith(overscroll: false, physics: const ClampingScrollPhysics()),
      // The opening moment first (DESIGN.md 22), then the real start.
      home: IntroScreen(
        next: widget.signedIn ? const MainTabs() : const WelcomeScreen(),
      ),
    );
  }
}
