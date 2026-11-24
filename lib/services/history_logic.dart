// PURE Dart: no Firebase.

/// True when I am still in the session but my partner left (or the session was
/// ended): then I get an "ended early" history entry. A normal finish
/// ("completed") is saved elsewhere as completed: true and never counts.
bool shouldSaveEndedEarly(String? status, String? partnerState) =>
    status != 'completed' && (status == 'ended' || partnerState == 'ended');
