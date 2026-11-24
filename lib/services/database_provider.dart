import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

// Our database is in Singapore, so the default (US) URL would not work.
const databaseUrl =
    'https://study-together-fyp-default-rtdb.asia-southeast1.firebasedatabase.app';

/// The one FirebaseDatabase instance used everywhere (top-level finals are lazy,
/// so this is created on first use, after Firebase.initializeApp).
final FirebaseDatabase database = FirebaseDatabase.instanceFor(
  app: Firebase.app(),
  databaseURL: databaseUrl,
);
