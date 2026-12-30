(* ::Package:: *)
(* Verified RAY.wl updater; FileHash uses raw file bytes. *)
Options[RAYUpdateStandalone]={"Destination"->Automatic,"VerifySHA256"->True};
Options[RAYUpdate]=Options[RAYUpdateStandalone];
RAYUpdate[opts:OptionsPattern[]]:=RAYUpdateStandalone[
 "Destination"->OptionValue["Destination"],
 "VerifySHA256"->OptionValue["VerifySHA256"]];
RAYUpdateStandalone[OptionsPattern[]]:=Module[
 {dest=OptionValue["Destination"],verify=OptionValue["VerifySHA256"],
  uri="https://github.com/shaikot996/RAY/releases/latest/download/",
  sourceTemp,shaTemp,dl,shaDl,checks,entries,matched,
  expected,actual,txt,result,back="",ok=False},
 If[dest===Automatic,
   dest=rayDefaultUpdateTarget[]];
 If[!StringQ[dest]||StringLength[dest]===0,
  Return[rayFail["RAYUpdate: invalid destination."]]];
 If[!DirectoryQ[DirectoryName[dest]],
  If[Quiet@Check[CreateDirectory[DirectoryName[dest],
    CreateIntermediateDirectories->True];True,$Failed]=!=True,
   Return[rayFail["RAYUpdate: cannot create destination directory."]]]];
 sourceTemp=CreateTemporary[];shaTemp=CreateTemporary[];
 result=Catch[
  dl=Quiet@Check[URLDownload[uri<>"RAY.wl",sourceTemp],$Failed];
  If[dl===$Failed||!FileExistsQ[sourceTemp]||FileByteCount[sourceTemp]<20000,
    Throw[rayFail["RAYUpdate: unable to download RAY.wl."]]];
  txt=Quiet@Check[Import[sourceTemp,"Text"],$Failed];
  If[txt===$Failed||!StringContainsQ[txt,"BeginPackage["]||
    !StringContainsQ[txt,"EndPackage[]"]||
    !StringContainsQ[txt,"$RAYVersion"],
    Throw[rayFail["RAYUpdate: invalid downloaded package."]]];
  If[TrueQ[verify],
   shaDl=Quiet@Check[URLDownload[uri<>"SHA256SUMS.txt",shaTemp],$Failed];
   If[shaDl===$Failed||!FileExistsQ[shaTemp],
     Throw[rayFail["RAYUpdate: checksum file unavailable."]]];
   checks=Quiet@Check[Import[shaTemp,"Text"],$Failed];
   If[!StringQ[checks],
     Throw[rayFail["RAYUpdate: cannot read checksums."]]];
   entries=StringSplit[StringTrim[#]]& /@ StringSplit[checks,"\n"];
   matched=Select[entries,Length[#]>=2&&Last[#]==="RAY.wl"&];
   If[Length[matched]=!=1||
      !StringMatchQ[First[matched[[1]]],
       RegularExpression["[A-Fa-f0-9]{64}"]],
     Throw[rayFail["RAYUpdate: missing or ambiguous RAY.wl checksum."]]];
   expected=ToLowerCase[First[matched[[1]]]];
   actual=ToLowerCase[FileHash[sourceTemp,"SHA256","HexString"]];
   If[!StringQ[actual]||actual=!=expected,
     Throw[rayFail["RAYUpdate: SHA256 mismatch. Existing file preserved."]]];
  ];
  If[FileExistsQ[dest],
   back=dest<>".previous";
   If[FileExistsQ[back],DeleteFile[back]];
   If[Quiet@Check[CopyFile[dest,back];True,$Failed]=!=True,
     Throw[rayFail["RAYUpdate: backup failed."]]]];
  If[Quiet@Check[CopyFile[sourceTemp,dest,OverwriteTarget->True];True,$Failed]=!=True,
     Throw[rayFail["RAYUpdate: installation failed."]]];
  If[TrueQ[verify]&&
     ToLowerCase[FileHash[dest,"SHA256","HexString"]]=!=expected,
    If[back=!=""&&FileExistsQ[back],
      CopyFile[back,dest,OverwriteTarget->True],
      If[FileExistsQ[dest],DeleteFile[dest]]];
    Throw[rayFail["RAYUpdate: installed checksum mismatch; original restored."]]];
  ok=True;dest
 ];
 If[FileExistsQ[sourceTemp],DeleteFile[sourceTemp]];
 If[FileExistsQ[shaTemp],DeleteFile[shaTemp]];
 If[ok,Print["RAY.wl verified and installed: ",dest,
   ". Restart kernel and run Needs[\"RAY"<>FromCharacterCode[96]<>"\"]."]];
 result
];
$rayHelpRows=Join[$rayHelpRows,{
 {"RAYUpdate[]","Verify SHA256 and install the latest RAY.wl, backing up the previous version."},
 {"RAYUpdateStandalone[]","Compatibility alias of RAYUpdate[]; the installed file is RAY.wl."}
}];

(* Explicit network check only. Never evaluate downloaded text. *)
rayVersionParts[s_String]:=If[StringMatchQ[s,RegularExpression["[0-9]+[.][0-9]+[.][0-9]+"]],
 FromDigits /@ StringSplit[s,"."],$Failed];
rayVersionNewer[a_String,b_String]:=Module[{x=rayVersionParts[a],y=rayVersionParts[b]},
 If[x===$Failed||y===$Failed,Return[$Failed]];
 x=!=y && OrderedQ[{y,x}]];
RAYCheckUpdate[]:=Module[{data,tag,latest,new},
 data=Quiet@Check[Import["https://api.github.com/repos/shaikot996/RAY/releases/latest","RawJSON"],$Failed];
 If[!AssociationQ[data],Return[rayFail["RAYCheckUpdate: cannot read GitHub release metadata."]]];
 tag=data["tag_name"];
 If[!StringQ[tag]||!StringStartsQ[tag,"v"],Return[rayFail["RAYCheckUpdate: missing release tag."]]];
 latest=StringDrop[tag,1];new=rayVersionNewer[latest,$RAYVersion];
 If[new===$Failed,Return[rayFail["RAYCheckUpdate: invalid release version."]]];
 <|"Loaded"->$RAYVersion,"Latest"->latest,"UpdateAvailable"->new|>];
$rayHelpRows=Append[$rayHelpRows,{"RAYCheckUpdate[]","Compare versions without changing files."}];

rayStandalonePath=ExpandFileName[$InputFileName];
rayInstallPath[]:=FileNameJoin[{$UserBaseDirectory,"Applications","RAY.wl"}];
rayManagedQ[p_]:=FileExistsQ[p]&&TrueQ[Quiet[Check[
 StringStartsQ[Import[p,"Text"],"(* RAY auto-loader v1."],False]]];
rayDefaultUpdateTarget[]:=With[{p=rayInstallPath[]},
 If[rayManagedQ[p],FileNameJoin[{DirectoryName[p],"RAY-current.wl"}],p]];
RAYEnableAutoUpdate[]:=Module[{p=rayInstallPath[],dir,src=rayStandalonePath,tmp,cache,txt},
 dir=DirectoryName[p];cache=FileNameJoin[{dir,"RAY-current.wl"}];
 If[rayManagedQ[p],Return[p]];
 txt=Quiet[Check[Import[src,"Text"],$Failed]];
 If[!StringQ[txt]||!StringStartsQ[txt,"(* RAY standalone v"<>$RAYVersion<>" "],
  Return[rayFail["Load the standalone RAY.wl file before enabling updates."]]];
 If[!DirectoryQ[dir],CreateDirectory[dir,CreateIntermediateDirectories->True]];
 If[FileExistsQ[p]&&!TrueQ[Quiet[StringStartsQ[Import[p,"Text"],"(* RAY standalone v"]]],
   Return[rayFail["Unrecognized RAY.wl. Existing file preserved."]]];
 If[FileExistsQ[cache]&&FileHash[cache,"SHA256"]=!=FileHash[src,"SHA256"],
   Return[rayFail["Existing RAY-current.wl differs. Back it up before setup."]]];
 tmp=p<>".setup-"<>CreateUUID[];
 If[!FileExistsQ[cache],CopyFile[src,cache]];
 If[!FileExistsQ[cache]||FileHash[cache,"SHA256"]=!=FileHash[src,"SHA256"],Return[$Failed]];
 If[FileExistsQ[p]&&!StringQ[CopyFile[p,p<>".before-auto",OverwriteTarget->True]],Return[$Failed]];
 Export[tmp,rayAutoLoaderSource,"Text",CharacterEncoding->"UTF-8"];
 If[!FileExistsQ[tmp]||StringTrim[Import[tmp,"Text"]]=!=StringTrim[rayAutoLoaderSource],Return[$Failed]];
 If[!StringQ[RenameFile[tmp,p,OverwriteTarget->True]],Return[$Failed]];
 Print["RAY automatic updates enabled. Restart the kernel and run Needs[\"RAY"<>FromCharacterCode[96]<>"\"]."];p];
$rayHelpRows=Append[$rayHelpRows,{"RAYEnableAutoUpdate[]","Install automatic updates for the first Needs call of a fresh kernel."}];
rayAutoLoaderSource="(* RAY auto-loader v1. Loads a verified release before evaluating any RAY definitions. *)\nModule[{root=DirectoryName[$InputFileName],pkg,backup,stage,version,parts,newer,\n  checksum,check,fetch,run,selected,lock,owned=False},\n pkg=FileNameJoin[{root,\"RAY-current.wl\"}];\n backup=pkg<>\".previous\";lock=pkg<>\".lock\";\n parts[s_String]:=If[StringMatchQ[s,RegularExpression[\"[0-9]+[.][0-9]+[.][0-9]+\"]],\n  FromDigits /@ StringSplit[s,\".\"],$Failed];\n newer[a_String,b_String]:=Module[{x=parts[a],y=parts[b]},\n  ListQ[x]&&ListQ[y]&&x=!=y&&OrderedQ[{y,x}]];\n version[path_]:=Module[{txt,hits},\n  If[!FileExistsQ[path]||FileByteCount[path]<20000,Return[$Failed]];\n  txt=Quiet[Import[path,\"Text\"]];\n  If[!StringQ[txt]||!StringStartsQ[txt,\"(* RAY standalone v\"]||\n    !StringContainsQ[txt,\"BeginPackage[\"]||!StringEndsQ[StringTrim[txt],\"EndPackage[];\"],Return[$Failed]];\n  hits=First[StringSplit[StringDrop[txt,StringLength[\"(* RAY standalone v\"]],\" \"]];\n  If[ListQ[parts[hits]]&&StringContainsQ[txt,\"\\n$RAYVersion = \\\"\"<>hits<>\"\\\";\"],hits,$Failed]];\n checksum[txt_String]:=Module[{lines},\n  lines=Select[StringSplit /@ StringSplit[txt,\"\\n\"],Length[#]===2&&Last[#]===\"RAY.wl\"&];\n  If[Length[lines]===1&&StringMatchQ[lines[[1,1]],RegularExpression[\"[a-fA-F0-9]{64}\"]],\n    ToLowerCase[lines[[1,1]]],$Failed]];\n check[]:=Import[\"https://api.github.com/repos/shaikot996/RAY/releases/latest\",\"RawJSON\"];\n fetch[url_,path_]:=URLDownload[url,path];\n run[]:=Module[{data,tag,v,base,sum,hash,local},\n  local=version[pkg];\n  If[!StringQ[local],Return[$Failed]];\n  data=Quiet[Check[TimeConstrained[check[],5,$Failed],$Failed]];\n  If[!AssociationQ[data],Return[$Failed]];\n  tag=data[\"tag_name\"];\n  If[!StringQ[tag]||!StringStartsQ[tag,\"v\"],Return[$Failed]];\n  v=StringDrop[tag,1];\n  If[!ListQ[parts[v]],Return[$Failed]];\n  If[!newer[v,local],Return[pkg]];\n  base=\"https://github.com/shaikot996/RAY/releases/download/\"<>tag<>\"/\";\n  sum=Quiet[Check[TimeConstrained[Import[base<>\"SHA256SUMS.txt\",\"Text\"],6,$Failed],$Failed]];\n  If[!StringQ[sum]||!StringQ[hash=checksum[sum]],Return[$Failed]];\n  stage=pkg<>\".stage-\"<>CreateUUID[];\n  If[Quiet[Check[TimeConstrained[fetch[base<>\"RAY.wl\",stage],20,$Failed],$Failed]]===$Failed||\n    !FileExistsQ[stage]||FileHash[stage,\"SHA256\",\"HexString\"]=!=hash||version[stage]=!=v,Return[$Failed]];\n  If[!StringQ[Quiet[Check[CreateDirectory[lock],$Failed]]],Return[$Failed]];\n  owned=True;\n  If[version[pkg]=!=local,Return[$Failed]];\n  If[!StringQ[CopyFile[pkg,backup,OverwriteTarget->True]]||\n     FileHash[backup,\"SHA256\"]=!=FileHash[pkg,\"SHA256\"],Return[$Failed]];\n  If[!StringQ[RenameFile[stage,pkg,OverwriteTarget->True]],Return[$Failed]];\n  Print[\"RAY updated from \",local,\" to \",v,\".\"];pkg];\n selected=If[TrueQ[Global`$RAYOffline],pkg,Quiet[run[]]];\n If[StringQ[stage]&&FileExistsQ[stage],Quiet[DeleteFile[stage]]];\n If[owned,Quiet[DeleteDirectory[lock]]];\n If[selected=!=pkg,Print[\"RAY update unavailable. Loading the local package.\"]];\n If[!StringQ[version[pkg]],pkg=backup];\n If[StringQ[version[pkg]],Get[pkg],Print[\"No usable local RAY package. Reinstall RAY.wl.\"];$Failed]\n]\n";
