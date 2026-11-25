/// The only messages a user can send (FR5). A fixed list: no free text.
/// The database stores the code; each phone maps it to the display text.
const quickMessages = <String, String>{
  'good_luck': 'Good luck!',
  'nice_work': 'Nice work!',
  'stay_focused': 'Stay focused!',
  'break_time': 'Time for a break?',
  'thanks': 'Thanks for studying with me',
};

/// The latest quick message of one user: sessions/{id}/quick/{uid}.
class QuickMessage {
  final String code;
  final int ts; // server timestamp in ms
  QuickMessage(this.code, this.ts);
}
