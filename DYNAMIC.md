# Evolving internal geometry in raw coordinate time

Load [RAY.wl](RAY.wl) as described in [Quickstart](QUICKSTART.md).
Run [the example](Examples/RAY_Dynamic.wl) in a fresh kernel. The metric is

$$ds^2=e^{2A(t,y)}[-L(t)^2dt^2+\sum_{i=1}^3 e^{\alpha_i(t)}(dx^i)^2]+\tilde g_{kl}(t,y)dy^kdy^l.$$

Use a positive lapse, smooth nondegenerate positive internal metric and
zero shift. No Weyl transformation, field equations or averaging is applied.
The three spatial exponents are twice the logarithms of the raw scale factors.
For a positive multiplicative warp Ω, pass Log[Ω[t,y]] as the fourth argument.

~~~mathematica
Clear[n,t,y,ell,A,b1,b2,b3];
m = RAYDynamicGeometry[n,t,ell[t],A[t,y],{b1[t],b2[t],b3[t]}];
m["RicciTK"]
RAYExpandDynamic[m["RicciKL"]]
m["Deformation"]["InverseDerivative"]
m["Connection"]["t_kl"]
m["EinsteinTT"]
RAYDynamicReport[m]
~~~

## Reading and manipulating the output

* Specify symbolic n or a positive integer. The implicit internal metric is
  always a general function of time and the internal coordinates. The letter y
  denotes the entire internal coordinate tuple. Use a fresh time symbol.
* Ordinary time derivatives use D. The spatial operators on A are formal
  indexed tensors representing derivatives of the supplied log warp, including
  ∂Ȧ for the mixed derivative. They do not differentiate the coordinate
  expression with respect to y. Numeric constant A zeros them automatically.
  For a time-only warp append {"k","l"},"SpatiallyUniformWarp"->True.
  For A independent of time the mixed derivative vanishes. Bare symbols are
  time independent. Each model uses the same formal tensor names, so keep
  different models separate when substituting.
* RAYTensor stores ordered RAYUp/RAYDown slots. Free labels default to k,l.
  Pass a final pair of distinct strings to rename them. Dummy labels p,q,r,s
  are reserved. Rename dummies before multiplying two returned contractions.
  Notebook formatting preserves the underlying expressions. InputForm shows
  their exact structure.
* K is half the coordinate-time derivative of the **lower** internal metric.
  K̇ differentiates both lower slots held down. ∇̃K has the derivative index
  first. RAYExpandDynamic expands these three tensors. TraceDerivative includes
  the time derivative of the inverse metric. TraceSquare denotes tr(K²).
  InternalRicci and the intrinsic scalar refer to the instantaneous internal
  Levi-Civita geometry. These named tensors are formal inputs, not a general
  automatic differentiation system for arbitrary tensor products.
* Connection keys use upper_lowerlower, with lower-slot symmetry implicit.
  p_kl denotes the intrinsic connection. Unlisted blocks vanish.
  RicciII and EinsteinII are lists of three covariant diagonal components
  without summation. TT, TK and KL denote covariant blocks. TI, IK and
  IJOffDiagonal vanish. RicciInternalTrace uses the internal inverse.
  RicciScalar is the full spacetime trace. The calculation combines normal,
  mixed and tangential curvature identities for this specific metric family.

## Reproduce the tests

Run `bash Tests/run_dynamic.sh` to check both entry points, or follow the steps below.

Run from the repository root in a clean process. Mathics3 10.0.1, SymPy 1.14
and NumPy are needed for the cross-check. The independent checker consumes
the actual symbolic output of the package.

~~~bash
python Tests/check_wl_structure.py
python Tests/check_standalone_consistency.py
{ echo 'Get["RAY.wl"];'; cat Tests/RAY_Dynamic_Tests.wl; } > /tmp/ray-test.wl
mathics -q -f /tmp/ray-test.wl > /tmp/ray-test.log
python Tests/check_dynamic.py < /tmp/ray-test.log
~~~

Repeat with Kernel/RAY.wl for the modular loader. In Mathematica, load
RAY.wl and then Get["Tests/RAY_Dynamic_Tests.wl"] in a dedicated test kernel.
The Python parser expects Mathics InputForm.

The independent calculation constructs the full metric, its first and second
coordinate derivatives at one point, differentiates the inverse and connection,
then contracts the curvature directly. It uses exact arithmetic, including
non-diagonal internal metrics, spatially varying warp, mixed derivatives,
anisotropy, evolving shape, and static and breathing limits. Random cases
are seeded. The 32 samples have n = 1, 2, 3, 6, 7. The jet comparisons use
unit warp, lapse and external scale factors at the evaluation point with
independent derivatives. Separate Wolfram tests exercise non-unit factors.
Finite samples are regression evidence, not a proof for symbolic n.

## Typeset output (1.6.0)

The one-line load notice applies to the dynamic model. It does not change
the conventions of separately supplied component metrics. Run RAYNotation[]
for the full legend and RAYPaperKeys[] for the list of available blocks.
In a notebook, evaluate RAYPaper["RicciTK"] without a trailing semicolon.
RAYPaper[] displays all blocks. Use individual equations for narrow windows.

The default chart uses the positive multiplicative warp Ω(t,y), log warp
A = ln Ω, raw lapse L = exp(σ/2), and three spatial exponents αᵢ.
The model is generated by RAYDynamicGeometry. The y dependence is implicit
in the formal internal derivatives. The display replaces K with half the
time derivative of the lower internal metric, differentiating before raising
indices. In the displayed formula ∂ₜ acts in the raw chart.
No time coordinate transformation, averaging or matter equations enter.

RAYPaper[m,key] keeps the actual scalar inputs of model m. In that display
Ω means the exponential of m["LogWarp"]. The formal internal derivatives
are not evaluated on an explicit manifold. The raw m[key] is unchanged.
Use m[key] for further algebra. The report is a notebook display, not PDF
file output. Use the notebook's own print or PDF save command as needed.

To run the display checks from a fresh kernel at the repository root,
load RAY.wl, then evaluate Get["Tests/RAY_Paper_Tests.wl"].

## Compact expressions in 1.7.0

For models built by RAYDynamicGeometry, `m["CompactEinsteinTT"]` gives the coordinate component, and `m["CompactRicciScalar"]` gives the spacetime scalar. RAYPaper uses these for the corresponding displays. The original raw keys are unchanged. The normal projection is `m["CompactEinsteinTT"]/(-m["MetricTT"])`. No field equations are assumed.

The spatial curvature in the Gauss constraint is the intrinsic internal scalar minus six times the internal Laplacian of log warp and twelve times its squared gradient. The spacetime scalar has coefficients minus eight and minus twenty for those two terms. The two copies of an internal trace use distinct dummy labels. Direct structural comparison before dummy relabeling can therefore fail.

The chart formatter recognizes Ω[t,y], σ[t] and α1[t] through α3[t] in their corresponding slots. Other functions keep their own names. The notation Ω in formal spatial derivatives always represents the exponential of the supplied log warp.
