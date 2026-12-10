"""Sample data for the Profile screenshot. LOCAL Firebase emulators only.

Start them first:  firebase emulators:start --only auth,database
Then:              python tool/seed_profile_screenshot.py
Sign in on the emulator build (--dart-define=EMULATORS=true) with the test
account below. It exists only in the emulator's memory.
"""
import datetime as dt
import json
import random
import urllib.request

AUTH = 'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1'
DB = 'http://127.0.0.1:9000'
NS = 'study-together-fyp-default-rtdb'
EMAIL, PASSWORD, NAME = 'sara@test.local', 'lamplight9', 'Sara'
CHARS = '-0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ_abcdefghijklmnopqrstuvwxyz'


def call(url, body, method='POST', owner=False):
    headers = {'Content-Type': 'application/json'}
    if owner:
        headers['Authorization'] = 'Bearer owner'  # emulator admin
    req = urllib.request.Request(url, json.dumps(body).encode(), headers, method=method)
    return json.load(urllib.request.urlopen(req))


def star_spot(session_id):
    """Same FNV-1a placement as lib/services/sky_logic.dart."""
    h = 0x811C9DC5
    for c in session_id:
        h = ((h ^ ord(c)) * 0x01000193) & 0xFFFFFFFF
    f = lambda v: 0.06 + 0.88 * v / 0xFFFF
    return f(h & 0xFFFF), f(h >> 16)


def spread_ids(n, rng):
    """Random ids whose stars do not sit on top of each other."""
    ids, spots = [], []
    while len(ids) < n:
        sid = '-' + ''.join(rng.choice(CHARS) for _ in range(19))
        x, y = star_spot(sid)
        if all((x - a) ** 2 + (y - b) ** 2 > 0.13 ** 2 for a, b in spots):
            ids.append(sid)
            spots.append((x, y))
    return ids


def main():
    rng = random.Random(7)
    uid = call(f'{AUTH}/accounts:signUp?key=fake', {
        'email': EMAIL, 'password': PASSWORD, 'returnSecureToken': True})['localId']
    call(f'{AUTH}/projects/study-together-fyp/accounts:update', {
        'localId': uid, 'emailVerified': True, 'displayName': NAME}, owner=True)

    # (days ago, completed): a five-day run, then scattered days
    days = [0, 1, 2, 3, 4, 4, 6, 7, 7, 9, 10, 11, 13, 14, 16, 17, 19, 20]
    early = {6, 11, 17}
    history = {}
    now = dt.datetime.now()
    for i, (sid, ago) in enumerate(zip(spread_ids(len(days), rng), days)):
        start = now - dt.timedelta(days=ago, hours=2 + i % 5)
        focus, rest, cycles = (25, 5, 4) if i % 3 else (50, 10, 1)
        done = ago not in early
        history[sid] = {
            'startedAt': int(start.timestamp() * 1000), 'focusMin': focus,
            'breakMin': rest, 'cycles': cycles, 'completed': done,
            'steady': done and i % 2 == 0, 'partner': 'sample-partner'}
    call(f'{DB}/users/{uid}/history.json?ns={NS}', history, 'PUT', owner=True)
    print('seeded', len(history), 'sessions for', NAME)


if __name__ == '__main__':
    main()
