(* RAY auto-loader v1. Loads a verified release before evaluating any RAY definitions. *)
Module[{root=DirectoryName[$InputFileName],pkg,backup,stage,version,parts,newer,
  checksum,check,fetch,run,selected,lock,owned=False},
 pkg=FileNameJoin[{root,"RAY-current.wl"}];
 backup=pkg<>".previous";lock=pkg<>".lock";
 parts[s_String]:=If[StringMatchQ[s,RegularExpression["[0-9]+[.][0-9]+[.][0-9]+"]],
  FromDigits /@ StringSplit[s,"."],$Failed];
 newer[a_String,b_String]:=Module[{x=parts[a],y=parts[b]},
  ListQ[x]&&ListQ[y]&&x=!=y&&OrderedQ[{y,x}]];
 version[path_]:=Module[{txt,hits},
  If[!FileExistsQ[path]||FileByteCount[path]<20000,Return[$Failed]];
  txt=Quiet[Import[path,"Text"]];
  If[!StringQ[txt]||!StringStartsQ[txt,"(* RAY standalone v"]||
    !StringContainsQ[txt,"BeginPackage["]||!StringEndsQ[StringTrim[txt],"EndPackage[];"],Return[$Failed]];
  hits=First[StringSplit[StringDrop[txt,StringLength["(* RAY standalone v"]]," "]];
  If[ListQ[parts[hits]]&&StringContainsQ[txt,"\n$RAYVersion = \""<>hits<>"\";"],hits,$Failed]];
 checksum[txt_String]:=Module[{lines},
  lines=Select[StringSplit /@ StringSplit[txt,"\n"],Length[#]===2&&Last[#]==="RAY.wl"&];
  If[Length[lines]===1&&StringMatchQ[lines[[1,1]],RegularExpression["[a-fA-F0-9]{64}"]],
    ToLowerCase[lines[[1,1]]],$Failed]];
 check[]:=Import["https://api.github.com/repos/shaikot996/RAY/releases/latest","RawJSON"];
 fetch[url_,path_]:=URLDownload[url,path];
 run[]:=Module[{data,tag,v,base,sum,hash,local},
  local=version[pkg];
  If[!StringQ[local],Return[$Failed]];
  data=Quiet[Check[TimeConstrained[check[],5,$Failed],$Failed]];
  If[!AssociationQ[data],Return[$Failed]];
  tag=data["tag_name"];
  If[!StringQ[tag]||!StringStartsQ[tag,"v"],Return[$Failed]];
  v=StringDrop[tag,1];
  If[!ListQ[parts[v]],Return[$Failed]];
  If[!newer[v,local],Return[pkg]];
  base="https://github.com/shaikot996/RAY/releases/download/"<>tag<>"/";
  sum=Quiet[Check[TimeConstrained[Import[base<>"SHA256SUMS.txt","Text"],6,$Failed],$Failed]];
  If[!StringQ[sum]||!StringQ[hash=checksum[sum]],Return[$Failed]];
  stage=pkg<>".stage-"<>CreateUUID[];
  If[Quiet[Check[TimeConstrained[fetch[base<>"RAY.wl",stage],20,$Failed],$Failed]]===$Failed||
    !FileExistsQ[stage]||FileHash[stage,"SHA256","HexString"]=!=hash||version[stage]=!=v,Return[$Failed]];
  If[!StringQ[Quiet[Check[CreateDirectory[lock],$Failed]]],Return[$Failed]];
  owned=True;
  If[version[pkg]=!=local,Return[$Failed]];
  If[!StringQ[CopyFile[pkg,backup,OverwriteTarget->True]]||
     FileHash[backup,"SHA256"]=!=FileHash[pkg,"SHA256"],Return[$Failed]];
  If[!StringQ[RenameFile[stage,pkg,OverwriteTarget->True]],Return[$Failed]];
  Print["RAY updated from ",local," to ",v,"."];pkg];
 selected=If[TrueQ[Global`$RAYOffline],pkg,Quiet[run[]]];
 If[StringQ[stage]&&FileExistsQ[stage],Quiet[DeleteFile[stage]]];
 If[owned,Quiet[DeleteDirectory[lock]]];
 If[selected=!=pkg,Print["RAY update unavailable. Loading the local package."]];
 If[!StringQ[version[pkg]],pkg=backup];
 If[StringQ[version[pkg]],Get[pkg],Print["No usable local RAY package. Reinstall RAY.wl."];$Failed]
]
