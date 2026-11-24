// PURE Dart: no Firebase.

const reportReasons = [
  'Inappropriate behaviour',
  'Not studying',
  'Spam',
  'Other',
];

class ReportModel {
  final String sessionId;
  final String reporterUid;
  final String reportedUid;
  final String reason;

  ReportModel({
    required this.sessionId,
    required this.reporterUid,
    required this.reportedUid,
    required this.reason,
  });
}

/// Returns an error message, or null when the report is valid.
String? validateReport({
  required String? reason,
  required String? reporterUid,
  required String? reportedUid,
}) {
  if (reason == null || reason.isEmpty) return 'Please choose a reason.';
  if (!reportReasons.contains(reason)) return 'Unknown reason.';
  if (reporterUid == null || reporterUid.isEmpty) return 'Not signed in.';
  if (reportedUid == null || reportedUid.isEmpty) return 'No partner to report.';
  if (reporterUid == reportedUid) return 'You cannot report yourself.';
  return null;
}
