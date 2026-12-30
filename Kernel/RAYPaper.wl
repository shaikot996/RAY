(* Display layer only. The default model uses the raw lapse, never EF time. *)
rayPaperModel[]:=rayPaperModel[]=RAYDynamicGeometry[paperN,paperT,Exp[paperSigma[paperT]/2],
 Log[paperOmega[paperT]],{paperOne[paperT],paperTwo[paperT],paperThree[paperT]}];
rayPaperKeys={"MetricTT","MetricII","MetricKL","RicciTT","RicciII","RicciTK",
 "RicciKL","RicciTI","RicciIK","RicciIJOffDiagonal","RicciInternalTrace",
 "RicciScalar","EinsteinTT","EinsteinII","EinsteinTK","EinsteinKL",
 "EinsteinTI","EinsteinIK","EinsteinIJOffDiagonal"};
rayPaperNotice="RAY dynamic notation | D = 4 + n, signature (-,+,...,+). Raw time t, L = exp(σ/2), A = ln Ω, K_kl = (∂t g̃_kl)/2. No Einstein-frame conversion. RAYNotation[] for symbols; RAYPaper[\"RicciTK\"] for typeset output.";
rayPaperLegend={
 {"D = 4 + n","Full dimension and number of internal dimensions n."},
 {"t, xⁱ, yᵏ","Raw time, three external spatial coordinates and internal coordinates."},
 {"i, j","External spatial directions 1–3. A diagonal ii component is not summed."},
 {"k, l, p, q, r, s","Internal labels. Contract a repeated upper/lower pair. p, q, r, s are reserved."},
 {"Ω(t,y), A","Positive warp factor and its logarithm A = ln Ω."},
 {"σ(t), L(t)","Raw lapse exponent and L = exp(σ/2). Full lapse = Ω L."},
 {"αᵢ(t)","External spatial exponent. gᵢᵢ = Ω² exp(αᵢ), gₜₜ = −Ω² exp(σ)."},
 {"g̃, g̃⁻¹","Physical internal metric and its inverse. Both may depend on t and y."},
 {"∂ₜ, ∂ₖ, ∇̃","Raw time derivative, internal partial derivative and internal Levi-Civita derivative at fixed t."},
 {"K, ∂ₜK","K with lower indices is half the raw time derivative of g̃. No lapse division."},
 {"Γ̃, R̃","Internal connection and intrinsic Ricci tensor or its scalar trace."},
 {"R, G","Full Ricci curvature and Einstein tensor G = Ricci − g R/2."},
 {"t versus τ","No Weyl rescaling. Any dot in the raw dynamic API means differentiation in the supplied time variable."}};
RAYNotation[]:=Column[{Style["RAY   /   Raw metric conventions",Bold,16],
 Style["Bianchi I   ·   zero shift   ·   mostly plus   ·   off shell",Italic],
 Grid[rayPaperLegend,Alignment->Left,Spacings->{2,1},Dividers->{None,All}]},Spacings->1];
(* Mathics 10 cannot serialize SubsuperscriptBox. Use nested scripts there. *)
If[StringContainsQ[$Version,"Mathics"],
 raySubsuperscriptBox[x_,i_,j_]:=raySuperscriptBox[raySubscriptBox[x,i],j]];
rayPB[x_]:=rayOverscriptBox[x,"~"];
rayPD[x_]:=raySubscriptBox["∂",x];
rayPN[x_]:=raySubscriptBox[rayPB["∇"],x];
rayPTime[x_,1]:=rayRowBox[{rayPD["t"],x}];
rayPTime[x_,2]:=rayRowBox[{raySubsuperscriptBox["∂","t","2"],x}];

rayPTensor[name_,idx_]:=Module[{a=First/@idx,sub,base},
 sub=rayRowBox[a];base=raySubscriptBox[rayPB["g"],sub];
 Switch[name,
 "InternalMetric",If[Head[First[idx]]===RAYUp,raySuperscriptBox[rayPB["g"],sub],base],
 "InternalRicci",raySubscriptBox[rayPB["R"],sub],
 "∂ₜg̃",rayPTime[base,1],"∂ₜ²g̃",rayPTime[base,2],
 "∇̃∂ₜg̃",rayRowBox[{rayPN[First[a]],rayPTime[raySubscriptBox[rayPB["g"],rayRowBox[Rest[a]]],1]}],
 "∂A",rayRowBox[{rayPD[First[a]],"ln","Ω"}],
 "∂Ȧ",rayRowBox[{rayPD[First[a]],rayPD["t"],"ln","Ω"}],
 "∇̃∇̃A",rayRowBox[{rayPN[First[a]],rayPN[Last[a]],"ln","Ω"}],
 _,ToBoxes[RAYTensor[name,idx],TraditionalForm]]];
(* Match only the standard chart. Keep other user functions intact. *)
rayChartRules[m_]:=Module[{tm=m["Time"],args,fn,fields,rules={},target},
 If[!MemberQ[Keys[m],"ChartFields"],Return[{}]];
 fields=m["ChartFields"];
 Do[args=fields[[i]];fn=Head[args];
  If[Head[fn]===Symbol && SymbolName[fn]=== {"Ω","σ","α1","α2","α3"}[[i]] &&
     If[i===1,Length[args]===2 && Last[args]=!=tm && First[args]===tm && Head[Last[args]]===Symbol && SymbolName[Last[args]]==="y",
      Length[args]===1 && First[args]===tm],
   target={paperOmega,paperSigma,paperOne,paperTwo,paperThree}[[i]][paperT];
   rules=Join[rules,{args->target,D[args,tm]->D[target,paperT],D[args,{tm,2}]->D[target,{paperT,2}]}]],
 {i,5}];rules];
rayPExpr[expr_]:=RAYExpandDynamic[expr]/.{
 RAYTensor[name_,idx_]:>rayPAtom[rayPTensor[name,idx]],
 RAYIntrinsicScalar["Internal"]:>rayPAtom[rayPB["R"]],
 Derivative[j_][paperOmega][paperT]:>rayPAtom[rayPTime["Ω",j]],
 Derivative[j_][paperSigma][paperT]:>rayPAtom[rayPTime["σ",j]],
 Derivative[j_][paperOne][paperT]:>rayPAtom[rayPTime[raySubscriptBox["α","1"],j]],
 Derivative[j_][paperTwo][paperT]:>rayPAtom[rayPTime[raySubscriptBox["α","2"],j]],
 Derivative[j_][paperThree][paperT]:>rayPAtom[rayPTime[raySubscriptBox["α","3"],j]],
 paperOne[paperT]:>rayPAtom[raySubscriptBox["α","1"]],
 paperTwo[paperT]:>rayPAtom[raySubscriptBox["α","2"]],
 paperThree[paperT]:>rayPAtom[raySubscriptBox["α","3"]],
 paperSigma[paperT]:>rayPAtom["σ"],paperOmega[paperT]:>rayPAtom["Ω"]};
(* Construct the arithmetic boxes recursively so typesetting never calls
   algebraic simplification on display-only tensor objects. *)
rayPBox[rayPAtom[b_]]:=b;
rayPBox[sum_Plus]:=Module[{terms=List@@sum,parts={},first=True},
 Do[If[(Head[z]===Times&&NumberQ[First[z]]&&TrueQ[First[z]<0])||TrueQ[NumberQ[z]&&z<0],
   AppendTo[parts,"-"];AppendTo[parts,rayPBox[-z]],
   If[!first,AppendTo[parts,"+"]];AppendTo[parts,rayPBox[z]]];
   first=False,{z,terms}];rayRowBox[parts]];
rayPBox[prod_Times]:=Module[{terms=List@@prod,num={},den={},sign={}},
 Do[Which[z===-1,sign={"-"},
  Head[z]===Rational,If[Numerator[z]=!=1,AppendTo[num,Numerator[z]]];AppendTo[den,Denominator[z]],
  MatchQ[z,Power[_,_Integer?Negative]],AppendTo[den,z[[1]]^(-z[[2]])],
  True,AppendTo[num,z]],{z,terms}];
 If[num==={},num={1}];
 rayRowBox[Join[sign,{If[den==={},rayPProduct[num],rayFractionBox[rayPProduct[num],rayPProduct[den]]]}]]];
rayPProduct[x_List]:=rayRowBox[Riffle[rayPFactor/@x," "]];
rayPFactor[x:rayPAtom[_rayRowBox]]:=rayPBox[x];
rayPBox[Power[x:rayPAtom[_rayRowBox],b_]]:=raySuperscriptBox[rayRowBox[{"(",rayPBox[x],")"}],rayPBox[b]];
rayPFactor[x_]:=If[MemberQ[{Plus,Times},Head[x]],rayRowBox[{"(",rayPBox[x],")"}],rayPBox[x]];
rayPBox[Power[E,b_]]:=raySuperscriptBox["e",rayPBox[b]];
rayPBox[Power[a_,b_]]:=raySuperscriptBox[rayPFactor[a],rayPBox[b]];
rayPBox[x_Rational]:=rayFractionBox[ToString[Numerator[x]],ToString[Denominator[x]]];
rayPBox[x_?NumberQ]:=ToString[x,InputForm];
rayPBox[x_]:=rayPScalar[x];
rayPLHS[labels_,tm_,key_,j_]:=Module[{base,k,l,idx},
 {k,l}=labels;
 base=Which[StringMatchQ[key,"Metric"~~___],"g",StringMatchQ[key,"Ricci"~~___],"R",True,"G"];
 If[key==="RicciScalar",Return[raySuperscriptBox["R","(D)"]]];
 If[key==="RicciInternalTrace",Return[rayRowBox[{raySuperscriptBox[rayPB["g"],rayRowBox[{k,l}]],raySubsuperscriptBox["R",rayRowBox[{k,l}],"(D)"]}]]];
 idx=Switch[StringTake[key,-2],"TT",{tm,tm},"TK",{tm,k},"KL",{k,l},"II",{ToString[j],ToString[j]},"TI",{tm,"i"},"IK",{"i",k},_,{"i","j"}];
 raySubsuperscriptBox[base,rayRowBox[idx],"(D)"]];
RAYPaper::bad="Use a RAYDynamicGeometry model and an available curvature or metric key. RAYPaperKeys[] lists valid keys.";
RAYPaperKeys[]:=rayPaperKeys;
RAYPaper[]:=RAYPaper[rayPaperModel[],All];
RAYPaper[key_String]:=RAYPaper[rayPaperModel[],key];
RAYPaper[m_Association]:=RAYPaper[m,All];
RAYPaper[m_Association,All]:=Block[{$IterationLimit=1000000},Column[Prepend[
 RAYPaper[m,#]&/@rayPaperKeys,Style["Raw metric and curvature   /   D = 4 + n",Bold,16]],Spacings->1.4]];
RAYPaper[m_Association,key_String]:=Block[{$IterationLimit=1000000},
 If[!MemberQ[rayPaperKeys,key]||!MemberQ[Keys[m],key]||!MemberQ[Keys[m],"Indices"]||
 !MemberQ[Keys[m],"Time"],Message[RAYPaper::bad];Return[$Failed]];
 rayPSingle[m["Indices"],m["Time"],key,
   If[MemberQ[{"EinsteinTT","RicciScalar"},key]&&MemberQ[Keys[m],"Compact"<>key],
    m["Compact"<>key],m[key]] /. rayChartRules[m]]];
rayPSingle[labels_,time_,key_,v_]:=Module[{lines,eq,tm},
 tm=If[time===paperT,"t",ToString[time,InputForm]];
 eq[x_,i_]:=Module[{rhs,lhs},rhs=rayPBox[rayPExpr[x]];lhs=rayPLHS[labels,tm,key,i];
 If[tm=!="t",rhs=rhs/.{raySubscriptBox["∂","t"]->raySubscriptBox["∂",tm],
 raySubsuperscriptBox["∂","t","2"]->raySubsuperscriptBox["∂",tm,"2"]}];
 rayPEquation[rayRowBox[{lhs,"=",rhs,If[MemberQ[{"RicciIJOffDiagonal","EinsteinIJOffDiagonal"},key], "   (i ≠ j)",""]}]]];
 lines=If[ListQ[v],Table[eq[v[[j]],j],{j,Length[v]}],{eq[v,0]}];
 Column[Style[#,15]&/@lines,Spacings->1]];
$rayHelpRows=Join[$rayHelpRows,{{"RAYNotation[]","Raw geometry symbol guide."},
 {"RAYPaper[]","Typeset all raw metric and curvature equations."},
 {"RAYPaper[key] or RAYPaper[m,key]","Display a single equation. See RAYPaperKeys[]."}}];
Print[rayPaperNotice];

(* Keep formatting data inert until the front end asks for boxes. *)
rayPEquation /: MakeBoxes[rayPEquation[b_],fmt:(StandardForm|TraditionalForm)]:=
 b/.{rayPScalar[x_]:>ToBoxes[x,TraditionalForm],rayRowBox->RowBox,raySubscriptBox->SubscriptBox,raySuperscriptBox->SuperscriptBox,raySubsuperscriptBox->SubsuperscriptBox,rayOverscriptBox->OverscriptBox,rayFractionBox->FractionBox};
