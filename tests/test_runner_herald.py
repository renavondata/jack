"""Run the moved herald against real git logs and a fixture GitHub interface."""
import datetime
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from harness.keys import make_key, sign
from kernel.log import canonical

ROOT = Path(__file__).resolve().parents[1]
GH = '''import json, os, pathlib, sys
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
        print(json.dumps([dict(number=int(n), head={'sha': s['heads'][str(n)]['sha']},
                               state=s['heads'][str(n)].get('state', 'OPEN').lower(),
                               draft=s['heads'][str(n)].get('draft', False),
                               created_at=s['heads'][str(n)]['filed'],
                               merged_at=s['heads'][str(n)].get('merged_at')) for n in s['order']]))
    else:
        for n, h in s['heads'].items():
            if h.get('state', 'OPEN') == 'OPEN':
                print(n, h['sha'], str(h.get('draft', False)).lower())
elif a[0] == 'api' and '/comments?' in a[1]:
    n = a[1].split('/issues/')[1].split('/')[0]
    print(json.dumps([{'body': 'Closed as stale: fixture'}] if s['heads'][n].get('stale') else []))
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
elif a[:2] in (['pr', 'comment'], ['pr', 'close'], ['pr', 'merge'], ['workflow', 'run']):
    pass
else:
    raise SystemExit('unexpected gh call: ' + repr(a))
'''
JACK = '''import json, os, pathlib, sys
p = pathlib.Path(os.environ['FIXTURE'])
with p.with_suffix('.merges').open('a') as f:
    f.write(sys.argv[-1] + '\\n')
s = json.loads(p.read_text())
if s.get('move'):
    target = s.get('move_target', '3')
    s['heads'][target]['sha'] = s.pop('move')
    if s.get('move_pending'): s['heads'][target]['checks'] = []
    p.write_text(json.dumps(s))
'''


class HeraldTests(unittest.TestCase):
    def run_case(self, heads, order=None, move=False, api_error=None, forecasts=(), main_age=None, move_target=None, repeat=1):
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
            base = json.dumps({'type': 'decision', 'ts': '2026-01-01T00:00:00Z'}) + '\n'
            base += ''.join(json.dumps(e) + '\n' for e in forecasts)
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
            key = make_key(str(home), 'fixture-key')
            other_key = make_key(str(home), 'other-key')
            def commit_head(n, info):
                ts = datetime.datetime.now(datetime.timezone.utc) - datetime.timedelta(minutes=info.get('age', 0))
                entry = {'type': info.get('kind', 'proposal'), 'ts': ts.isoformat(), 'n': n}
                proposal = dict(entry, type='proposal', proposer=info.get('party', 'builder'),
                                body={'title': info.get('title', 'Piece ' + str(n))})
                proposal['sig'] = sign(other_key if info.get('other_signer') else key, canonical(proposal).encode())
                if info.get('forged'): proposal['body']['title'] = 'forged'
                extra = list(info.get('resolutions', ())) + [proposal]
                if entry['type'] != 'proposal': extra.append(entry)
                (repo / 'log.jsonl').write_text(('' if info.get('stale') else base) + ''.join(json.dumps(e) + '\n' for e in extra))
                git('add', 'log.jsonl')
                git('-c', 'user.useConfigOnly=true', 'commit', '-qm', 'head ' + str(n),
                    env_date=ts.isoformat())
                sha = git('rev-parse', 'HEAD')
                git('push', '-q', 'origin', 'HEAD:refs/heads/fixture-' + str(n) + '-' + sha)
                return sha
            for n, info in heads.items():
                filed = datetime.datetime.now(datetime.timezone.utc) - datetime.timedelta(minutes=info.get('filed_age', info.get('age', 0)))
                state['heads'][str(n)] = dict(info, sha=commit_head(n, info), filed=filed.isoformat())
            if move:
                state['move'] = commit_head(30, {'kind': 'merge'})
                if move_target is not None:
                    state.update(move_target=str(move_target), move_pending=True)
            git('reset', '--hard', 'origin/main')
            if main_age is not None:
                base += json.dumps({'type': 'decision', 'ts': '2026-01-02T00:00:00Z'}) + '\n'
                (repo / 'log.jsonl').write_text(base)
                git('add', 'log.jsonl')
                ts = datetime.datetime.now(datetime.timezone.utc) - datetime.timedelta(minutes=main_age)
                git('commit', '-qm', 'main moved', env_date=ts.isoformat())
                git('push', '-q', 'origin', 'main')
                for n, info in heads.items():
                    if info.get('fresh_main'):
                        state['heads'][str(n)]['sha'] = commit_head(n, info)
                git('reset', '--hard', 'origin/main')
            fixture = home / 'state.json'
            fixture.write_text(json.dumps(state))
            for name, script in [('gh', GH), ('find', 'pass\n')]:
                path = bin_dir / name
                path.write_text('#!' + sys.executable + '\n' + script)
                path.chmod(0o755)
            env = dict(os.environ, HOME=str(home), RUNNER_TEMP=str(home / 'temp'),
                       GITHUB_REPOSITORY='renavondata/opencode-runner', FIXTURE=str(fixture),
                       PYTHONPATH=str(ROOT),
                       PATH=str(bin_dir) + os.pathsep + os.environ['PATH'])
            for _ in range(repeat):
                result = subprocess.run(['bash', '-e', str(ROOT / 'tools/runner/herald.sh')],
                                        env=env, text=True, capture_output=True, timeout=40)
            if api_error:
                self.assertNotEqual(result.returncode, 0, result.stdout + result.stderr)
                self.assertIn(api_error + ' unavailable', result.stderr)
            else:
                self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            merges = fixture.with_suffix('.merges')
            calls = fixture.with_suffix('.calls')
            return (merges.read_text().splitlines() if merges.exists() else [],
                    [json.loads(l) for l in calls.read_text().splitlines()], result.stdout)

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
                                          2: {'checks': ['success', 'success']}}, order=[2, 1])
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
        self.assertEqual(merges, ['3', '2', '1', '5', '4'] * 2)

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
                    self.assertIn('waiting in order' if main_age == 1 else '60 minutes passed', output)
        # A live replacement carries the closed predecessor's age, but a new hour.
        merges, _, _ = self.run_case({1: dict(age=120, state='CLOSED', stale=True, title='same: old', checks=[]),
                                       2: dict(age=30, checks=['success', 'success']),
                                       3: dict(age=1, title='same: new', checks=[])})
        self.assertEqual(merges, [])

    def test_order_merge_heads_wait_and_the_merge_verb_new_head_waits(self):
        for age, expected in ((1, []), (61, ['2'])):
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
