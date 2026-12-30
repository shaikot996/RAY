(* Load RAY.wl first. Evaluate each line in its own notebook cell. *)
RAYNotation[]
RAYPaperKeys[]
RAYPaper["MetricTT"]
RAYPaper["RicciTK"]
RAYPaper["RicciKL"]
RAYPaper["EinsteinTT"]
RAYPaper[]
(* Preserve explicit scalar functions and custom internal index labels. *)
Clear[n,t,y,ell,A,a1,a2,a3,m];
m=RAYDynamicGeometry[n,t,ell[t],A[t,y],{a1[t],a2[t],a3[t]},{"a","b"}];
RAYPaper[m,"RicciKL"]
m["RicciKL"]
