"""Exercise actual loader decisions with local release fixtures, never a user installation."""
from pathlib import Path
from tempfile import TemporaryDirectory
import subprocess, hashlib
root=Path(__file__).resolve().parents[1]
loader=(root/'Tools/AutoLoader.wl').read_text()
# Mathics lacks these front-end/network and overwrite operations.
loader=loader.replace('StringStartsQ[','starts[').replace('StringEndsQ[','ends[').replace('CreateUUID[]','"fixture"')
loader=loader.replace('Import["https://api.github.com/repos/shaikot996/RAY/releases/latest","RawJSON"]','metadata[]').replace('Import[base<>"SHA256SUMS.txt","Text"]','manifest').replace('URLDownload[url,path]','CopyFile["remote",path]').replace('RenameFile[stage,pkg,OverwriteTarget->True]','replace[stage,pkg]').replace('CopyFile[pkg,backup,OverwriteTarget->True]','CopyFile[pkg,backup]')
setup='''
starts[s_String,p_String]:=StringTake[s,StringLength[p]]===p;
ends[s_String,p_String]:=StringTake[s,-StringLength[p]]===p;
replace[a_,b_]:=(DeleteFile[b];RenameFile[a,b]);
'''
def package(v):
    return ('(* RAY standalone v'+v+' test *)\nBeginPackage["RAY' + chr(96) + '"];\n$RAYVersion = "'+v+'";\nPrint["LOADED '+v+'"];\n(*'+' '*21000+'*)\nEndPackage[];\n').encode()
with TemporaryDirectory() as tmp:
    base=Path(tmp)
    lines=[setup]
    for i,(mode,v) in enumerate([('upgrade','1.10.0'),('same','1.7.1'),('older','1.6.0'),('badsha','1.9.0'),('wrongversion','1.9.0'),('invalid','bad'),('offline','1.8.0'),('timeout','1.9.0'),('duplicate','1.8.0'),('locked','1.8.0')]):
        d=base/str(i);d.mkdir()
        (d/'RAY.wl').write_text(loader)
        (d/'RAY-current.wl').write_bytes(package('1.7.1'))
        if mode=='locked':(d/'RAY-current.wl.lock').mkdir()
        new=package(v if mode!='wrongversion' else '1.9.1')
        (d/'remote').write_bytes(new)
        digest='0'*64 if mode=='badsha' else hashlib.sha256(new).hexdigest()
        manifest=(digest+'  RAY.wl\\n')*(2 if mode=='duplicate' else 1)
        data='$Failed' if mode=='timeout' else '<|"tag_name"->"v'+v+'"|>'
        lines.append(f'SetDirectory["{d}"]; Global`$RAYOffline={mode=="offline"}; metadata[]:=({data}); manifest="{manifest}"; Get["{d}/RAY.wl"];')
    (base/'check.wl').write_text('\n'.join(lines))
    out=subprocess.run(['mathics','-q','-f',str(base/'check.wl')],cwd=tmp,capture_output=True,text=True,timeout=100,check=True).stdout
    print(out[:1000])
    assert [l for l in out.splitlines() if l.startswith('LOADED')]==['LOADED 1.10.0']+['LOADED 1.7.1']*9
    assert (base/'0/RAY-current.wl.previous').read_bytes()==package('1.7.1')
    for i in range(1,10):assert (base/str(i)/'RAY-current.wl').read_bytes()==package('1.7.1')
    assert not list(base.glob('*/*.stage-*'))
    print('10 loader scenarios passed')
