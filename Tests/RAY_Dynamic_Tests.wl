(* Run from repository root with a fresh kernel after loading RAY.wl. *)
Clear[t,y,n,aa,ab,ac,ad,ae,af,at,att,lt];
m=RAYDynamicGeometry[n,t,1+lt t,at t+att t^2/2+y,
 {aa t+ab t^2/2,ac t+ad t^2/2,ae t+af t^2/2}];
zero=RAYDynamicGeometry[2,t,1,0,{0,0,0}];
uniform=RAYDynamicGeometry[n,t,2+t,Log[3]+t,{0,0,0},{"k","l"},"SpatiallyUniformWarp"->True];
checks={
 (uniform["MetricTT"]/.t->0)===-36,
 (uniform["MetricII"]/.t->0)==={9,9,9},
 uniform["Connection"]["t_tk"]===0,
 (uniform["Connection"]["t_tt"]/.t->0)===3/2,
 (uniform["Connection"]["t_ii"]/.t->0)==={1/4,1/4,1/4},
 FreeQ[RAYExpandDynamic[m["RicciKL"]],RAYTensor["K"|"K̇",_]],
 FreeQ[RAYExpandDynamic[m["RicciTK"]],RAYTensor["∇̃K",_]],
 RAYVersion==="1.7.1",Length[DownValues[RAYDoubleWarpedGeometry]]>0,
 m["Dimension"]===4+n,Length[m["RicciII"]]===3,
 m["RicciTI"]===0,m["RicciIK"]===0,m["RicciIJOffDiagonal"]===0,
 m["EinsteinTI"]===0,m["EinsteinIK"]===0,m["EinsteinIJOffDiagonal"]===0,
 m["EinsteinTK"]===m["RicciTK"],zero["MetricTT"]===-1,
 zero["MetricII"]==={1,1,1},zero["RicciII"]==={0,0,0},
 zero["Connection"]["t_tk"]===0,zero["Connection"]["i_ti"]==={0,0,0},
 Quiet[RAYDynamicGeometry[0,t,1,0,{0,0,0}]]===$Failed,
 Quiet[RAYDynamicGeometry[n,t,0,0,{0,0,0}]]===$Failed,
 Quiet[RAYDynamicGeometry[n,t,1,0,{0}]]===$Failed,
 Quiet[RAYDynamicGeometry[n,t,1,0,{0,0,0},{"p","k"}]]===$Failed,
 Quiet[RAYDynamicGeometry[n,t,1,0,{0,0,0},{"k","k"}]]===$Failed,
 RAYDynamicGeometry[n,t,1,0,{0,0,0},{"a","b"}]["MetricKL"]===
 RAYTensor["InternalMetric",{RAYDown["a"],RAYDown["b"]}]};
Print["CHECKS ",Count[checks,True],"/",Length[checks]];
If[!And@@checks,Print[InputForm[checks]];Exit[1]];
(* Serialize the actual indexed output at the origin for independent jet tests. *)
encode[RAYTensor[name_,idx_]]:=Symbol[StringJoin[
 Switch[name,"K","vel","K̇","acc","InternalMetric",If[Head[First[idx]]===RAYUp,"inv","met"],
 "InternalRicci","ric","∇̃K","cov","∂A","gra","∂Ȧ","mix","∇̃∇̃A","hes","Γ̃","gam"],
 Sequence@@(First/@idx)]];
emit[key_,expr_]:=Print["JET ",key," ",InputForm[expr/.{t->0,y->0}/.
 {v_RAYTensor:>encode[v],RAYIntrinsicScalar["Internal"]->curv}]];
emit["CompactRicciScalar",m["CompactRicciScalar"]];emit["CompactEinsteinTT",m["CompactEinsteinTT"]];
Do[emit[key,m[key]],{key,{"RicciTT","RicciTK","RicciKL","RicciScalar","EinsteinTT","EinsteinTK","EinsteinKL"}}];
Do[emit[key<>ToString[j],m[key][[j]]],{key,{"RicciII","EinsteinII"}},{j,3}];
Do[emit["conn"<>StringReplace[key,"_"->""],m["Connection"][key]],{key,{"t_tt","t_tk","t_kl","k_tt","k_tl","p_kl"}}];
Do[emit["conn"<>StringReplace[key,"_"->""]<>ToString[j],m["Connection"][key][[j]]],{key,{"t_ii","i_ti","k_ii"}},{j,3}];
emit["conniik",m["Connection"]["i_ik"]];
Do[emit[key,m["Deformation"][key]],{key,{"Trace","TraceDerivative","TraceSquare","TraceFree","InverseDerivative"}}];
