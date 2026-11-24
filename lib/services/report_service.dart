import 'package:firebase_database/firebase_database.dart';
import '../models/report_model.dart';
import 'database_provider.dart';

/// Writes reports/{newId}. Throws a StateError with a readable message if invalid.
Future<void> submitReport(ReportModel r) async {
  final error = validateReport(
    reason: r.reason,
    reporterUid: r.reporterUid,
    reportedUid: r.reportedUid,
  );
  if (error != null) throw StateError(error);

  await database.ref('reports').push().set({
    'sessionId': r.sessionId,
    'reporterUid': r.reporterUid,
    'reportedUid': r.reportedUid,
    'reason': r.reason,
    'createdAt': ServerValue.timestamp,
  });
}
