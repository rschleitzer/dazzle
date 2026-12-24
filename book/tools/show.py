#!/usr/bin/env python3
# show.py <dir> : every bench listing and every other expected output of a chapter directory
import sys, os, glob, re
S = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
src = open(S + '/tools/build.py').read().split('names = sys.argv')[0].replace('__file__', repr(S + '/tools/build.py'))
exec(src)
d = sys.argv[1]
for p in sorted(glob.glob(f'{EX}/{d}/*.dsl')):
    name = os.path.basename(p)
    text = open(p).read()
    if re.search(r"\((?:root|element\s+\S+)\s*\(try\b", text):
        print('---', name)
        try: print(bench(f'{d}/{name}'))
        except SystemExit as e:
            print('!!', e); print(open(f'{EX}/{d}/expected/{name[:-4]}.err').read())
    else:
        for ext in ('err', 'out'):
            q = f'{EX}/{d}/expected/{name[:-4]}.{ext}'
            if os.path.exists(q): print('---', os.path.basename(q)); print(open(q).read())
