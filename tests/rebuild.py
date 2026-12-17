"""Prove that the reviewed source ZIP rebuilds every byte of the installable.

Run on locally generated artifacts only. Use the checkout's trusted packager
and require byte-identical tools before invoking scripts in the unpacked tree.
"""
from hashlib import sha256
from pathlib import Path
from tempfile import TemporaryDirectory
from zipfile import ZipFile
import os
import subprocess
import sys

root = Path(__file__).resolve().parents[1]


def verified(path):
    expected = Path(str(path) + '.sha256').read_text(encoding='utf-8-sig').split()[0]
    assert sha256(path.read_bytes()).hexdigest() == expected.lower(), path
    return ZipFile(path)


def check(archive):
    source = archive.with_name(archive.stem + '-Source.zip')
    with TemporaryDirectory(dir=root.parent, prefix='tk-rebuild-') as work:
        stage = Path(work)
        with verified(source) as inputs:
            names = set()
            for name in inputs.namelist():
                assert name.casefold() not in names and ':' not in name and '\\' not in name
                assert not any(p in ('', '.', '..') for p in name.split('/'))
                names.add(name.casefold())
                if name.startswith('tools/'):
                    assert inputs.read(name) == (root / name).read_bytes(), name
            inputs.extractall(work)
        env = dict(os.environ, RUNNER_TEMP=work)
        subprocess.run(['pwsh', '-NoProfile', '-File', './tools/Package-Review.ps1',
                        '-Destination', 'review'], cwd=stage, env=env, check=True)
        for path in (archive, source):
            with verified(path) as original, verified(stage / 'review' / path.name) as rebuilt:
                assert sorted(original.namelist()) == sorted(rebuilt.namelist()), path
                for name in original.namelist():
                    data = original.read(name)
                    assert data == rebuilt.read(name), name
                    if path == archive:
                        assert data == (root / name).read_bytes(), name
                print('Independent source rebuild matches', path.name, len(original.namelist()), 'files')


if __name__ == '__main__':
    check(Path(sys.argv[1]).resolve())
