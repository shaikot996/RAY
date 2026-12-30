"""Regenerate the embedded loader and both standalone files from repository sources."""
from pathlib import Path as P
import re,json
root=P(__file__).resolve().parents[1]
path=root/'Kernel/RAYDownloads.wl'
loader=(root/'Tools/AutoLoader.wl').read_text()
path.write_text(path.read_text().split('rayAutoLoaderSource=')[0].rstrip()+'\nrayAutoLoaderSource='+json.dumps(loader,ensure_ascii=False)+';\n')
s=(root/'Kernel/RAY.wl').read_text()
v=re.search(r'\$RAYVersion = "([^"]+)"',s)[1]
s=re.sub(r'^Get\[FileNameJoin.*?"(RAY\w+.wl)"\}\]\];',lambda m:'(* --- Embedded Kernel/'+m[1]+' --- *)\n'+(root/'Kernel'/m[1]).read_text().strip()+'\n',s,flags=re.M)
for f in ['RAY.wl','RAYStandalone.wl']:
    (root/f).write_text('(* RAY standalone v'+v+' — evolving internal geometry. *)\n\n'+s)
