"""The exhaustive carrying rule against the candidate scan, including hostile logs."""
import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

from judge import judge as j


SOURCE = Path(j.__file__).resolve()
ROOT = Path(__file__).resolve().parents[1]
PROMOTE = b'{"type":"decision","body":{"kind":"promote"},"seq":0}'
SECOND = b'{"type":"decision","body":{"kind":"promote"},"seq":1}'
MUTANTS = (
    ('merge-diffs', '"--diff-merges=separate", ', '', 'merge'),
    ('first-parent', '"--full-history"', '"--first-parent"', 'parents'),
    ('tree', 'and b"log.jsonl/" in row:', 'and False:', 'tree'),
    ('binary', '"--text",', '', 'nul'),
    ('no-additions', 'found[row[1:]].add(current)', 'pass', 'move'),
    ('gitlink', 'elif row.startswith(b"+Subproject commit "):', 'elif False:', 'gitlink'),
    ('submodule', '"--submodule=short", ', '', 'gitlink-config'),
    ('ignored', '"--ignore-submodules=none", ', '', 'gitlink-ignored'),
    ('encoding', '"-c", "i18n.logOutputEncoding=UTF-8", ', '', 'encoding'),
)


def rules(repo, heads, wanted, module=j):
    try:
        return carrying_rules(repo, heads, wanted, module)
    except Exception as error:
        raise AssertionError(f'carrying rule raised {type(error).__name__}: {error}') from error


def carrying_rules(repo, heads, wanted, module):
    """Keep rev-list order and the old holds predicate, including tree/symlink show."""
    parents = dict((p[0], p[1:]) for row in j.git(repo, 'rev-list', '--parents', *heads).splitlines()
                   if (p := row.split()))
    candidates = module.adders(repo, heads, wanted)
    roots = {c for c, ps in parents.items() if not ps}
    old, new = {}, {}
    for line in wanted:
        membership = {}
        def holds(sha):
            if sha not in membership:
                membership[sha] = line in j.split_lines(j.show(repo, sha, j.LOG) or b'')
            return membership[sha]
        old[line] = [c for c, ps in parents.items() if holds(c) and not any(holds(p) for p in ps)]
        selected = candidates[line] | roots
        new[line] = [c for c, ps in parents.items()
                     if c in selected and holds(c) and not any(holds(p) for p in ps)]
    return old, new


class PromotionScan(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.base = Path(self.tmp.name)
        self.serial = 0

    def git(self, repo, *args, check=True):
        result = subprocess.run(['git', '-C', str(repo), *args], capture_output=True,
                                env=dict(os.environ, GIT_AUTHOR_NAME='scan', GIT_AUTHOR_EMAIL='scan@invalid',
                                         GIT_COMMITTER_NAME='scan', GIT_COMMITTER_EMAIL='scan@invalid'))
        if check:
            self.assertEqual(result.returncode, 0, result.stderr.decode(errors='replace'))
        return result.stdout.decode().strip()

    def commit(self, repo, data=None):
        path = repo / 'log.jsonl'
        if data is not None:
            if path.is_symlink() or path.is_file():
                path.unlink()
            elif path.is_dir():
                shutil.rmtree(path)
            path.write_bytes(data)
        self.git(repo, 'add', '-A')
        self.serial += 1
        self.git(repo, 'commit', '-qm', 'scan ' + str(self.serial), '--allow-empty', '--no-gpg-sign')
        return self.git(repo, 'rev-parse', 'HEAD')

    def fixture(self, kind):
        repo = self.base / kind
        repo.mkdir()
        self.git(repo, 'init', '-q')
        self.git(repo, 'config', 'commit.gpgsign', 'false')
        line = PROMOTE + (b'\r' if kind == 'cr' else b'')
        wanted = {line}
        if kind == 'root':
            self.commit(repo, line + b'\n')
        else:
            root = self.commit(repo, b'other\n')
            if kind.startswith('gitlink'):
                (repo / 'log.jsonl').unlink()
                def link(oid):
                    self.git(repo, 'update-index', '--add', '--cacheinfo', '160000,' + oid + ',log.jsonl')
                    self.git(repo, 'commit', '-qm', 'gitlink', '--no-gpg-sign')
                if kind == 'gitlink-ignored':
                    (repo / '.gitmodules').write_text('[submodule "log"]\npath = log.jsonl\nignore = all\n')
                    self.git(repo, 'add', '.gitmodules')
                    link(self.git(repo, 'rev-parse', root + ':log.jsonl'))
                else:
                    self.git(repo, 'checkout', '-qb', 'side')
                if kind == 'gitlink-tag':
                    self.git(repo, '-c', 'tag.gpgSign=false', 'tag', '-a', 'carrying', '-m', line.decode(), root)
                    oid = self.git(repo, 'rev-parse', 'refs/tags/carrying')
                else:
                    oid = subprocess.check_output(['git', '-C', str(repo), 'hash-object', '-w', '--stdin'],
                                                  input=line + b'\n').decode().strip()
                link(oid)
                if kind != 'gitlink-ignored':
                    self.git(repo, 'checkout', '-qb', 'left', root)
                    self.commit(repo, line + b'\n')
                    self.git(repo, 'merge', '-s', 'ours', '--no-edit', 'side')
                if kind == 'gitlink-config':
                    self.git(repo, 'config', 'diff.submodule', 'log')
            elif kind in ('parents', 'merge'):
                self.git(repo, 'checkout', '-qb', 'side')
                side = self.commit(repo, line + b'\n')
                self.git(repo, 'checkout', '-qb', 'left', root)
                if kind == 'parents':
                    self.commit(repo, line + b'\n')
                    self.git(repo, 'merge', '--no-ff', '--no-edit', side)
                else:
                    self.commit(repo, b'left\n')
                    self.git(repo, 'merge', '--no-ff', '--no-commit', side, check=False)
                    self.commit(repo, b'merge\n' + SECOND + b'\n')
                    wanted.add(SECOND)
            elif kind == 'tree':
                # git show of a tree lists this filename as a whole line.
                (repo / 'log.jsonl').unlink()
                (repo / 'log.jsonl').mkdir()
                (repo / 'log.jsonl' / line.decode()).write_bytes(b'content')
                self.commit(repo)
            elif kind == 'symlink':
                (repo / 'log.jsonl').unlink()
                (repo / 'log.jsonl').symlink_to(line.decode())
                self.commit(repo)
            elif kind == 'two':
                self.commit(repo, line + b'\n')
                self.commit(repo, line + b'\n' + SECOND + b'\n')
                wanted.add(SECOND)
            else:
                data = b'\0\n' if kind == 'nul' else b''
                self.commit(repo, data + line + b'\nother\n')
                if kind == 'move':
                    self.commit(repo, b'other\n' + line + b'\n')
                    self.commit(repo, b'other\n')
                    self.commit(repo, line + b'\nother\n')
            if kind == 'encoding':
                self.git(repo, 'config', 'i18n.logOutputEncoding', 'UTF-16')
        return str(repo), ['HEAD'], wanted

    def agree(self, kind):
        repo, heads, wanted = self.fixture(kind)
        old, new = rules(repo, heads, wanted)
        self.assertTrue(all(old.values()), 'the fixture must actually carry every wanted line')
        self.assertEqual(old, new)

    def test_root(self):
        self.agree('root')

    def test_moved_removed_readded(self):
        self.agree('move')

    def test_two_promotions(self):
        self.agree('two')

    def test_two_parents(self):
        self.agree('parents')

    def test_merge_adds_line(self):
        self.agree('merge')

    def test_tree(self):
        self.agree('tree')

    def test_symbolic_link(self):
        self.agree('symlink')

    def test_carriage_return(self):
        self.agree('cr')

    def test_nul(self):
        self.agree('nul')

    def test_gitlink_blob(self):
        self.agree('gitlink')

    def test_gitlink_submodule_config(self):
        self.agree('gitlink-config')

    def test_gitlink_ignored(self):
        self.agree('gitlink-ignored')

    def test_gitlink_tag(self):
        self.agree('gitlink-tag')

    def test_log_output_encoding(self):
        self.agree('encoding')

    def test_nine_mutants(self):
        source = SOURCE.read_text()
        for name, before, after, kind in MUTANTS:
            with self.subTest(mutant=name):
                self.assertEqual(source.count(before), 1, 'mutant edit must have exactly one target')
                path = self.base / (name + '.py')
                path.write_text(source.replace(before, after))
                spec = importlib.util.spec_from_file_location('scan_mutant_' + name, path)
                module = importlib.util.module_from_spec(spec)
                spec.loader.exec_module(module)
                repo, heads, wanted = self.fixture(kind)
                old, control = rules(repo, heads, wanted)
                self.assertEqual(old, control)
                try:
                    result = rules(repo, heads, wanted, module)
                except AssertionError:
                    continue  # Raising, as well as disagreement, kills a mutant.
                self.assertNotEqual(*result, 'mutant must miss a carrying commit')

    @unittest.skipUnless(os.environ.get('JACK_SCAN_HISTORY') == '1',
                         'full-history scan is opt-in: set JACK_SCAN_HISTORY=1')
    def test_checkout_history(self):
        repo = str(ROOT)
        if j.git(repo, 'rev-parse', '--is-shallow-repository') == 'true':
            self.skipTest('checkout is shallow; fetch full history first')
        wanted = set()
        for line in j.split_lines(j.show(repo, 'HEAD', j.LOG)):
            entry = json.loads(line)
            if entry.get('type') == 'decision' and entry.get('body', {}).get('kind') == 'promote':
                wanted.add(line)
        self.assertTrue(wanted, 'history must contain promotions')
        self.assertEqual(*rules(repo, ['HEAD'], wanted))


if __name__ == '__main__':
    unittest.main()
