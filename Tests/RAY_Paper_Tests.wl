(* Get RAY.wl first, in a fresh kernel. *)
Clear[n,t,y,a,b,c,ell,f];
m=RAYDynamicGeometry[n,t,ell[t],f[t,y],{a[t],b[t],c[t]},{"u","v"}];
before=m["RicciTK"];
out=RAYPaper[m,"RicciTK"];
tt=RAYPaper["MetricTT"];
ii=RAYPaper["MetricII"];
tk=RAYPaper["RicciTK"];
kl=RAYPaper["RicciKL"];
allkeys=RAYPaperKeys[];
checks={RAYVersion==="1.6.0",Length[allkeys]===19,
 FreeQ[{tt,ii,tk,kl},_RAY`Private`rayPAtom],FreeQ[{tt,ii,tk,kl},_RAY`Private`rayPScalar],
 !FreeQ[tk,_RAY`Private`rayFractionBox],!FreeQ[kl,_RAY`Private`rayOverscriptBox],
 Length[DeleteDuplicates[allkeys]]===19,Length[RAYNotation[]]>0,
 Quiet[RAYPaper[m,"missing"]]===$Failed,Quiet[RAYPaper[<||>,"MetricTT"]]===$Failed,
 before===m["RicciTK"],Length[First[ii]]===3,
 !FreeQ[tt,"σ"],!FreeQ[tt,"Ω"],!FreeQ[ii,"α"],!FreeQ[out,"u"],
 !FreeQ[tk,"∂"],!FreeQ[tk,"∇"],!FreeQ[kl,"g"],
 FreeQ[kl,RAYTensor[_,_]],FreeQ[tt,RAYTensor[_,_]],
 Length[First[RAYPaper[m,"EinsteinII"]]]===3};
Print["PAPER ",Count[checks,True],"/",Length[checks]];
If[Length[checks]=!=22||!TrueQ[And@@checks],Print[InputForm[checks]];Exit[1]];
