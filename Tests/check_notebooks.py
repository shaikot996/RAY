"""Audit the editable notebook inputs and public symbol coverage."""
from pathlib import Path
import re, json
root=Path(__file__).resolve().parents[1]
api=set(re.findall(r'^(\w+)::usage', (root/'Kernel/RAY.wl').read_text(),re.M))
files=sorted((root/'Examples').glob('*.nb'))
assert len(files)>=10
total=0
seen=set()
for p in files:
    s=p.read_text()
    cells=re.findall(r'Cell\[BoxData\[("(?:[^"\\]|\\.)*")\], "Input"\]',s)
    assert len(cells)==s.count('"Input"]') and len(cells)>=6,p
    inputs=[json.loads(c.replace(r'\:',r'\u')) for c in cells]
    assert 'NotebookDirectory[]' in inputs[0] and 'RAYVersion' in inputs[1]
    calls=set(re.findall(r'\b(?:RAY\w+|RAW)\b','\n'.join(inputs)))
    seen.update(calls)
    total+=len(inputs)
    print(p.name,len(inputs))
assert not api-seen,sorted(api-seen)
print(len(files),'notebooks,',total,'input cells,',len(api),'public symbols referenced')
