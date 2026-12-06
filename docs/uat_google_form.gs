/**
 * Builds the Study Together UAT form from docs/uat_tester_sheet.md.
 * How to use: script.google.com > New project > paste this file > Run `createUatForm`
 * (allow access) > open the link printed in View > Logs. One response = one tester.
 * The observer (or the tester) fills it in; "What really happened" is the Actual result,
 * Pass/Fail is the Status. Leave nothing invented: answer only after the task is done.
 */
function createUatForm() {
  var form = FormApp.create('Study Together - UAT tester sheet');
  form.setDescription(
    'Android only. Use Custom 5 / 1 x 1 for the pair tasks; both testers must choose the same ' +
    'settings. For each task choose Pass if the real result matched the expected result, ' +
    'otherwise Fail, and write what really happened.');
  form.setProgressBar(true);

  // 1. Participant details + consent
  form.addSectionHeaderItem().setTitle('1. Participant details');
  [
    ['Pseudonym used in the report (for example Tester 1)', true],
    ['University / course / year', true],
    ['Phone model and Android version', true],
    ['Partner pseudonym', false],
    ['Contact (email or phone) - for verification by the examiners only', true],
    ['Date, start time and end time', true],
    ['Recording link (if recorded)', false]
  ].forEach(function (f) {
    form.addTextItem().setTitle(f[0]).setRequired(f[1]);
  });
  form.addMultipleChoiceItem().setTitle('Are you a university student?')
    .setChoiceValues(['Yes', 'No']).setRequired(true);
  form.addCheckboxItem().setTitle('Consent')
    .setChoiceValues([
      'I agree to take part (voluntary, I can stop at any time)',
      'I agree to the meeting being recorded (or photographed)',
      'I agree that my details may be checked by the examiners for verification only'
    ]).setRequired(true);

  // 2. Tasks: [section, number, task, expected]
  var tasks = [
    ['A. Alone', 1, 'Open the app and tap "Continue as guest"', 'Your lamp lights and Home opens'],
    ['A. Alone', 2, 'Pick a length; then tap "Custom" and choose 5 / 1 / 1', 'The pill shows your choice and the lamp panel shows the same'],
    ['A. Alone', 3, 'Tap "Light your lamp", then Cancel on the waiting screen', 'You return home and are not matched'],
    ['B. First session together', 4, 'Both tap "Light your lamp" (one first, the other a few seconds later)', 'The first tester sees "Someone sat down beside you." and both sessions open'],
    ['B. First session together', 5, 'Watch the 3-2-1 and the timer', 'Both phones show (almost) the same remaining time'],
    ['B. First session together', 6, "Look at your partner's lamp and name", 'Status is shown under each lamp; a guest partner is "Anonymous student"'],
    ['B. First session together', 7, 'One tester leaves the app for 30 seconds during focus, then returns', 'After about 10 s the other phone shows that lamp flickering and "Away from the app"; on return it is lit again and the tester sees "Your lamp flickered..."'],
    ['B. First session together', 8, 'Both turn on "Quick messages", one sends a message', 'The other phone shows the message for about 4 s; a second tap within 10 s is not possible'],
    ['B. First session together', 9, 'Wait for the break', 'Both phones show "Breathe in 4" and the lights change at the same moment'],
    ['B. First session together', 10, 'Let the session finish', 'Summary opens on both phones: "You and ... kept your lamps lit for ..."'],
    ['B. First session together', 11, 'On Summary: choose "How did it go?" and send one thank-you', 'A star rises; the partner sees "... sent you" within a few seconds; each can be done only once'],
    ['B. First session together', 12, 'Tap "Share your night"', 'The share sheet opens with a picture; no partner name on it'],
    ['B. First session together', 13, 'Go home and open Journey and Profile', 'The session is listed as completed; the streak and a star show'],
    ['C. Second session: ending early', 14, 'Start a new pair session. Tester A taps "End session" and confirms', 'A sees "Session ended early". B\'s partner lamp fades, then "...\'s lamp went out. Yours is still lit." with "Light your lamp again" and "Back to home"'],
    ['D. Third session: report', 15, 'Start a pair session. Tester A taps "Report a problem", picks a reason and sends', 'A sees "Thanks for letting us know" and the session ends for A; B sees the partner-left dialog'],
    ['E. Account (one tester at a time)', 16, 'Profile > Create account. First type two different passwords', '"Passwords do not match" and no account is made'],
    ['E. Account (one tester at a time)', 17, 'Type the same password twice and create the account', '"Check your email" opens and shows your address'],
    ['E. Account (one tester at a time)', 18, 'Tap "I\'ve opened the link" BEFORE opening the email', '"Not confirmed yet"'],
    ['E. Account (one tester at a time)', 19, 'Open the link in the email, return to the app', '"You\'re all set!" and Home; your history and streak are still there'],
    ['E. Account (one tester at a time)', 20, 'Settings > Sign out, then sign in with the same email', 'The same history and streak appear'],
    ['E. Account (one tester at a time)', 21, 'Settings > Privacy & data > Delete my data (enter the password)', 'Welcome opens; signing in with that email no longer works'],
    ['F. Friends (both testers, with accounts)', 22, "Tester B taps + on the Friends tab, types Tester A's friend code and sends a request; A accepts", 'Both see each other under "Friends" with status and streak'],
    ['F. Friends (both testers, with accounts)', 23, 'A opens Everyone and taps "Show me"; B opens Everyone and taps A', "A is listed; A's profile shows streak, totals and the last 7 days, but no email"],
    ['F. Friends (both testers, with accounts)', 24, 'A invites B to study (15 / 3); B taps "Study together" on the banner', 'The same session opens on both phones with the timer in sync'],
    ['F. Friends (both testers, with accounts)', 25, 'After a session you were matched into (not friends), tap "Add <name> as a friend" on the summary; the other accepts', 'Both see each other under "Friends"'],
    ['F. Friends (both testers, with accounts)', 26, "On a friend's profile tap \"Set a weekly goal\" and pick 3; finish one session together", 'Both phones show the same "1 of 3 this week"'],
    ['F. Friends (both testers, with accounts)', 27, 'Three testers: same length on Home, all tap "Hall"; one leaves during the session', "All three sit in one session with three lamps; the leaver's lamp goes out for the others and they carry on"]
  ];
  var lastSection = '';
  tasks.forEach(function (t) {
    if (t[0] !== lastSection) {
      form.addPageBreakItem().setTitle('2. Tasks - ' + t[0]);
      lastSection = t[0];
    }
    form.addMultipleChoiceItem()
      .setTitle('Task ' + t[1] + ': ' + t[2])
      .setHelpText('Expected result: ' + t[3])
      .setChoiceValues(['Pass', 'Fail', 'Not done'])
      .setRequired(true);
    form.addParagraphTextItem().setTitle('Task ' + t[1] + ' - What really happened (actual result)');
  });

  // 3. Feedback
  form.addPageBreakItem().setTitle('3. Feedback');
  ['Ease of use', 'Clarity of the partner status', 'The timer (clear and in sync)',
   'Studying beside someone helped me focus', 'I would use this app again'
  ].forEach(function (q) {
    form.addScaleItem().setTitle(q).setBounds(1, 5).setLabels('Very poor', 'Very good').setRequired(true);
  });
  ['What did you like?', 'What was confusing or needs improvement?', 'What would you add?',
   'The app has no chat; only an optional set of preset quick messages. Is that enough?'
  ].forEach(function (q) {
    form.addParagraphTextItem().setTitle(q);
  });

  // Collect answers in a linked Sheet for the report table
  var ss = SpreadsheetApp.create('Study Together - UAT responses');
  form.setDestination(FormApp.DestinationType.SPREADSHEET, ss.getId());

  Logger.log('Edit: ' + form.getEditUrl());
  Logger.log('Share with testers: ' + form.getPublishedUrl());
  Logger.log('Responses sheet: ' + ss.getUrl());
}
