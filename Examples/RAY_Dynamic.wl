(* Load RAY.wl first. Lowercase ell is the raw lapse. *)
Clear[n,t,y,ell,A,alpha1,alpha2,alpha3,model];
model=RAYDynamicGeometry[n,t,ell[t],A[t,y],
  {alpha1[t],alpha2[t],alpha3[t]}];
model["Connection"]["k_tl"]
model["RicciTK"]
RAYExpandDynamic[model["RicciKL"]]
model["EinsteinTT"]
RAYDynamicReport[model]
