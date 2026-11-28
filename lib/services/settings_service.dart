import 'database_provider.dart';

// "Allow quick messages" setting: only the starting value of the existing
// per-session FR5 switch. Off unless the user turns it on, so FR5 stays opt-in.
String _path(String uid) => 'users/$uid/settings/quickDefault';

Future<bool> quickDefault(String uid) async =>
    (await database.ref(_path(uid)).get()).value == true;

Future<void> setQuickDefault(String uid, bool on) =>
    database.ref(_path(uid)).set(on);
