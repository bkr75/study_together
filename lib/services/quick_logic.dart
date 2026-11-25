// PURE Dart: no Firebase. Decisions for the optional quick messages (FR5).
import '../models/quick_messages.dart';

/// Minimum time between two messages from the same user.
const quickCooldownMs = 10000;

/// Sending needs BOTH users opted in, and at least 10 s since my last send.
/// Exactly 10 s later is allowed. lastSentMs is null if I have not sent yet.
bool canSendQuick(
  bool myEnabled,
  bool partnerEnabled,
  int? lastSentMs,
  int nowMs,
) {
  if (!myEnabled || !partnerEnabled) return false;
  return lastSentMs == null || nowMs - lastSentMs >= quickCooldownMs;
}

/// Only codes from the fixed list are valid (the database rules check the same list).
bool isAllowedCode(String? code) => quickMessages.containsKey(code);

/// Show a partner message only if I opted in and it is newer than the last one
/// I already handled. A null ts means there is no message.
bool shouldShowMessage(bool myEnabled, int? messageTs, int? lastShownTs) {
  if (!myEnabled || messageTs == null) return false;
  return lastShownTs == null || messageTs > lastShownTs;
}
