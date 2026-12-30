(* Raw coordinate time, signature -+++, zero shift. K_ab = g_ab,t/2,
   without a lapse. Internal derivatives are Levi-Civita at fixed t. *)
RAYDynamicGeometry::input="Use positive integer or symbolic n, a time symbol, nonzero lapse L(t), log warp A(t,y), three spatial exponents and two distinct free string labels other than p,q,r,s.";
Options[RAYDynamicGeometry]={"SpatiallyUniformWarp"->False};
RAYDynamicGeometry[n_,t_Symbol,lapse_,a_,alpha_List,labels_List:{"k","l"},OptionsPattern[]] := Module[
 {k,l,d,u,g,gi,h,hd,b,da,dd,div,gradv,v,vp,b2,c,cp,f,p,tot,lap,norm,
  rt,ri,rk,rkl,rs,ei,kin,trace,conn,uniform,spatial,quadratic,compactR,compactG},
 If[!(Head[n]===Symbol||IntegerQ[n]&&n>0)||Length[alpha]!=3||
    TrueQ[lapse==0]||!MatchQ[labels,{_String,_String}]||
    Length[Union[labels,{"p","q","r","s"}]]!=6,
    Message[RAYDynamicGeometry::input];Return[$Failed]];
 {k,l}=labels;
 uniform=NumericQ[a]||TrueQ[OptionValue["SpatiallyUniformWarp"]];
 d[x_]:=RAYDown[x];u[x_]:=RAYUp[x];
 g[x_,y_]:=RAYTensor["InternalMetric",{d[x],d[y]}];
 gi[x_,y_]:=RAYTensor["InternalMetric",{u[x],u[y]}];
 h[x_,y_]:=RAYTensor["K",{d[x],d[y]}];
 hd[x_,y_]:=RAYTensor["K̇",{d[x],d[y]}];
 b[x_,y_]:=gi[x,"r"] h["r",y];
 da[x_]:=If[uniform,0,RAYTensor["∂A",{d[x]}]];
 dd[x_,y_]:=If[uniform,0,RAYTensor["∇̃∇̃A",{d[x],d[y]}]];
 div=gi["p","q"] RAYTensor["∇̃K",{d["p"],d["q"],d[k]}];
 gradv=gi["p","q"] RAYTensor["∇̃K",{d[k],d["p"],d["q"]}];
 v=gi["p","q"] h["p","q"];
 b2=gi["p","q"] h["q","r"] gi["r","s"] h["s","p"];
 (* d(g^-1)/dt = -2 g^-1 K g^-1 *)
 vp=gi["p","q"] hd["p","q"]-2 b2;
 c=(D[#,t]/2+D[a,t]& /@ alpha);cp=D[#,t]& /@ c;
 f=lapse^2 Exp[2 a];p=D[lapse,t]/lapse+D[a,t];tot=Total[c]+v;
 lap=gi["p","q"] dd["p","q"];norm=gi["p","q"] da["p"] da["q"];
 (* Normal, Codazzi, and tangential projections. *)
 rt=-Total[cp]-vp+p tot-c.c-b2+f (lap+4 norm);
 ei=Exp[2 a+alpha];
 ri=ei ((cp+(tot-p)c)/f-lap-4 norm);
 rk=div-gradv-If[uniform||TrueQ[D[a,t]===0],0,3 RAYTensor["∂Ȧ",{d[k]}]]+
    2 gi["p","q"] h["q",k] da["p"]+v da[k];
 rkl=RAYTensor["InternalRicci",{d[k],d[l]}]-4(dd[k,l]+da[k] da[l])+
    (hd[k,l]+(tot-p)h[k,l]-2 h[k,"p"] gi["p","q"] h["q",l])/f;
 trace=RAYIntrinsicScalar["Internal"]-4(lap+norm)+(vp+(tot-p)gi["r","s"] h["r","s"])/f;
 rs=-rt/f+Total[ri/ei]+trace;
 (* Gauss constraint in coordinate time. Distinct dummy pairs in the two traces. *)
 spatial=RAYIntrinsicScalar["Internal"]-6 lap-12 norm;
 quadratic=tot (Total[c]+gi["r","s"] h["r","s"]);
 compactG=(f spatial+quadratic-c.c-b2)/2;
 compactR=RAYIntrinsicScalar["Internal"]-8 lap-20 norm+(2 (Total[cp]+vp-p tot)+quadratic+c.c+b2)/f;
 kin=<|"K"->h[k,l],"Trace"->v,"TraceDerivative"->vp,"TraceSquare"->b2,
    "TraceFree"->h[k,l]-v g[k,l]/n,
    "InverseDerivative"->-2 gi[k,"p"] h["p","q"] gi["q",l]|>;
 conn=<|"t_tt"->p,"t_tk"->da[k],"t_ii"->ei c/f,"t_kl"->h[k,l]/f,
    "i_ti"->c,"i_ik"->da[k],"k_tt"->f gi[k,"p"] da["p"],
    "k_ii"->-ei gi[k,"p"] da["p"],"k_tl"->b[k,l],
    "p_kl"->RAYTensor["Γ̃",{u["p"],d[k],d[l]}]|>;
 <|"Dimension"->4+n,"Time"->t,"LogWarp"->a,"Indices"->labels,
   "ChartFields"->Join[{If[Head[a]===Log,First[a],None],If[Head[lapse]===Power&&First[lapse]===E,2 Last[lapse],None]},alpha],
   "MetricTT"->-f,"MetricII"->ei,"MetricKL"->g[k,l],
   "Connection"->conn,"Deformation"->kin,
   "RicciTT"->rt,"RicciII"->ri,"RicciTK"->rk,"RicciKL"->rkl,
   "RicciTI"->0,"RicciIK"->0,"RicciIJOffDiagonal"->0,
   "CompactEinsteinTT"->compactG,"CompactRicciScalar"->compactR,
   "RicciInternalTrace"->trace,"RicciScalar"->rs,
   "EinsteinTT"->rt+f rs/2,"EinsteinII"->ri-ei rs/2,
   "EinsteinKL"->rkl-g[k,l] rs/2,"EinsteinTK"->rk,
   "EinsteinTI"->0,"EinsteinIK"->0,"EinsteinIJOffDiagonal"->0|>
];
RAYExpandDynamic[expr_]:=expr/.{
 RAYTensor["K",idx_]:>RAYTensor["∂ₜg̃",idx]/2,
 RAYTensor["K̇",idx_]:>RAYTensor["∂ₜ²g̃",idx]/2,
 RAYTensor["∇̃K",idx_]:>RAYTensor["∇̃∂ₜg̃",idx]/2};
RAYDynamicReport[m_Association]:=Column[Table[
 Row[{key," = ",TraditionalForm[m[key]]}],
 {key,{"RicciTT","RicciII","RicciTK","RicciKL","RicciScalar",
 "EinsteinTT","EinsteinII","EinsteinTK","EinsteinKL"}}]];
$rayHelpRows=Join[$rayHelpRows,{
 {"RAYDynamicGeometry[n,t,L,A,alpha]","Raw Bianchi I with arbitrary time-dependent internal geometry. A is log warp."},
 {"RAYDynamicReport[model]","Display dynamic Ricci and Einstein blocks."}}];
