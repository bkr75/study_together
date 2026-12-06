/**
 * Builds the Study Together UAT form (18 tasks) from docs/uat_tester_sheet.md.
 * Generated from the same task list as the sheet, so the two always match.
 *
 * HOW TO USE (2 minutes):
 *  1. Go to script.google.com > New project, delete the sample code, paste this whole file.
 *  2. Choose the function createUatForm in the top bar and press Run (allow access when asked).
 *  3. Open View > Logs: it prints three links. "Share with testers" is the one for the invitation.
 *  4. One response = one tester. Pass/Fail is the Status, "What really happened" is the Actual result.
 *     Answer a task only after it is really done; nothing is filled in for you.
 * Run it ONCE. Running it again creates a second form (delete the old one in Google Drive).
 */
function createUatForm() {
  var form = FormApp.create('Study Together - UAT tester sheet');
  form.setDescription(
    'Android only. About 60 minutes. Use Custom 5 / 1 x 1 for the pair tasks; both testers must choose ' +
    'the same settings. For each task choose Pass if the real result matched the expected result, ' +
    'Fail if it did not, Not done if you could not try it, and write what really happened. ' +
    'Your answers are used in a university final year project; you are named only by a pseudonym.');
  form.setProgressBar(true);
  form.setShowLinkToRespondAgain(false);
  form.setConfirmationMessage('Thank you very much for taking part in the test.');

  // 1. Participant details + consent
  form.addSectionHeaderItem().setTitle('1. Participant details');
  [
    ['Pseudonym used in the report (for example Tester 1)', true],
    ['University / course / year', true],
    ['Phone model and Android version', true],
    ['Partner pseudonym(s)', false],
    ['Contact (email or phone) - for verification by the examiners only', true],
    ['Date, start time and end time', true]
  ].forEach(function (f) {
    form.addTextItem().setTitle(f[0]).setRequired(f[1]);
  });
  form.addMultipleChoiceItem().setTitle('Tester letter')
    .setChoiceValues(['A', 'B', 'C']).setRequired(true);
  form.addMultipleChoiceItem().setTitle('Age range')
    .setChoiceValues(['18-20', '21-23', '24-26', '27 or older']).setRequired(true);
  form.addMultipleChoiceItem().setTitle('Are you a university student?')
    .setChoiceValues(['Yes', 'No']).setRequired(true);
  var consent = form.addMultipleChoiceItem()
    .setTitle('Consent: I take part voluntarily and can stop at any time; my contact details may be checked by the examiners for verification only; I am named only by a pseudonym in the report.')
    .setRequired(true);
  consent.setChoices([
    consent.createChoice('I agree'),
    consent.createChoice('I do not agree', FormApp.PageNavigationType.SUBMIT)
  ]);

  // 2. Tasks: [section, number, task, expected]
  var tasks = [
    ["A. Alone (each tester, as a guest)", 1, "Open the app and tap \"Continue as guest\". On Home tap \"Custom\" and choose 5 / 1 / 1", "Your lamp lights and Home opens; the pill shows 5/1 x1 and the lamp panel shows the same settings"],
    ["A. Alone (each tester, as a guest)", 2, "Tap \"Light your lamp\", then tap Cancel on the waiting screen", "You return to Home and are not matched"],
    ["B. Account (each tester, with an email you can open)", 3, "Profile > Create account. Type a nickname and your email. Type one password and a DIFFERENT one in \"Confirm password\", then fix it and create the account", "First \"Passwords do not match\" and no account is made; then \"Check your email\" opens and shows your address"],
    ["B. Account (each tester, with an email you can open)", 4, "Tap \"I've opened the link\" BEFORE opening the email. Then open the link in the email (look in spam too) and return to the app", "First \"Not confirmed yet\"; after the link \"You're all set!\" and Home; your nickname shows on Profile"],
    ["C. First session together (two testers, same settings)", 5, "Both testers keep Custom 5 / 1 / 1 and tap \"Light your lamp\" (one first, the other a few seconds later). Watch the 3-2-1 and the timer", "The first tester sees \"Someone sat down beside you.\"; both sessions open with the 3-2-1; both phones show (almost) the same remaining time; each sees the other's lamp and nickname with a status"],
    ["C. First session together (two testers, same settings)", 6, "During focus one tester leaves the app for 30 seconds, then returns", "After about 10 s the other phone shows that lamp flickering and \"Away from the app\"; on return it is lit again and the tester sees \"Your lamp flickered...\""],
    ["C. First session together (two testers, same settings)", 7, "Both turn on \"Quick messages\"; one sends a message", "The other phone shows the message for about 4 s; a second tap within 10 s is not possible"],
    ["C. First session together (two testers, same settings)", 8, "Wait for the break and then for the end of the session", "Both phones show \"Breathe in 4\" and change at the same moment; at the end the Summary opens on both: \"You and ... kept your lamps lit for 5 min.\""],
    ["C. First session together (two testers, same settings)", 9, "On Summary choose \"How did it go?\", send one thank-you, then tap \"Share your night\"", "A star rises; the other tester sees \"... sent you\" within a few seconds; each can be done only once; the share sheet opens with a picture that shows no partner name"],
    ["C. First session together (two testers, same settings)", 10, "On Summary tap \"Add <name> as a friend\". The other tester accepts (the card says \"would like to study with you again\" > Accept, or the request on the Friends tab)", "The card says \"Request sent\"; after accepting, both see each other under \"Friends\" with status and streak. (Another way to add a friend: the + button and the friend code)"],
    ["C. First session together (two testers, same settings)", 11, "Go to Home, then open Journey and Profile", "The session is listed as Completed; the streak, a star and \"Together\" show"],
    ["D. Friends (the two testers who became friends in task 10)", 12, "Tester A opens Friends > Everyone and taps \"Show me\" (confirm). Tester B opens Everyone and taps A", "A is listed; A's profile shows streak, totals and the last 7 days, never an email; A can tap \"Hide me\" and disappears from the list"],
    ["D. Friends (the two testers who became friends in task 10)", 13, "On your friend's profile tap \"Set a weekly goal\" and pick 3", "Both phones show the same \"Weekly pact\": \"1 of 3 this week\" with one lamp lit (the session of task 8 counts)"],
    ["D. Friends (the two testers who became friends in task 10)", 14, "A taps \"Invite to study\" on B's profile and picks 15 / 3. B (on any tab) taps \"Study together\" on the banner. Then A taps \"End session\" and confirms", "The same session opens on both phones; A sees \"Session ended early\"; B sees \"...'s lamp went out. Yours is still lit.\" with \"Light your lamp again\" and \"Back to home\""],
    ["E. Report (the same pair)", 15, "Start a new pair session (Custom 5 / 1 / 1). One tester of the pair taps \"Report a problem\", picks a reason and sends (agree first that it is only a test)", "The reporter sees \"Thanks for letting us know\" and the session ends; the other tester sees the partner-left dialog"],
    ["F. Study hall (all three testers at the same time)", 16, "All three testers choose Custom 5 / 1 / 1 and tap \"Hall\" one after the other. Watch the waiting screen. When the session opens, one tester taps \"Leave the hall\" and confirms", "Each waiting screen shows \"N of 3 here\" and a lamp lights as a student sits down; when the third taps, all three open the same session with three lamps and the same timer; the leaver's lamp goes out on the other two phones and they carry on"],
    ["G. Finish (each tester)", 17, "Settings > Sign out, then sign in again with the same email and password", "Welcome opens; after signing in the same history, friends and streak appear"],
    ["G. Finish (each tester)", 18, "Settings > Privacy & data > Delete my data (enter the password)", "Welcome opens; signing in with that email no longer works"]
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
  ["Ease of use", "Clarity of the partner status", "The timer (clear and in sync)", "Studying beside someone helped me focus", "Friends, invites and the weekly goal were easy to use", "The study hall (three students) was clear and easy to use", "I would use this app again"].forEach(function (q) {
    form.addScaleItem().setTitle(q).setBounds(1, 5).setLabels('Very poor', 'Very good').setRequired(true);
  });
  form.addCheckboxItem().setTitle('Which new feature did you like most?')
    .setChoiceValues(["Study again (becoming friends after a session)", "Weekly goal with a friend", "Study hall (three students)", "Friends and invites", "None of them"]);
  ["What did you like?", "What was confusing or needs improvement?", "What would you add?", "The app has no chat; only an optional set of preset quick messages. Is that enough?"].forEach(function (q) {
    form.addParagraphTextItem().setTitle(q);
  });

  // Collect the answers in a linked Sheet for the report tables
  var ss = SpreadsheetApp.create('Study Together - UAT responses');
  form.setDestination(FormApp.DestinationType.SPREADSHEET, ss.getId());

  Logger.log('Edit the form: ' + form.getEditUrl());
  Logger.log('Share with testers: ' + form.getPublishedUrl());
  Logger.log('Responses sheet: ' + ss.getUrl());
}
