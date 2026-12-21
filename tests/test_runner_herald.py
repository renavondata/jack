"""Run the moved herald against real git logs and a fixture GitHub interface."""
import datetime
import json
import os
import shutil
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from harness.keys import make_key, sign
from kernel.log import canonical, line_hash

ROOT = Path(__file__).resolve().parents[1]
GH = '''import datetime, json, os, pathlib, sys
p = pathlib.Path(os.environ['FIXTURE'])
s = json.loads(p.read_text())
a = sys.argv[1:]
if '--slurp' in a and any(f in a for f in ('--jq', '-q', '--template', '-t')):
    raise SystemExit('invalid gh api flags')
with p.with_suffix('.calls').open('a') as f:
    f.write(json.dumps(a) + '\\n')
if a[:2] == ['pr', 'list']:
    print('\\n'.join(map(str, s['order'])))
elif a[0] == 'api' and '/pulls?' in a[1]:
    assert '--paginate' in a
    if s.get('api_error') == 'pulls': raise SystemExit('pulls unavailable')
    if 'state=all' in a[1]:
        print(json.dumps([dict(number=int(n), head={'sha': s['heads'][str(n)]['sha'],
                               'repo': {'full_name': s['heads'][str(n)].get('repo', 'renavondata/jack')}},
                               state='open' if s['heads'][str(n)].get('state', 'OPEN') == 'OPEN' else 'closed',
                               draft=s['heads'][str(n)].get('draft', False),
                               created_at=s['heads'][str(n)]['filed'],
                               merged_at=s['heads'][str(n)].get('merged_at'),
                               closed_at=s['heads'][str(n)].get('closed_at', s['heads'][str(n)]['filed'])
                               if s['heads'][str(n)].get('state') in ('CLOSED', 'MERGED') else None) for n in s['order']]))
    else:
        for n, h in s['heads'].items():
            if h.get('state', 'OPEN') == 'OPEN' and ('select(.head.repo.full_name' not in a[-1]
                                                  or h.get('repo', 'renavondata/jack') == 'renavondata/jack'):
                print(n, h['sha'], str(h.get('draft', False)).lower())
elif a[0] == 'api' and '/comments?' in a[1]:
    n = a[1].split('/issues/')[1].split('/')[0]
    h = s['heads'][n]
    if h.get('comments_error'): raise SystemExit('comments unavailable')
    print(json.dumps([{'body': 'Closed as stale: fixture', 'user': h.get('comment_user',
                      {'login': 'renavondata-jack-court[bot]', 'type': 'Bot'})}] if h.get('stale') else []))
elif a[:2] == ['pr', 'view']:
    n = a[2]; h = s['heads'][n]; field = a[a.index('--json') + 1]
    print({'state': h.get('state', 'OPEN'), 'headRefOid': h['sha'],
           'isDraft': str(h.get('draft', False)).lower(),
           'body': 'Proposer: ' + h.get('party', 'builder') + ' fixture',
           'headRefName': 'piece-' + n, 'title': 'Piece ' + n}[field])
elif a[0] == 'api':
    sha = a[1].split('head_sha=')[1].split('&')[0]
    h = next(h for h in s['heads'].values() if h['sha'] == sha)
    checks = h['checks']
    if '--paginate' in a:
        if s.get('api_error') == 'runs': raise SystemExit('runs unavailable')
        assert not any(f in a for f in ('--jq', '-q', '--template', '-t'))
        if 'runs' in h:
            for runs in h['runs']: print(json.dumps({'workflow_runs': runs}))
        else:
            for page in h.get('pages', [checks]):
                print(json.dumps({'workflow_runs': [{'name': 'judge' if i % 2 == 0 else 'tests',
                                                    'conclusion': c} for i, c in enumerate(page)]}))
    else:
        print(','.join(sorted(c for c in checks if c is not None)))
elif a[:2] == ['pr', 'merge']:
    h = s['heads'][a[2]]
    if h.get('merge_refusal'): raise SystemExit('merge refused')
    h.update(state='MERGED', merged_at=datetime.datetime.now(datetime.timezone.utc).isoformat())
    p.write_text(json.dumps(s))
elif a[:2] in (['pr', 'comment'], ['pr', 'close'], ['workflow', 'run']):
    pass
else:
    raise SystemExit('unexpected gh call: ' + repr(a))
'''
JACK = '''import datetime, json, os, pathlib, sys
p = pathlib.Path(os.environ['FIXTURE'])
with p.with_suffix('.merges').open('a') as f:
    f.write(sys.argv[-1] + '\\n')
s = json.loads(p.read_text())
if s['heads'][sys.argv[-1]].get('merge_refusal'): raise SystemExit('merge refused')
target = None
if s.get('move'):
    target = s.get('move_target', '3')
    s['heads'][target]['sha'] = s.pop('move')
    if s.get('move_pending'): s['heads'][target]['checks'] = []
if target != sys.argv[-1]:
    s['heads'][sys.argv[-1]].update(state='MERGED', merged_at=datetime.datetime.now(datetime.timezone.utc).isoformat())
p.write_text(json.dumps(s))
'''


class HeraldTests(unittest.TestCase):
    def run_case(self, heads, order=None, move=False, api_error=None, forecasts=(), main_age=None, move_target=None, repeat=1, resolved_on_main=()):
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp)
            repo, origin, bin_dir = home / 'git/jack', home / 'origin', home / 'bin'
            for directory in (repo, origin, bin_dir, home / '.ssh', home / 'temp'):
                directory.mkdir(parents=True, exist_ok=True)
            (home / '.ssh/jack-herald').touch()
            def git(*args, cwd=repo, env_date=None):
                env = dict(os.environ, GIT_COMMITTER_DATE=env_date, GIT_AUTHOR_DATE=env_date) if env_date else None
                return subprocess.check_output(['git', *args], cwd=cwd, stderr=subprocess.PIPE, env=env).decode().strip()
            git('init', '--bare', str(origin))
            git('init')
            git('config', 'user.name', 'Herald fixture')
            git('config', 'user.email', 'herald@example.invalid')
            git('config', 'commit.gpgsign', 'false')
            key = make_key(str(home), 'fixture-key')
            other_key = make_key(str(home), 'other-key')
            rogue_key = make_key(str(home), 'undeclared-key')
            party_keys = {'builder': key, **{party: make_key(str(home), party) for party in
                          {h.get('party', 'builder') for h in heads.values()} - {'builder'}}}
            declarations = [dict(key_id=party, principal=party, pubkey=k.pubkey,
                                 powers=['proposal', 'resolution', 'decision', 'merge']) for party, k in party_keys.items()]
            declarations += [dict(key_id='other', principal='builder', pubkey=other_key.pubkey, powers=['proposal', 'resolution'])]
            if any(h.get('no_proposal_power') for h in heads.values()): declarations[-1]['powers'] = ['resolution']
            base = json.dumps({'type': 'genesis', 'ts': '2026-01-01T00:00:00Z', 'body': {'keys': declarations}}) + '\n'
            base += ''.join(json.dumps(dict(e, proposer=e.get('proposer', 'forecaster'),
                                           ts='2026-01-01T00:00:00Z')) + '\n' for e in forecasts)
            if any(h.get('inherited') for h in heads.values()):
                for type_, body in [('proposal', {'title': 'shared: already merged', 'commit': '0' * 40}),
                                    ('merge', {'proposal': 99, 'commit': '0' * 40, 'checker': '0' * 64})]:
                    e = dict(type=type_, body=body, proposer='builder', seq=len(base.splitlines()),
                             parent=line_hash(base.splitlines()[-1]), ts='2026-01-01T00:00:00Z')
                    e['sig'] = sign(key, canonical(e).encode())
                    base += canonical(e) + '\n'
            (repo / 'log.jsonl').write_text(base)
            (repo / 'tools').mkdir()
            (repo / 'tools/jack').write_text(JACK)
            git('add', '.')
            git('commit', '-qm', 'base')
            git('branch', 'main')
            git('checkout', '-q', 'main')
            git('remote', 'add', 'origin', str(origin))
            git('push', '-qu', 'origin', 'main')
            state = {'heads': {}, 'order': order if order is not None else list(heads), 'api_error': api_error}
            def commit_head(n, info):
                ts = datetime.datetime.now(datetime.timezone.utc) - datetime.timedelta(minutes=info.get('age', 0))
                party = info.get('party', 'builder')
                signer = other_key if info.get('other_signer') else party_keys[party]
                if info.get('rogue'): signer = rogue_key
                def append(type_, body):
                    lines = (repo / 'log.jsonl').read_text().splitlines()
                    entry = dict(type=type_, ts=ts.strftime('%Y-%m-%dT%H:%M:%SZ'), seq=len(lines),
                                 parent=line_hash(lines[-1]), proposer=party, body=body)
                    entry['sig'] = sign(signer, canonical(entry).encode())
                    with (repo / 'log.jsonl').open('a') as f:
                        f.write(canonical(entry) + '\n')
                    return entry
                (repo / 'log.jsonl').write_text(base)
                for resolution in info.get('resolutions', ()):
                    e = append('resolution', dict(resolution['body'], outcome=1, evidence='fixture'))
                    if info.get('unsigned_resolution'):
                        (repo / 'log.jsonl').write_text((repo / 'log.jsonl').read_text().replace(e['sig'], 'bad'))
                proposal = append('proposal', {'title': info.get('title', 'Piece ' + str(n)),
                                               'commit': git('rev-parse', 'HEAD')})
                if info.get('forged'): proposal['body']['title'] = 'forged'
                if info.get('malformed_sig'): proposal['sig'] = 'not an SSHSIG'
                if info.get('forged') or info.get('malformed_sig'):
                    lines = (repo / 'log.jsonl').read_text().splitlines()
                    (repo / 'log.jsonl').write_text('\n'.join(lines[:-1] + [canonical(proposal)]) + '\n')
                if 'raw' in info: (repo / 'log.jsonl').write_text(info['raw'])
                if info.get('missing_log'):
                    (repo / 'log.jsonl').unlink()
                if info.get('inherited'):
                    (repo / 'log.jsonl').write_text(base)
                    (repo / 'other').write_text(str(n))
                    git('add', 'other')
                git('add', 'log.jsonl')
                git('-c', 'user.useConfigOnly=true', 'commit', '-qm', 'head ' + str(n),
                    env_date=ts.isoformat())
                if info.get('kind', 'proposal') != 'proposal':
                    append(info['kind'], {'proposal': int(n), 'commit': git('rev-parse', 'HEAD'), 'checker': '0' * 64})
                    git('add', 'log.jsonl')
                    git('commit', '-qm', 'merge head', env_date=ts.isoformat())
                sha = git('rev-parse', 'HEAD')
                git('push', '-q', 'origin', 'HEAD:refs/heads/fixture-' + str(n) + '-' + sha)
                git('update-ref', 'refs/pull/' + str(n) + '/head', sha, cwd=origin)
                return sha
            for n, info in heads.items():
                git('reset', '--hard', 'origin/main')
                filed = datetime.datetime.now(datetime.timezone.utc) - datetime.timedelta(minutes=info.get('filed_age', info.get('age', 0)))
                state['heads'][str(n)] = dict(info, sha=commit_head(n, info), filed=filed.isoformat())
                if info.get('stale'):
                    state['heads'][str(n)].setdefault('closed_at', datetime.datetime.now(datetime.timezone.utc).isoformat())
                if 'same_head_as' in info:
                    state['heads'][str(n)]['sha'] = state['heads'][str(info['same_head_as'])]['sha']
                    git('update-ref', 'refs/pull/' + str(n) + '/head', state['heads'][str(n)]['sha'], cwd=origin)
            if move:
                state['move'] = commit_head(30, {'kind': 'merge'})
                if move_target is not None:
                    state.update(move_target=str(move_target), move_pending=True)
            git('reset', '--hard', 'origin/main')
            if main_age is not None or any(h.get('stale') or h.get('landed') for h in heads.values()):
                for n, info in heads.items():
                    if info.get('landed'):
                        base = git('show', state['heads'][str(n)]['sha'] + ':log.jsonl') + '\n'
                base += json.dumps({'type': 'decision', 'ts': '2026-01-02T00:00:00Z', 'body': {}}) + '\n'
                base += ''.join(json.dumps(dict(type='resolution', body={'forecast': n}, sig='different-main-signature',
                                                ts='2026-01-02T00:00:00Z')) + '\n' for n in resolved_on_main)
                (repo / 'log.jsonl').write_text(base)
                git('add', 'log.jsonl')
                ts = datetime.datetime.now(datetime.timezone.utc) - datetime.timedelta(minutes=main_age or 0)
                git('commit', '-qm', 'main moved', env_date=ts.isoformat())
                git('push', '-q', 'origin', 'main')
                for n, info in heads.items():
                    if 'same_head_as' not in info and (info.get('fresh_main') or (main_age is None and not info.get('stale') and not info.get('landed'))):
                        git('reset', '--hard', 'origin/main')
                        state['heads'][str(n)]['sha'] = commit_head(n, info)
                git('reset', '--hard', 'origin/main')
            fixture = home / 'state.json'
            fixture.write_text(json.dumps(state))
            for name, script in [('gh', GH), ('find', 'pass\n')]:
                path = bin_dir / name
                path.write_text('#!' + sys.executable + '\n' + script)
                path.chmod(0o755)
            if any(h.get('pr_ref_only') for h in heads.values()):
                wrapper = bin_dir / 'git'
                wrapper.write_text('#!' + sys.executable + '\nimport os, sys\na = sys.argv[1:]\n'
                    + 'if a[:2] == [\'cat-file\', \'-e\']: sys.exit(1)\n'
                    + 'if a[:3] == [\'fetch\', \'-q\', \'origin\'] and len(a) == 4 and not a[3].startswith(\'refs/pull/\'): sys.exit(1)\n'
                    + 'os.execv(' + repr(shutil.which('git')) + ', [\'git\', *a])\n')
                wrapper.chmod(0o755)
            env = dict(os.environ, HOME=str(home), RUNNER_TEMP=str(home / 'temp'),
                       GITHUB_REPOSITORY='renavondata/opencode-runner', FIXTURE=str(fixture),
                       PYTHONPATH=str(ROOT),
                       PATH=str(bin_dir) + os.pathsep + os.environ['PATH'])
            output = ''
            for attempt in range(repeat):
                if attempt and any(h.get('expire_seen') for h in heads.values()):
                    for path in (repo / '.git').glob('herald-seen-*'):
                        path.write_text(str(float(path.read_text()) - 3700))
                result = subprocess.run(['bash', '-e', str(ROOT / 'tools/runner/herald.sh')],
                                        env=env, text=True, capture_output=True, timeout=40)
                output += result.stdout
            if api_error:
                self.assertNotEqual(result.returncode, 0, result.stdout + result.stderr)
                self.assertIn(api_error + ' unavailable', result.stderr)
            else:
                self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            merges = fixture.with_suffix('.merges')
            calls = fixture.with_suffix('.calls')
            return (merges.read_text().splitlines() if merges.exists() else [],
                    [json.loads(l) for l in calls.read_text().splitlines()], output)

    def test_t1_merges_only_admitted(self):
        for checks in ([], ['success'], ['success', None], ['success', 'failure'],
                       ['cancelled', 'success'], ['success', 'timed_out'], ['startup_failure', 'success']):
            with self.subTest(checks=checks):
                merges, _, _ = self.run_case({1: {'checks': checks}})
                self.assertEqual(merges, [])
        merges, _, _ = self.run_case({1: {'checks': ['success', 'success']}})
        self.assertEqual(merges, ['1'])

    def test_t2_one_merge_at_a_time(self):
        for checks in ([], ['success'], ['success', None], ['success', 'success']):
            with self.subTest(checks=checks):
                merges, _, output = self.run_case({1: {'checks': ['success', 'success']},
                                                  2: {'kind': 'merge', 'checks': checks}}, order=[1])
                self.assertEqual(merges, [])
                self.assertIn('lane held by #2', output)

    def test_t2_rechecks_live_heads_before_each_merge(self):
        merges, _, output = self.run_case({1: {'checks': ['success', 'success']},
                                          2: {'checks': ['success', 'success']},
                                          3: {'checks': []}}, order=[1, 2], move=True)
        self.assertEqual(merges, ['1'])
        self.assertIn('#2: lane held by #3', output)

    def test_t2_check_run_pages_and_api_errors(self):
        for pages in ([['success'], [None]], [[], ['failure']], [['cancelled'], []]):
            with self.subTest(pages=pages):
                merges, _, _ = self.run_case({1: {'checks': ['success', 'success']},
                                             2: {'kind': 'merge', 'checks': [], 'pages': pages}}, order=[1])
                self.assertEqual(merges, [] if pages == [['success'], [None]] else ['1'])
        for api_error in ('pulls', 'runs'):
            with self.subTest(api_error=api_error):
                merges, _, _ = self.run_case({1: {'checks': ['success', 'success']},
                                             2: {'kind': 'merge', 'checks': []}}, order=[1], api_error=api_error)
                self.assertEqual(merges, [])

    def test_shell_resolves_only_one_exact_main_commit(self):
        shell = (ROOT / 'tools/runner/workflows/herald.yml').read_text().split('run: |\n', 1)[1]
        resolve = '\n'.join(line[10:] for line in shell.splitlines()[:3])
        sha = 'a' * 40
        for refs, succeeds in ((sha + '\trefs/heads/main\n', True),
                               (sha + '\trefs/heads/other/refs/heads/main\n', False),
                               (sha + '\trefs/tags/refs/heads/main\n', False),
                               ('bad\trefs/heads/main\n', False), ('', False),
                               ((sha + '\trefs/heads/main\n') * 2, False)):
            with self.subTest(refs=refs):
                result = subprocess.run(['bash', '-c', 'git() { printf %s "$REFS"; };\n' + resolve],
                                        env=dict(os.environ, REFS=refs), text=True, capture_output=True)
                self.assertEqual(result.returncode == 0, succeeds, result.stdout + result.stderr)
                if succeeds:
                    self.assertIn('jack main: ' + sha, result.stdout)

    def test_t3_non_holders(self):
        exceptions = [{'stale': True}, {'draft': True}, {'age': 121}, {'kind': 'proposal'},
                      {'state': 'CLOSED'}]
        exceptions += [{'checks': [failure, 'success']} for failure in
                       ('failure', 'cancelled', 'timed_out', 'startup_failure')]
        for exception in exceptions:
            with self.subTest(exception=exception):
                holder = dict({'kind': 'merge', 'checks': []}, **exception)
                merges, _, _ = self.run_case({1: {'checks': ['success', 'success']}, 2: holder}, order=[1])
                self.assertEqual(merges, ['1'])

    def test_existing_merge_can_complete_while_holding_lane(self):
        merges, calls, _ = self.run_case({1: {'kind': 'merge', 'checks': ['success', 'success']},
                                          2: {'age': 1, 'checks': ['success', 'success']}}, order=[2, 1])
        self.assertEqual(merges, [])
        completions = [c for c in calls if c[:2] == ['pr', 'merge']]
        self.assertEqual(len(completions), 1)
        self.assertEqual(completions[0][2], '1')
        self.assertIn('--match-head-commit', completions[0])

    def test_t4_stale_proposals(self):
        for party in ('builder', 'reviewer', 'counsel'):
            with self.subTest(party=party):
                merges, calls, output = self.run_case({1: {'stale': True, 'party': party, 'checks': []}})
                self.assertEqual(merges, [])
                closes = [c for c in calls if c[:2] == ['pr', 'close']]
                dispatches = [c for c in calls if c[:2] == ['workflow', 'run']]
                self.assertEqual(len(closes), int(party != 'counsel'))
                self.assertEqual(len(dispatches), int(party != 'counsel'))
                if dispatches:
                    self.assertIn('party=' + party, dispatches[0])
                    self.assertIn('repropose.yml', dispatches[0])
                    self.assertTrue(any('Closed as stale:' in ' '.join(c) for c in calls))
                else:
                    self.assertIn('not re-proposed', output)

    def test_order_soonest_resolution_then_original_age(self):
        now = datetime.datetime.now(datetime.timezone.utc)
        forecasts = [dict(type='forecast', seq=n, body={'resolves_by': (now + datetime.timedelta(minutes=m)).isoformat()})
                     for n, m in [(10, 30), (11, 10), (12, 61), (13, -1)]]
        def resolution(n):
            return [dict(type='resolution', body={'forecast': n}, sig='resolution-' + str(n))]
        heads = {1: dict(age=40, checks=['success', 'success']),
                 2: dict(age=20, checks=['success', 'success'], resolutions=resolution(10)),
                 3: dict(age=10, checks=['success', 'success'], resolutions=resolution(11)),
                 4: dict(age=30, checks=['success', 'success'], resolutions=resolution(12)),
                 5: dict(age=35, checks=['success', 'success'], resolutions=resolution(13))}
        merges, _, _ = self.run_case(heads, order=[4, 2, 1, 5, 3], forecasts=forecasts, repeat=2)
        self.assertEqual(merges, ['5', '3', '2', '1', '4'])

    def test_order_past_due_depends_on_current_head_and_resolution_time(self):
        now = datetime.datetime.now(datetime.timezone.utc)
        forecasts = [dict(type='forecast', seq=10,
                          body={'resolves_by': (now - datetime.timedelta(minutes=1)).isoformat()})]
        for case, age, main_age, expected in [(1, 10, None, ['2', '1']),
                                              (2, 0, None, ['1', '2']),
                                              (3, 10, 1, ['1'])]:
            with self.subTest(case=case):
                heads = {1: dict(age=20, fresh_main=True, checks=['success', 'success']),
                         2: dict(age=age, checks=['success', 'success'],
                                 resolutions=[dict(body={'forecast': 10})])}
                merges, _, _ = self.run_case(heads, forecasts=forecasts, main_age=main_age)
                self.assertEqual(merges, expected)

    def test_order_uses_signed_title_and_signer_and_resets_after_merge(self):
        now = datetime.datetime.now(datetime.timezone.utc)
        for changed in ({}, {'other_signer': True}, {'merged_at': (now - datetime.timedelta(minutes=35)).isoformat()}):
            with self.subTest(changed=changed):
                heads = {1: dict(age=50, title='shared: first', state='CLOSED', checks=[], **changed),
                         2: dict(age=20, checks=['success', 'success']),
                         3: dict(age=10, title='shared: entirely different work', checks=['success', 'success'])}
                merges, _, _ = self.run_case(heads, order=[3, 2, 1])
                self.assertEqual(merges, ['3', '2'] if not changed else ['2', '3'])
        merges, _, _ = self.run_case({1: dict(checks=['success', 'success'], forged=True)})
        self.assertEqual(merges, [])
        merges, _, _ = self.run_case({1: dict(age=50, draft=True, state='CLOSED', title='same: draft', checks=[]),
                                       2: dict(age=20, checks=['success', 'success']),
                                       3: dict(age=10, title='same: filed', checks=['success', 'success'])})
        self.assertEqual(merges, ['3', '2'])
        # A title merged after another filing cannot make that open PR vanish.
        merges, _, _ = self.run_case({1: dict(age=50, state='CLOSED', title='same: merged', checks=[],
                                              merged_at=(now - datetime.timedelta(minutes=1)).isoformat()),
                                       2: dict(age=20, checks=['success', 'success']),
                                       3: dict(age=10, title='same: still open', checks=['success', 'success'])})
        self.assertEqual(merges, ['2', '3'])

    def test_order_pending_blocks_but_terminal_or_expired_heads_release(self):
        for checks, age, expected in [([], 1, []), (['success'], 1, []),
                                      (['success', None], 1, []), ([], 61, ['2']),
                                      (['success', 'failure'], 1, ['2']),
                                      (['success', 'success'], 1, ['1', '2'])]:
            with self.subTest(checks=checks, age=age):
                merges, _, _ = self.run_case({1: dict(age=age, checks=checks),
                                               2: dict(checks=['success', 'success'])})
                self.assertEqual(merges, expected)
        # An old filing gains a fresh hour when its signed head is replaced.
        merges, _, _ = self.run_case({1: dict(age=1, filed_age=90, checks=[]),
                                       2: dict(checks=['success', 'success'])})
        self.assertEqual(merges, [])

    def test_order_stale_replacements_hold_place_from_when_main_moved(self):
        for state in ('OPEN', 'CLOSED'):
            for main_age in (1, 61):
                with self.subTest(state=state, main_age=main_age):
                    heads = {1: dict(age=90, state=state, checks=[], stale=state == 'CLOSED'),
                             2: dict(checks=['success', 'success'], fresh_main=True)}
                    merges, _, output = self.run_case(heads, main_age=main_age)
                    self.assertEqual(merges, [] if main_age == 1 else ['2'])
                    if state == 'OPEN' or main_age == 1:
                        self.assertIn('waiting in order' if main_age == 1 else '60 minutes passed', output)
        # A live replacement carries the closed predecessor's age, but a new hour.
        merges, _, _ = self.run_case({1: dict(age=120, state='CLOSED', stale=True, title='same: old', checks=[]),
                                       2: dict(age=30, checks=['success', 'success']),
                                       3: dict(age=1, title='same: new', checks=[])})
        self.assertEqual(merges, [])

    def test_order_merge_heads_wait_and_the_merge_verb_new_head_waits(self):
        for age, expected in ((1, []), (61, []), (119, []), (121, ['2'])):
            with self.subTest(age=age):
                merges, _, _ = self.run_case({1: dict(age=age, kind='merge', checks=[]),
                                               2: dict(checks=['success', 'success'])})
                self.assertEqual(merges, expected)
        merges, _, output = self.run_case({1: dict(checks=['success', 'success']),
                                           2: dict(checks=['success', 'success'])}, move=True, move_target=1)
        self.assertEqual(merges, ['1'])
        self.assertIn('#1: waiting in order', output)

    def test_order_uses_latest_paginated_checks_including_running_reruns(self):
        runs = [[dict(name=name, run_number=2, run_attempt=2, status='in_progress', conclusion=None)
                 for name in ('judge', 'tests')],
                [dict(name=name, run_number=2, run_attempt=1, status='completed', conclusion='success')
                 for name in ('judge', 'tests')]]
        merges, _, _ = self.run_case({1: dict(age=1, checks=[], runs=runs),
                                       2: dict(checks=['success', 'success'])})
        self.assertEqual(merges, [])

    def test_unattributed_heads_neither_hold_nor_lend_an_age(self):
        merges, calls, _ = self.run_case({1: dict(inherited=True, age=50, checks=[]),
                                         2: dict(age=20, checks=['success', 'success'])})
        self.assertEqual(merges, ['2'])
        self.assertFalse(any(c[:2] == ['pr', 'merge'] for c in calls))
        merges, _, _ = self.run_case({1: dict(inherited=True, age=50, state='CLOSED', checks=[]),
                                      2: dict(age=20, checks=['success', 'success']),
                                      3: dict(age=10, title='shared: new', checks=['success', 'success'])})
        self.assertEqual(merges, ['2', '3'])
        merges, _, _ = self.run_case({1: dict(landed=True, age=50, checks=[]),
                                      2: dict(fresh_main=True, checks=['success', 'success'])})
        self.assertEqual(merges, ['2'])

    def test_invalid_heads_are_skipped_without_stopping_the_queue(self):
        for invalid in [dict(raw='not json\n'), dict(raw='null\n'), dict(raw='[]\n'),
                        dict(raw='{}\n'), dict(raw=''), dict(rogue=True), dict(malformed_sig=True), dict(missing_log=True),
                        dict(other_signer=True, no_proposal_power=True)]:
            with self.subTest(invalid=invalid):
                merges, _, _ = self.run_case({1: dict(age=10, checks=[], **invalid),
                                              2: dict(checks=['success', 'success'])})
                self.assertEqual(merges, ['2'])
        merges, _, _ = self.run_case({1: dict(pr_ref_only=True, checks=['success', 'success'])})
        self.assertEqual(merges, ['1'])

    def test_only_authenticated_unresolved_forecasts_receive_priority(self):
        now = datetime.datetime.now(datetime.timezone.utc)
        forecasts = [dict(type='forecast', seq=n, body={'resolves_by': (now + datetime.timedelta(minutes=m)).isoformat()})
                     for n, m in [(10, 10), (11, 20)]]
        resolution = lambda n: [dict(body={'forecast': n})]
        merges, _, _ = self.run_case({1: dict(age=10, checks=[], resolutions=resolution(10), unsigned_resolution=True),
                                      2: dict(age=20, checks=['success', 'success'])}, forecasts=forecasts)
        self.assertEqual(merges, ['2'])
        for state in ['OPEN', 'CLOSED']:
            with self.subTest(state=state):
                merges, _, _ = self.run_case({1: dict(age=90, state=state, stale=state == 'CLOSED',
                                                     checks=[], resolutions=resolution(10)),
                                              2: dict(checks=['success', 'success'], fresh_main=True, resolutions=resolution(11))},
                                             forecasts=forecasts, main_age=1, resolved_on_main=[10], repeat=2)
                self.assertEqual(merges, ['2'])

    def test_terminal_action_required_releases_the_queue(self):
        runs = [[dict(name=name, run_number=1, status='action_required', conclusion=None)
                 for name in ['judge', 'tests']]]
        merges, _, _ = self.run_case({1: dict(age=10, checks=[], runs=runs),
                                      2: dict(checks=['success', 'success'])})
        self.assertEqual(merges, ['2'])

    def test_future_head_clock_has_a_fixed_observed_deadline(self):
        merges, _, output = self.run_case({1: dict(age=-90, filed_age=10, checks=[]),
                                           2: dict(checks=['success', 'success'])}, repeat=2)
        self.assertEqual(merges, [])
        deadlines = [int(line.rsplit(' ', 1)[-1]) for line in output.splitlines() if 'waiting in order' in line]
        self.assertEqual(len(deadlines), 2)
        self.assertEqual(deadlines[0], deadlines[1])
        self.assertLessEqual(deadlines[0], datetime.datetime.now(datetime.timezone.utc).timestamp() + 3600)
        for stale in [False, True]:
            merges, _, _ = self.run_case({1: dict(age=-90 if not stale else 90, filed_age=90,
                                                 checks=[], expire_seen=True),
                                          2: dict(fresh_main=stale, checks=['success', 'success'])},
                                         main_age=-90 if stale else None, repeat=2)
            self.assertEqual(merges, ['2'])

    def test_concurrent_stale_heads_survive_a_sibling_merge_and_close(self):
        now = datetime.datetime.now(datetime.timezone.utc)
        stamp = lambda m: (now - datetime.timedelta(minutes=m)).isoformat()
        for sibling in ['merged', 'open', 'stale']:
            with self.subTest(sibling=sibling):
                head = dict(age=80, state='CLOSED', stale=True, title='shared: being remade',
                            closed_at=stamp(1), checks=[])
                other = dict(age=40, title='shared: sibling', checks=['success', 'success'])
                if sibling != 'open':
                    other.update(state='CLOSED', stale=sibling == 'stale', closed_at=stamp(2))
                if sibling == 'merged': other['merged_at'] = stamp(2)
                merges, _, output = self.run_case({1: head, 2: other,
                                                   3: dict(age=20, fresh_main=True, checks=['success', 'success'])}, main_age=1)
                self.assertEqual(merges, [])
                self.assertIn('#1: waiting in order', output)

    def test_concurrent_stale_age_survives_replacement_and_expiry(self):
        now = datetime.datetime.now(datetime.timezone.utc)
        stamp = lambda m: (now - datetime.timedelta(minutes=m)).isoformat()
        for main_age in (1, 70):
            for checks in ([], ['success', 'success']):
                with self.subTest(main_age=main_age, checks=checks):
                    heads = {1: dict(age=150, state='CLOSED', stale=True, title='shared: predecessor',
                                     closed_at=stamp(main_age), checks=[]),
                             2: dict(age=140, state='CLOSED', title='shared: sibling',
                                     merged_at=stamp(main_age + 1), checks=[]),
                             3: dict(age=80, fresh_main=True, checks=['success', 'success']),
                             4: dict(age=1, title='shared: replacement', fresh_main=True, checks=checks)}
                    merges, _, _ = self.run_case(heads, main_age=main_age)
                    self.assertEqual(merges, ['4', '3'] if checks else [])

    def test_forks_neither_hold_dispatch_nor_lend_age(self):
        for kind in ('proposal', 'merge'):
            with self.subTest(kind=kind):
                merges, calls, _ = self.run_case({1: dict(age=50, repo='outsider/jack', title='same: fork',
                                                         kind=kind, checks=[]),
                                                  2: dict(age=20, checks=['success', 'success']),
                                                  3: dict(age=10, title='same: local', checks=['success', 'success'])})
                self.assertEqual(merges, ['2', '3'])
                self.assertFalse(any(c[:2] == ['workflow', 'run'] for c in calls))
        merges, calls, _ = self.run_case({1: dict(repo='outsider/jack', stale=True, checks=[]),
                                          2: dict(fresh_main=True, checks=['success', 'success'])})
        self.assertEqual(merges, ['2'])
        self.assertFalse(any(c[:2] == ['workflow', 'run'] for c in calls))

    def test_closed_landed_signatures_and_forged_stale_comments_do_not_hold(self):
        for extra in (dict(landed=True), dict(comment_user={'login': 'outsider', 'type': 'User'}),
                      dict(comment_user={'login': 'renavondata-jack-court[bot]', 'type': 'User'})):
            with self.subTest(extra=extra):
                merges, _, _ = self.run_case({1: dict(age=90, state='CLOSED', stale=True, checks=[], **extra),
                                               2: dict(fresh_main=True, checks=['success', 'success'])}, main_age=1)
                self.assertEqual(merges, ['2'])

    def test_duplicate_head_keeps_its_earliest_filing_deadline(self):
        merges, _, output = self.run_case({1: dict(age=90, state='CLOSED', checks=[]),
                                            2: dict(same_head_as=1, checks=[], age=1),
                                            3: dict(checks=['success', 'success'])})
        self.assertEqual(merges, ['3'])
        self.assertIn('#2: head\'s 60 minutes passed', output)

    def test_stale_comments_are_cached_and_irrelevant_history_needs_none(self):
        now = datetime.datetime.now(datetime.timezone.utc)
        stamp = lambda m: (now - datetime.timedelta(minutes=m)).isoformat()
        merges, calls, _ = self.run_case({1: dict(age=90, state='CLOSED', stale=True, checks=[],
                                                 comment_user={'login': 'gfrmin', 'type': 'User'}),
                                          2: dict(checks=['success', 'success'], fresh_main=True)},
                                         main_age=1, repeat=3)
        self.assertEqual(merges, [])
        self.assertEqual(sum('/issues/1/comments?' in c[1] for c in calls if c[0] == 'api'), 1)
        heads = {n: dict(age=120, state='CLOSED', stale=True, checks=[], comments_error=True,
                         closed_at=stamp(61), title='history-' + str(n)) for n in range(1, 21)}
        heads.update({21: dict(age=120, state='CLOSED', stale=True, checks=[], comments_error=True, title='replaced'),
                      22: dict(checks=['success', 'success'], title='replaced', fresh_main=True),
                      23: dict(age=90, state='CLOSED', stale=True, checks=[], comments_error=True,
                               closed_at=stamp(3), title='completed'),
                      24: dict(age=100, state='CLOSED', checks=[], merged_at=stamp(1), title='completed')})
        merges, calls, _ = self.run_case(heads, main_age=61, repeat=2)
        self.assertEqual(merges, ['22'])
        self.assertFalse(any('/comments?' in c[1] for c in calls if c[0] == 'api'))

    def test_refused_green_merges_hold_until_the_head_deadline(self):
        for kind in ('proposal', 'merge'):
            for age in (1, 61, 121):
                with self.subTest(kind=kind, age=age):
                    merges, calls, output = self.run_case({1: dict(age=age, kind=kind, merge_refusal=True,
                                                                   checks=['success', 'success']),
                                                           2: dict(checks=['success', 'success'])})
                    released = age > (120 if kind == 'merge' else 60)
                    self.assertEqual(merges, (['1'] if kind == 'proposal' else []) + (['2'] if released else []))
                    self.assertIn('waiting in order' if age == 1 else '60 minutes passed', output)
