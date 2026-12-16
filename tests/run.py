"""Run standalone Lua 5.1 cases from the checkout using lupa 2.8."""
from pathlib import Path
import os
import sys

root = Path(__file__).resolve().parents[1]
os.chdir(root)
sys.path.append(str(root.parent / 'tools' / 'python'))
from lupa.lua51 import LuaRuntime
from regressions import check_links, discover

cases = [Path(p) for p in sys.argv[1:]] or discover()
for case in cases:
    vm = LuaRuntime(unpack_returned_tuples=True)
    result = vm.execute(case.read_text(encoding='utf-8-sig'), name='@'+case.as_posix())
    if case.name == "preservation.lua":
        check_links(result)
    if case.name == "coverage.lua":
        header = "instance,floor,route,visit,leg,firstPoint,lastPoint,markers\n"
        assert (root / "audit/route-gaps.csv").read_text(encoding="utf-8") == header + result
    print('PASS', case.as_posix(), flush=True)
print(f'{len(cases)} Lua 5.1 scripts passed')
