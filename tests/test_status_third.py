"""C2a-3's pre-stated window, process continuity and ending-veto readings."""
import copy
import json
import os
import subprocess
import types
import unittest
from functools import lru_cache
from unittest.mock import patch

from judge import status as st
from tests.clerk_fixture import commit, tree
from tests.test_status import e


class ThirdWindowTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        with open(os.path.join(st.ROOT, 'log.jsonl')) as f:
            cls.record = [json.loads(line) for line in f]
        opening = next((x['seq'] for x in cls.record if x['type'] == 'push' and x['ts'] > '2026-11-30T00:00:00Z'), None)
        cls.record = [x for x in cls.record if opening is None or x['seq'] < opening]
        # Keep the real repository and every byte read by both status versions.
        # One cat-file process reuses Git's object cache across the history walk;
        # only small queries at immutable commits are memoized, within this class.
        git = st.git_bytes
        batch = subprocess.Popen(['git', '-C', st.ROOT, 'cat-file', '--batch'],
                                 stdin=subprocess.PIPE, stdout=subprocess.PIPE)
        def close_batch():
            batch.stdin.close()
            batch.stdout.close()
            batch.wait()
        cls.addClassCleanup(close_batch)
        small = lru_cache(maxsize=32768)(git)
        cls.addClassCleanup(small.cache_clear)
        logs, lines = {}, {}
        cls.addClassCleanup(logs.clear)
        cls.addClassCleanup(lines.clear)
        class LogBytes(bytes):
            def splitlines(self, keepends=False):
                return super().splitlines(keepends) if keepends else list(logs[self.oid])
        @lru_cache(maxsize=16)
        def blob(oid):
            if oid in logs:
                data = b'\n'.join(logs[oid]) + b'\n'
            else:
                batch.stdin.write(oid + b'\n')
                batch.stdin.flush()
                header = batch.stdout.readline().split()
                data = batch.stdout.read(int(header[2]))
                batch.stdout.read(1)
                # Share unchanged lines between snapshots, not whole log copies.
                # Restrict reconstruction to LF-terminated logs without CRs.
                if data.endswith(b'\n') and b'\r' not in data:
                    logs[oid] = tuple(lines.setdefault(line, line) for line in data.splitlines())
            if oid in logs:
                data = LogBytes(data)
                data.oid = oid
            return data
        cls.addClassCleanup(blob.cache_clear)
        def git_bytes(root, *args):
            if root == st.ROOT and len(args) > 1:
                rev = args[1].split(':', 1)[0] if args[0] == 'show' else args[-1]
                if args[0] == 'ls-tree':
                    rev = args[1]
                immutable = len(rev) == 40 and all(c in '0123456789abcdef' for c in rev)
                if immutable and args == ('show', rev + ':log.jsonl'):
                    entry = small(root, 'ls-tree', rev, '--', 'log.jsonl').split()
                    if len(entry) == 4 and entry[1] == b'blob':
                        return blob(entry[2])
                elif immutable and args[0] in ('ls-tree', 'rev-list'):
                    return small(root, *args)
            return git(root, *args)
        cls.git_bytes = staticmethod(git_bytes)
        cls.enterClassContext(patch.object(st, 'git_bytes', new=git_bytes))
        def memo_carry(carry):
            # Keep separate caches for the old and current implementations.
            @lru_cache(maxsize=None)
            def cached(root, head, fix_json):
                return carry(root, head, json.loads(fix_json))
            cls.addClassCleanup(cached.cache_clear)
            def carrying_commit(root, rev, fix):
                if root != st.ROOT:
                    return carry(root, rev, fix)
                head = git(root, 'rev-parse', rev or 'HEAD').decode().strip()
                return cached(root, head, json.dumps(fix, sort_keys=True))
            return carrying_commit
        cls.memo_carry = staticmethod(memo_carry)
        cls.enterClassContext(patch.object(st, 'carrying_commit', new=memo_carry(st.carrying_commit)))

    def setUp(self):
        self.es = list(self.record)
        self.add('forecast', '2026-11-29T00:00:00Z', args={'id': 'V8'}, resolves_by='2026-12-07T00:00:00Z')
        self.op = self.add('push', '2026-11-30T00:00:30Z')

    def add(self, typ, ts, **body):
        seq = self.es[-1]['seq'] + 1
        self.es.append(e(seq, ts, typ, 'counsel' if typ == 'forecast' else 'guy', **body))
        self.es[-1]['sig'] = next(x['sig'] for x in self.record if x['proposer'] == self.es[-1]['proposer'])
        return seq

    def status(self, es=None):
        return st.status(self.es if es is None else es, 'A3', 14, '2026-12-01T00:00:00Z', subject='C2a')

    def test_change_1_window_and_acts(self):
        self.assertEqual(self.status()['window'], 'C2a-3')
        self.assertEqual(self.status()['end'], '2026-12-07T00:00:00Z')
        self.assertEqual(self.status(self.es[:-1])['window'], 'C2a-prime')
        at_end = copy.deepcopy(self.es)
        at_end[-1]['ts'] = '2026-11-30T00:00:00Z'
        self.assertIsNone(st.c2a_third_window(at_end))
        promoted = self.es[:-1] + [e(self.op, '2026-11-30T00:00:00Z', 'decision', 'guy', kind='promote', subject='C2a'),
                                  dict(self.es[-1], seq=self.op + 1)]
        self.assertIsNone(st.c2a_third_window(promoted))
        no_v8 = [x for x in self.es[:-1] if not (x['type'] == 'forecast' and (x['body'].get('args') or {}).get('id') == 'V8')] + self.es[-1:]
        self.assertEqual(st.promotion_line(st.assess(no_v8, 'C2a', '2026-12-01T00:00:00Z', None, None)),
                         'promote C2a: refused: C2a-3 has no promotion forecast before its opening')
        self.assertFalse(st.status(no_v8 + [dict(self.es[-2], seq=self.op + 1)], 'A3', 14,
                                   '2026-12-01T00:00:00Z', subject='C2a')['v5'])
        s = self.status()
        with patch.object(st, 'c2a_tree_evidence', return_value=(True, True, True)), \
                patch.object(st, 'attack_start', return_value=None):
            checks = st.assess_value(s, dict(counted=9000, kernel=0, scope=True), True, st.ROOT, None, [],
                                     [dict(repo='renavondata/jack', time_hkt='2026-11-30 08:00', **{'class': 'repair'})])
        self.assertTrue(checks[2][0])
        self.assertEqual(checks[-1], (False, 'criterion 7: off-log repairs: 1'))
        s.update(subject='C2a', checks=checks)
        self.assertIn(f'window: C2a-3 (third window of C2a, opened seq {self.op})', st.render(s))

    def files(self, pins=()):
        scope = json.dumps(dict(counted=['tests/'], cap=9100))
        with open(st.__file__) as f, open(os.path.join(st.ROOT, 'tools/clerk.py')) as cf:
            src, clerk = f.read(), cf.read()
        return {'judge/scope.json': scope, 'SPEC.md': 'at C1 it is:\n```\n' + scope + '\n```\n',
                'log.jsonl': ''.join(json.dumps(e) + '\n' for e in self.es), 'judge/status.py': src,
                'tools/clerk.py': clerk, 'pins/pins.py': '\n'.join(f'Pin("{n}", t, m)' for n in (*st.VALUE_PINS, *pins))}

    def test_change_2_cap_scope_and_new_pins(self):
        files = self.files(st.THIRD_WINDOW_PINS)
        with tree(files) as (root, start):
            self.assertEqual(st.c2a_tree_evidence(root, start, self.es, self.op), (True, True, True))
            bad = commit(root, {'judge/scope.json': files['judge/scope.json'].replace('9100', '8400')})
            self.assertFalse(st.c2a_tree_evidence(root, bad, self.es, self.op)[0])
            restored = commit(root, {'judge/scope.json': files['judge/scope.json']})
            self.assertFalse(st.c2a_tree_evidence(root, restored, self.es, self.op)[0])
        with tree(self.files()) as (root, start):
            self.assertEqual(st.c2a_tree_evidence(root, start, self.es, self.op), (True, True, False))
            self.add('push', '2026-12-01T00:00:00Z')
            later = commit(root, {'log.jsonl': ''.join(json.dumps(e) + '\n' for e in self.es)})
            self.assertFalse(st.c2a_tree_evidence(root, later, self.es, self.op)[0])

    def test_change_3_names_and_real_process_unchanged(self):
        self.assertIn('C2a-3', st.WINDOW_NAMES)
        self.assertEqual(st.window_bounds(self.es, 'C2a-3'),
                         ('2026-11-30T00:00:30Z', '2026-12-07T00:00:00Z', '2026-12-07T00:00:00Z'))
        for subject, ts, name in [('C2a', '2026-11-29T00:00:00Z', 'C2a-prime'),
                                  ('C2a', '2026-12-01T00:00:00Z', 'C2a-3'),
                                  ('C2a-3', '2026-12-01T00:00:00Z', 'C2a-3'),
                                  ('C2a-prime', '2026-12-01T00:00:00Z', None)]:
            veto = e(self.op + 1, ts, 'decision', 'guy', kind='veto', subject=subject)
            self.assertEqual([n for n in ('C2a', 'C2a-prime', 'C2a-3') if st.names_window(self.es, veto, 'veto', n)],
                             [name] if name else [])
        old = types.ModuleType('previous_status')
        old.__file__ = st.__file__
        exec(compile(st.git_bytes(st.ROOT, 'show', 'cbdac17b:judge/status.py'), old.__file__, 'exec'), old.__dict__)
        old.git_bytes = self.git_bytes
        old.carrying_commit = self.memo_carry(old.carrying_commit)
        before, after = old.window_fixes(self.record), st.window_fixes(self.record)
        self.assertEqual(after, before)
        opening = st.c1b_window(self.record)[0]
        self.assertEqual(st.item_process(self.record, opening, window_fixes=after),
                         old.item_process(self.record, opening, window_fixes=before))

    def test_change_4_process_reads_judge_source(self):
        files = self.files(st.THIRD_WINDOW_PINS)
        with tree(files) as (root, start):
            self.assertTrue(st.c2a_tree_evidence(root, start, self.es, self.op)[1])
            changed = files['judge/status.py'].replace('P0 = Fraction(6, 11)', 'P0 = Fraction(1, 2)')
            head = commit(root, {'judge/status.py': changed})
            self.assertFalse(st.c2a_tree_evidence(root, head, self.es, self.op)[1])

    def test_change_5_late_reports_belong_to_third_window(self):
        def check(es, window, reports, expected):
            s = self.status(es)
            s['window'] = window
            process = dict(items=[], late_reports=reports)
            with patch.object(st, 'c2a_tree_evidence', return_value=(True, True, True)), \
                    patch.object(st, 'attack_start', return_value='2026-10-31T00:00:00Z'), \
                    patch.object(st, 'window_fixes', return_value=set()), \
                    patch.object(st, 'item_process', return_value=process), \
                    patch.object(st, 'score_items', return_value=dict(items=[], E=20)):
                checks = st.assess_value(s, dict(counted=0, kernel=0, scope=True), True, st.ROOT, None, [], [])
            self.assertEqual(checks[5][0], expected == 0)
            self.assertTrue(checks[5][1].endswith(f'late repairs {expected}'))
            self.assertEqual(s['late_reports'], reports)
        check(self.es, 'C2a-3', [5877, 5878, 5936], 0)
        check(self.es, 'C2a-3', [5877, self.op + 1], 1)
        check(self.es, 'C2a-prime', [1, 5877], 2)

    def test_change_6_veto_reads_prefix_but_keeps_current_overdue(self):
        # A small C1a log also checks that ending is not confined to C2a.
        es = [e(0, '2026-11-01T00:00:00Z', 'amend', 'guy', id='A3'),
              e(1, '2026-11-01T00:00:01Z', 'amend', 'guy', id='A6', activate_at=3),
              e(2, '2026-11-01T01:00:00Z', 'decision', 'guy', kind='veto', subject='C1a'),
              e(3, '2026-11-02T00:00:00Z', 'forecast', 'counsel', resolves_by='2026-11-04T00:00:00Z'),
              e(4, '2026-11-03T00:00:00Z', 'decision', 'guy', kind='veto', subject='C1a'),
              e(5, '2026-11-03T00:00:00Z', 'forecast', 'counsel', resolves_by='2026-11-06T00:00:00Z'),
              e(6, '2026-11-05T00:00:00Z', 'decision', 'guy', kind='veto', subject='C1a')]
        context = dict(es=es, subject='C1a', as_of='2026-11-07T00:00:00Z', root=None, rev='c',
                       run=dict(path=st.WORKFLOW, event='push', head_branch='main', head_sha='c',
                                conclusion='success', updated_at='2026-11-04T00:00:00Z'))
        with patch.object(st, 'tree_facts', return_value=dict(counted=0, kernel=0, scope=True)):
            now = st.assess(**context)
            ended = st.report(**context)
            expected = st.assess(**dict(context, es=es[:5], as_of=es[4]['ts']))
            expected.update(overdue=now['overdue'], repairs=[])
            self.assertEqual(ended, expected)
            self.assertEqual((ended['forecasts'], ended['prefix_last_seq']), (1, 4))
            self.assertEqual(ended['end'], '2026-11-15T00:00:00Z')
            self.assertFalse(ended['checks'][0][0])
            for prefix in (es[:5], es[:6]):
                self.assertEqual(st.report(**dict(context, es=prefix))['as_of'], es[4]['ts'])
            for modified in ([es[0], *es[2:]], [es[0], dict(es[1], body=dict(id='A6', activate_at=10)), *es[2:]],
                             [*es[:2], dict(es[4], ts='2026-11-16T00:00:00Z')]):
                args = dict(context, es=modified, as_of='2026-11-20T00:00:00Z')
                self.assertEqual(st.report(**args)['as_of'], args['as_of'])
