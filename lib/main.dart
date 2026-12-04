import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'screens/intro_screen.dart';
import 'screens/main_tabs.dart';
import 'screens/verify_email_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/auth_service.dart';
import 'services/database_provider.dart';
import 'services/lamp_color.dart';
import 'services/motion_settings.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Testing only: `flutter run --dart-define=EMULATORS=true` talks to the
  // local Firebase emulators (docs/report_notes.md, Phase 11), never to the
  // real database. Off in every normal build.
  if (const bool.fromEnvironment('EMULATORS')) {
    await FirebaseAuth.instance.useAuthEmulator('localhost', 9099);
    database.useDatabaseEmulator('localhost', 9000);
  }
  // Wait for Firebase to restore the saved login (on web this is async), so a
  // signed-in account goes straight to the app and never gets a new guest.
  var user = await FirebaseAuth.instance.authStateChanges().first;
  // The saved login may be out of date (the link was opened since), so an
  // unconfirmed account asks Firebase again. Offline: stays unconfirmed.
  if (user != null && !user.isAnonymous && !user.emailVerified) {
    await reloadUser();
    user = FirebaseAuth.instance.currentUser;
  }
  await loadReduceMotion(); // local "Reduce motion" switch
  await loadLampHue(); // local "Lamp colour", before the first frame

  runApp(
    MyApp(
      signedIn: user != null && !user.isAnonymous,
      unconfirmedEmail: user != null && !user.isAnonymous && !user.emailVerified
          ? (user.email ?? '')
          : null,
    ),
  );
}

class MyApp extends StatefulWidget {
  final bool signedIn;

  /// Set while an email account is not confirmed: it opens on "Check your
  /// email" instead of Home (DESIGN.md 27).
  final String? unconfirmedEmail;
  const MyApp({super.key, required this.signedIn, this.unconfirmedEmail});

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
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        overscroll: false,
        physics: const ClampingScrollPhysics(),
      ),
      // The opening moment first (DESIGN.md 22), then the real start.
      home: IntroScreen(
        next: widget.unconfirmedEmail != null
            ? VerifyEmailScreen(email: widget.unconfirmedEmail!)
            : widget.signedIn
            ? const MainTabs()
            : const WelcomeScreen(),
      ),
    );
  }
}
