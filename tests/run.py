"""Run standalone Lua 5.1 cases from the checkout using lupa 2.8."""
from pathlib import Path
import os
import sys

root = Path(__file__).resolve().parents[1]
os.chdir(root)
sys.path.append(str(root.parent / 'tools' / 'python'))
from lupa.lua51 import LuaRuntime

cases = [Path(p) for p in sys.argv[1:]] or sorted(Path('tests').glob('*.lua'))
for case in cases:
    vm = LuaRuntime(unpack_returned_tuples=True)
    vm.execute(case.read_text(encoding='utf-8-sig'), name='@'+case.as_posix())
    print('PASS', case.as_posix(), flush=True)
print(f'{len(cases)} Lua 5.1 scripts passed')
