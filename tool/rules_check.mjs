// Checks database.rules.json (Friends page, Phase 11) on the LOCAL Realtime
// Database emulator, never on the real database. Each user is a fake,
// unsigned ID token (the emulator accepts them). Run from the project folder:
//   firebase emulators:exec --only database --project demo-study "node tool/rules_check.mjs"
// Every line prints PASS or FAIL; the last line gives the totals.
const host = process.env.FIREBASE_DATABASE_EMULATOR_HOST || '127.0.0.1:9000';
const ns = 'demo-study-default-rtdb';
const b64 = (o) => Buffer.from(JSON.stringify(o)).toString('base64url');
const now = Math.floor(Date.now() / 1000);
function token(uid, email) {
  const claims = { sub: uid, user_id: uid, iat: now, exp: now + 3600,
    aud: 'demo-study', iss: 'https://securetoken.google.com/demo-study',
    firebase: { sign_in_provider: email ? 'password' : 'anonymous' } };
  if (email) claims.email = email;
  return `${b64({ alg: 'none', typ: 'JWT' })}.${b64(claims)}.`;
}
const users = { A: token('A', 'a@x.com'), B: token('B', 'b@x.com'),
  C: token('C', 'c@x.com'), G: token('G', null) };

async function req(who, method, path, body) {
  const url = `http://${host}/${path}.json?ns=${ns}${who ? `&auth=${users[who]}` : ""}`;
  const headers = { 'Content-Type': 'application/json' };
  // token goes in ?auth= (a Bearer header is treated as admin by the emulator)
  const r = await fetch(url, { method, headers, body: body === undefined ? undefined : JSON.stringify(body) });
  return r.status;
}
let pass = 0, fail = 0;
async function expect(label, who, method, path, body, ok) {
  const s = await req(who, method, path, body);
  const allowed = s === 200;
  if (allowed === ok) { pass++; console.log(`PASS ${label}`); }
  else { fail++; console.log(`FAIL ${label} (status ${s}, expected ${ok ? 'allowed' : 'denied'})`); }
}
const profile = (name, code) => ({ name, code, public: false, since: 1, streak: 2, rests: 0,
  lastDay: '2026-12-05', day: '2026-12-05', best: 3, sessions: 4, completed: 3,
  focusMin: 300, finishPct: 75, last7: [0, 0, 0, 0, 100, 100, 100], badges: 2 });
const ts = { '.sv': 'timestamp' };

await expect('R01 account writes own profile', 'A', 'PUT', 'profiles/A', profile('Amy', 'AAAAAA'), true);
await expect('R02 guest cannot write a profile', 'G', 'PUT', 'profiles/G', profile('Gus', 'GGGGGG'), false);
await expect('R03 cannot write someone else\'s profile', 'B', 'PUT', 'profiles/A', profile('Bob', 'BBBBBB'), false);
await expect('R04 bad number refused (streak -1)', 'B', 'PUT', 'profiles/B', { ...profile('Bob', 'BBBBBB'), streak: -1 }, false);
await expect('R05 unknown field refused', 'B', 'PUT', 'profiles/B', { ...profile('Bob', 'BBBBBB'), email: 'b@x.com' }, false);
await expect('R06 bad code refused (has 0)', 'B', 'PUT', 'profiles/B', profile('Bob', 'BBBBB0'), false);
await expect('R07 B writes own profile', 'B', 'PUT', 'profiles/B', profile('Bob', 'BBBBBB'), true);
await expect('R08 C writes own profile', 'C', 'PUT', 'profiles/C', profile('Cat', 'CCCCCC'), true);

await expect('R09 A creates own code', 'A', 'PUT', 'codes/AAAAAA', { uid: 'A', name: 'Amy' }, true);
await expect('R10 B cannot take A\'s code', 'B', 'PUT', 'codes/AAAAAA', { uid: 'B', name: 'Bob' }, false);
await expect('R11 B cannot create a code for A', 'B', 'PUT', 'codes/BBBBBB', { uid: 'A', name: 'Amy' }, false);
await expect('R12 B reads one code', 'B', 'GET', 'codes/AAAAAA', undefined, true);
await expect('R13 nobody lists all codes', 'B', 'GET', 'codes', undefined, false);
await expect('R14 A renames in own code', 'A', 'PUT', 'codes/AAAAAA/name', 'Amira', true);

await expect('R15 B cannot read A\'s private profile', 'B', 'GET', 'profiles/A', undefined, false);
await expect('R16 A turns on Everyone', 'A', 'PATCH', '', { 'profiles/A/public': true, 'directory/A': true }, true);
await expect('R17 B reads A\'s public profile', 'B', 'GET', 'profiles/A', undefined, true);
await expect('R18 B lists Everyone', 'B', 'GET', 'directory', undefined, true);
await expect('R19 B cannot list A into Everyone', 'B', 'PUT', 'directory/A', true, false);
await expect('R20 guest cannot join Everyone', 'G', 'PUT', 'directory/G', true, false);

await expect('R21 B sends A a request', 'B', 'PUT', 'friendRequests/A/B', { name: 'Bob', at: ts }, true);
await expect('R22 second request refused', 'B', 'PUT', 'friendRequests/A/B', { name: 'Bob', at: ts }, false);
await expect('R23 request to myself refused', 'B', 'PUT', 'friendRequests/B/B', { name: 'Bob', at: ts }, false);
await expect('R24 guest cannot send a request', 'G', 'PUT', 'friendRequests/A/G', { name: 'Gus', at: ts }, false);
await expect('R25 C cannot fake a request from B', 'C', 'PUT', 'friendRequests/A/B2', { name: 'Bob', at: ts }, false);
await expect('R26 A reads own requests', 'A', 'GET', 'friendRequests/A', undefined, true);
await expect('R27 C cannot read A\'s requests', 'C', 'GET', 'friendRequests/A', undefined, false);
await expect('R28 A may read the profile of who asked (B)', 'A', 'GET', 'profiles/B', undefined, true);

await expect('R29 C cannot make itself A\'s friend', 'C', 'PATCH', '', { 'friends/C/A': true, 'friends/A/C': true }, false);
await expect('R30 B cannot accept its own request', 'B', 'PATCH', '', { 'friends/B/A': true, 'friends/A/B': true }, false);
await expect('R31 A accepts B (one update)', 'A', 'PATCH', '', {
  'friends/A/B': true, 'friends/B/A': true, 'friendRequests/A/B': null, 'friendRequests/B/A': null }, true);
await expect('R32 request to a friend refused', 'B', 'PUT', 'friendRequests/A/B', { name: 'Bob', at: ts }, false);
await expect('R33 B reads A\'s friends list? no', 'B', 'GET', 'friends/A', undefined, false);
await expect('R34 A reads own friends', 'A', 'GET', 'friends/A', undefined, true);
await expect('R35 C (not friend) cannot read private B', 'C', 'GET', 'profiles/B', undefined, false);
await expect('R36 A (friend) reads private B', 'A', 'GET', 'profiles/B', undefined, true);

const invite = { name: 'Bob', focusMin: 25, breakMin: 5, cycles: 4, at: ts };
await expect('R37 B invites friend A', 'B', 'PUT', 'invites/A/B', invite, true);
await expect('R38 C (not friend) cannot invite A', 'C', 'PUT', 'invites/A/C', { ...invite, name: 'Cat' }, false);
await expect('R39 bad length refused (focus 500)', 'B', 'PUT', 'invites/A/B', { ...invite, focusMin: 500 }, false);
await expect('R40 A reads own invites', 'A', 'GET', 'invites/A', undefined, true);
await expect('R41 B watches own invite', 'B', 'GET', 'invites/A/B', undefined, true);
await expect('R42 C cannot see it', 'C', 'GET', 'invites/A/B', undefined, false);
await expect('R43 A declines (deletes)', 'A', 'DELETE', 'invites/A/B', undefined, true);

await expect('R44 online: own entry', 'A', 'PUT', 'online/A', ts, true);
await expect('R45 online: not someone else\'s', 'B', 'PUT', 'online/A', ts, false);
await expect('R46 C cannot remove A-B friendship', 'C', 'DELETE', 'friends/A/B', undefined, false);
await expect('R47 B removes the friendship (both sides)', 'B', 'PATCH', '', { 'friends/A/B': null, 'friends/B/A': null }, true);
await expect('R48 B cannot invite after removal', 'B', 'PUT', 'invites/A/B', invite, false);
await expect('R49 A deletes profile, code, Everyone', 'A', 'PATCH', '', {
  'profiles/A': null, 'codes/AAAAAA': null, 'directory/A': null, 'online/A': null }, true);
await expect('R50 existing rules still work: queue slot', 'G', 'PUT', 'queue/25-5/waiting', { uid: 'G', joinedAt: ts }, true);

// ---- Phase 12 (5-6 Dec 2026): Study again, weekly pact, study hall ----------
// Study again = the normal friend request between two students who sat in one
// session (no new rules): B asks C, C accepts.
await expect('R51 study again: B asks C', 'B', 'PUT', 'friendRequests/C/B', { name: 'Bob', at: ts }, true);
await expect('R52 C accepts B', 'C', 'PATCH', '', {
  'friends/C/B': true, 'friends/B/C': true, 'friendRequests/C/B': null, 'friendRequests/B/C': null }, true);

// Weekly pact (pacts/{uidA_uidB}); B and C are friends now.
const pact = (goal, by) => ({ goal, by, at: ts });
await expect('R53 B sets a pact with friend C', 'B', 'PUT', 'pacts/B_C', pact(3, 'B'), true);
await expect('R54 C reads it', 'C', 'GET', 'pacts/B_C', undefined, true);
await expect('R55 A (outsider) cannot read it', 'A', 'GET', 'pacts/B_C', undefined, false);
await expect('R56 A cannot write it', 'A', 'PUT', 'pacts/B_C', pact(1, 'A'), false);
await expect('R57 goal 8 refused', 'B', 'PUT', 'pacts/B_C', pact(8, 'B'), false);
await expect('R58 goal 0 refused', 'B', 'PUT', 'pacts/B_C', pact(0, 'B'), false);
await expect('R59 goal 2.5 refused', 'B', 'PUT', 'pacts/B_C', pact(2.5, 'B'), false);
await expect('R60 C cannot sign it as B', 'C', 'PUT', 'pacts/B_C', pact(4, 'B'), false);
await expect('R61 extra field refused', 'B', 'PUT', 'pacts/B_C', { ...pact(3, 'B'), note: 'x' }, false);
await expect('R62 C changes the goal', 'C', 'PUT', 'pacts/B_C', pact(5, 'C'), true);
await expect('R63 not friends: no pact (A and B)', 'A', 'PUT', 'pacts/A_B', pact(2, 'A'), false);
await expect('R64 a guest cannot make a pact', 'G', 'PUT', 'pacts/C_G', pact(2, 'G'), false);
await expect('R65 C removes the pact', 'C', 'DELETE', 'pacts/B_C', undefined, true);
await expect('R66 removing a friend also removes the pact (one update)', 'B', 'PATCH', '', {
  'friends/B/C': null, 'friends/C/B': null, 'pacts/B_C': null }, true);

// Study hall queue: hall/{presetId}/members/{uid} = joinedAt (at most 2 wait).
const t0 = 1700000000000;
await expect('R67 first student waits (a guest may too)', 'G', 'PUT', 'hall/25-5', { members: { G: t0 } }, true);
await expect('R68 second joins, keeping the first', 'A', 'PUT', 'hall/25-5', { members: { G: t0, A: ts } }, true);
await expect('R69 a node without "members" is refused', 'C', 'PUT', 'hall/25-5', { C: ts }, false);
await expect('R70 cannot write a list without myself', 'C', 'PUT', 'hall/25-5', { members: { G: t0, X: 1 } }, false);
await expect('R71 B cannot remove G\'s seat', 'B', 'DELETE', 'hall/25-5/members/G', undefined, false);
await expect('R72 A removes own seat (G stays)', 'A', 'DELETE', 'hall/25-5/members/A', undefined, true);
await expect('R73 the third student clears the queue', 'C', 'DELETE', 'hall/25-5', undefined, true);
await expect('R74 seat value must be a number', 'B', 'PUT', 'hall/50-10', { members: { B: 'yes' } }, false);
await expect('R75 unknown field refused', 'B', 'PUT', 'hall/50-10', { members: { B: t0 }, foo: 1 }, false);

// A hall session has three members and the flag.
const hallSession = (extra = {}) => ({ members: { A: true, B: true, C: true },
  focusMin: 25, breakMin: 5, cycles: 4, startedAt: ts, status: 'active',
  states: { A: 'studying', B: 'studying', C: 'studying' }, hall: true, ...extra });
await expect('R76 B creates a hall session of three', 'B', 'PUT', 'sessions/h1', hallSession(), true);
await expect('R77 hall flag must be true', 'B', 'PUT', 'sessions/h2', hallSession({ hall: 'yes' }), false);
await expect('R78 member C reads it', 'C', 'GET', 'sessions/h1', undefined, true);
await expect('R79 outsider G cannot read it', 'G', 'GET', 'sessions/h1', undefined, false);
await expect('R80 C writes own lamp out (leaves)', 'C', 'PUT', 'sessions/h1/states/C', 'ended', true);
await expect('R81 B cannot put C\'s lamp out', 'B', 'PUT', 'sessions/h1/states/C', 'ended', false);
await expect('R82 match pointers for all three', 'B', 'PATCH', '', { 'matches/A': 'h1', 'matches/B': 'h1', 'matches/C': 'h1' }, true);

// Keeping a waiting slot or seat fresh (a long wait must not look stale).
await expect('R83 G refreshes joinedAt of its own queue slot', 'G', 'PUT', 'queue/25-5/waiting/joinedAt', ts, true);
await expect('R84 B cannot touch G\'s queue slot', 'B', 'PUT', 'queue/25-5/waiting/joinedAt', ts, false);
await expect('R85 no slot: a refresh cannot create one', 'B', 'PUT', 'queue/50-10/waiting/joinedAt', ts, false);
await expect('R86 G sits in a hall', 'G', 'PUT', 'hall/25-5', { members: { G: t0 } }, true);
await expect('R87 G refreshes its own seat', 'G', 'PUT', 'hall/25-5/members/G', ts, true);
await expect('R88 A cannot refresh G\'s seat', 'A', 'PUT', 'hall/25-5/members/G', ts, false);

console.log(`\n${pass} passed, ${fail} failed`);
process.exit(fail ? 1 : 0);
