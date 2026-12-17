"""Check the actual matching pair, load all five manifests and run client mocks."""
from pathlib import Path
from tempfile import TemporaryDirectory
from zipfile import ZipFile
import hashlib
import json
import os
import shutil
import sys

root = Path(__file__).resolve().parents[1]
sys.path.append(str(root.parent / "tools" / "python"))
from lupa.lua51 import LuaRuntime
from regressions import check_links, discover

def digest(data):
    return hashlib.sha256(data).hexdigest()

def main(archive):
    denied = json.loads((root / 'tools/ResearchOnly.json').read_text())
    with ZipFile(archive) as addon, ZipFile(archive.with_name(archive.stem + "-Source.zip")) as source:
        assert len(source.namelist()) == len(set(source.namelist()))
        assert len(addon.namelist()) == len(set(addon.namelist()))
        for archive_file in (addon,source):
            names=set()
            for name in archive_file.namelist():
                parts=name.split('/')
                assert not any(p in ('', '.', '..') or ':' in p or '\\' in p for p in parts), name
                assert name.casefold() not in names, name
                names.add(name.casefold())
            checksum=archive_file.filename+'.sha256'
            assert digest(Path(archive_file.filename).read_bytes())==Path(checksum).read_text(encoding='utf-8-sig').split()[0].lower()
        assert set(addon.namelist()) < set(source.namelist())
        for name in addon.namelist():
            assert addon.read(name) == source.read(name), name
            assert name.startswith(('ToonKit/', 'ToonKit_Walking'))
            assert not name.endswith(('/SOURCE-MANIFEST.json', '/AGENTS.md'))
        manifest = json.loads(source.read('ToonKit/SOURCE-MANIFEST.json'))
        assert manifest['profile'] == 'redistributable'
        pins = {r['sha256'] for r in manifest['sources']}
        assert not pins.intersection(denied.values())
        seen = set()
        for name in source.namelist():
            checksum = digest(source.read(name))
            assert checksum not in denied.values(), name
            if name.startswith('.sources/'):
                assert name.startswith('.sources/content/') and checksum in pins, name
                seen.add(checksum)
        assert pins == seen
        for name in ('COPYING.txt', 'LICENSE.txt', 'NOTICE.txt'):
            path = 'ToonKit/Licenses/ForeverDB.net/' + name
            assert addon.read(path) == (root / path).read_bytes(), path
        assert b'Data from ForeverDB.net (https://foreverdb.net)' in addon.read('ToonKit/SOURCES.md')
        assert b'-- Data: ForeverDB.net (https://foreverdb.net)' in addon.read('ToonKit/Data/Distribution.lua')
        assert 'tools/Extract-ForeverRecipes.py' in source.namelist()
        print("Verified all runtime bytes and the research exclusion list", flush=True)
        with TemporaryDirectory(dir=root.parent) as td:
            addon.extractall(td)
            shutil.copytree(root / "tests", Path(td) / "tests")
            previous = os.getcwd()
            os.chdir(td)
            try:
                for case in discover():
                    result = LuaRuntime(unpack_returned_tuples=True).execute(
                        case.read_text(encoding='utf-8-sig'), name='@' + case.as_posix())
                    if case.name == "preservation.lua":
                        check_links(result)
                    if case.name == "coverage.lua":
                        header="instance,floor,route,visit,leg,firstPoint,lastPoint,markers\n"
                        assert (root / "audit/route-gaps.csv").read_text(encoding="utf-8")==header+result
                    print("PASS packaged", case.stem, flush=True)
            finally:
                os.chdir(previous)

if __name__ == "__main__":
    main(Path(sys.argv[1]).resolve())
