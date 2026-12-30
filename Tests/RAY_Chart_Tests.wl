Clear[Ω,α1,α2,α3,σ,t,y,n];
chart=RAYDynamicGeometry[n,t,Exp[σ[t]/2],Log[Ω[t,y]],{α1[t],α2[t],α3[t]}];
box=RAYPaper[chart,"RicciTT"];
gbox=RAYPaper[chart,"EinsteinTT"];
(* The rs form of the trace is used only as a complete contraction.
   Replace that K_rs factor by the equivalent pq trace divided by its
   inverse-metric factor for this polynomial check. Cancel formally. *)
traceRS = RAYTensor["K",RAYDown /@ {"r","s"}];
inverseRS = RAYTensor["InternalMetric",RAYUp /@ {"r","s"}];
equiv[key_]:=Module[{diff,atoms,vars},
 diff=(chart["Compact"<>key]-chart[key]) /. traceRS -> chart["Deformation"]["Trace"]/inverseRS;
 atoms=DeleteDuplicates[Cases[diff,_RAYTensor|_RAYIntrinsicScalar|Derivative[__][_][__]|Ω[t,y]|Exp[σ[t]],Infinity]];
 vars=Table[Unique["atom"],{Length[atoms]}];
 Together[diff/.Thread[atoms->vars]]===0];
extra={FreeQ[{box,gbox},_RAY`Private`rayPScalar],!FreeQ[box,"α"],!FreeQ[box,"Ω"],!FreeQ[box,"σ"],
 FreeQ[chart["CompactEinsteinTT"],RAYTensor["K̇",_]],equiv["RicciScalar"],equiv["EinsteinTT"],
 RAY`Private`rayVersionNewer["1.10.0","1.7.0"],!RAY`Private`rayVersionNewer["1.7.0","1.7.0"],
 !RAY`Private`rayVersionNewer["1.6.9","1.7.0"],RAY`Private`rayVersionNewer["xyz","1.7.0"]===$Failed};
Print["CHART ",InputForm[extra]];
If[!TrueQ[And@@extra],Exit[1]];
