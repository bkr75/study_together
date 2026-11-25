import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'screens/main_tabs.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // Wait for Firebase to restore the saved login (on web this is async), so a
  // signed-in account goes straight to the app and never gets a new guest.
  final user = await FirebaseAuth.instance.authStateChanges().first;
  runApp(MyApp(signedIn: user != null && !user.isAnonymous));
}

class MyApp extends StatelessWidget {
  final bool signedIn;
  const MyApp({super.key, required this.signedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: appTheme(),
      home: signedIn ? const MainTabs() : const WelcomeScreen(),
    );
  }
}
