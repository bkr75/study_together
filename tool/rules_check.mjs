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

console.log(`\n${pass} passed, ${fail} failed`);
process.exit(fail ? 1 : 0);
