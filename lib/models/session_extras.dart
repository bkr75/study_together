// PURE Dart. Fixed lists for the intent / check-in / kudos loop (DESIGN.md
// 6 and 9; CLAUDE.md section 5). Only these ids are ever stored; the text is
// drawn from these tables on each phone, so nobody can type free text.

/// "What are you working on?" (Home, optional). Shown under the lamps.
const intentLabels = {
  'revise': 'Revise',
  'practice': 'Practice',
  'write': 'Write',
  'read': 'Read',
  'code': 'Code',
  'other': 'Other',
};

/// "How did it go?" (Summary, once, only for me).
const outcomeLabels = {
  'finished': 'Finished it',
  'progress': 'Made progress',
  'not_today': 'Not today',
};

/// A thank-you to the partner (Summary, once). The partner sees it.
const kudosLabels = {
  'steady': 'Steady company',
  'thanks': 'Thanks for studying with me',
  'great': 'Great focus',
};

bool isIntent(Object? v) => v is String && intentLabels.containsKey(v);
bool isOutcome(Object? v) => v is String && outcomeLabels.containsKey(v);
bool isKudos(Object? v) => v is String && kudosLabels.containsKey(v);

/// Keeps only the valid entries of a per-uid map from the database
/// (sessions/{id}/intents, outcomes or kudos), so a bad value is ignored
/// instead of crashing a screen.
Map<String, String> validPerUid(Object? raw, bool Function(Object?) valid) => {
  if (raw is Map)
    for (final e in raw.entries)
      if (e.key is String && valid(e.value)) e.key as String: e.value as String,
};
