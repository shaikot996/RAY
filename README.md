# RAY — Relativity and Geometry Toolkit

## Installation

[Download RAY.wl](https://github.com/shaikot996/RAY/raw/main/RAY.wl) and save it in Downloads.
In a fresh Mathematica kernel run

~~~mathematica
Get[FileNameJoin[{$HomeDirectory,"Downloads","RAY.wl"}]];
RAYVersion
~~~

Expected version **1.7.1**. This file runs on its own.
[Permanent installation and updates](QUICKSTART.md) · [Release assets](https://github.com/shaikot996/RAY/releases)

## Automatic updates with Needs

To opt in, load the **standalone** RAY.wl version 1.7.1 or newer and evaluate this once in a separate cell.

~~~mathematica
RAYEnableAutoUpdate[]
~~~

Restart the kernel. In each fresh kernel run

~~~mathematica
Needs["RAY`"]
~~~

The first load checks the latest GitHub release and runs newer package code automatically after checking the release SHA256 manifest and version. Enable this only if you trust the repository and its release process. Repeated Needs calls in a running kernel reuse the loaded package. Offline or failed checks use the local copy. For a reproducible session, set `$RAYOffline=True` before the first load.

## Worked notebooks

[Download the master folder](https://github.com/shaikot996/RAY/archive/refs/heads/main.zip) · [Command index](Examples/README.md)

Extract the archive. Open a notebook in Examples with Mathematica, start a fresh kernel and evaluate inputs in order with Shift+Enter. The loader prints its source and version. Each example stands alone.

| Level | Worked notebook | Check |
|---|---|---|
| 1 | [Flat spacetime and curved coordinates](Examples/01_Flat_Spacetime.nb) | Flat curvature in polar coordinates |
| 2 | [Expansion, shear and focusing](Examples/02_Bianchi_I.nb) | Anisotropic Raychaudhuri residual |
| 3 | [Scalar and Maxwell stress tensors](Examples/03_Matter.nb) | Scalar momentum and electric stress |
| 4 | [Evolution with two initial conditions](Examples/04_Numerical_Evolution.nb) | Two numerical solutions vs. sin and cos |
| 5 | [From abstract indices to components](Examples/05_Abstract_Indices.nb) | Bianchi identity and lowering a vector |
| 6 | [Warped blocks in symbolic dimensions](Examples/06_Warped_Blocks.nb) | Symbolic vs. explicit scalar curvature |
| 7 | [Covariant derivatives on the base](Examples/07_Covariant_Warp.nb) | Connection correction to a Hessian |
| 8 | [Crossed warp factors](Examples/08_Crossed_Warps.nb) | Seven partial-to-covariant differences |
| 9 | [Two warps with unrestricted dependence](Examples/09_Doubly_Twisted.nb) | Curved 2+2 component verification |
| 10 | [Warped Bianchi I geometry](Examples/RAY_Raw_Metric_Worked_Example.nb) | Raw 4+n geometry and a direct 5D mixed Ricci check |

The notebooks cover all 125 documented public symbols, including inert tensor heads and aliases. Held inputs keep network requests, dialogs and large optional reports out of Evaluate Notebook. The numerical example requires Mathematica.

## Notebook equations

[Open the worked Mathematica notebook](Examples/RAY_Raw_Metric_Worked_Example.nb) · [Download .nb](https://raw.githubusercontent.com/shaikot996/RAY/main/Examples/RAY_Raw_Metric_Worked_Example.nb)

Evaluate the cells in order. The example builds the raw warped metric, displays its curvature blocks and checks a nonzero mixed component directly from a five-dimensional connection.

~~~mathematica
RAYNotation[]
RAYPaper["MetricTT"]
RAYPaper["RicciTK"]
RAYPaper["RicciKL"]
RAYPaperKeys[]
RAYPaper[]
~~~

The startup notice summarizes the raw coordinate conventions. The default
display uses $g_{tt}=-\Omega^2 e^{\sigma}$ and $g_{ii}=\Omega^2 e^{\alpha_i}$
with no sum. Derivatives use raw time $t$. No Einstein-frame rescaling is
performed. The full report uses notebook typesetting and does not create a file.
[Notebook example](Examples/RAY_Paper.wl)

## Dynamic internal geometry

~~~mathematica
m = RAYDynamicGeometry[n,t,ell[t],A[t,y],{a1[t],a2[t],a3[t]}];
RAYPaper[m,"RicciTK"]
m["RicciTK"]
RAYExpandDynamic[m["RicciKL"]]
~~~

Use raw coordinate time, log warp A, lapse ell and spatial metric exponents a1, a2, a3.
The internal metric can evolve in both volume and shape.
[Notation, assumptions and tests](DYNAMIC.md) · [Example](Examples/RAY_Dynamic.wl) · [Release notes](RELEASE_NOTES_v1.7.1.md)

**RAY** is a Wolfram Language toolkit for explicit-component tensor geometry, general relativity, Raychaudhuri kinematics and dimension-independent curvature of time-warped product geometries.

**Tagline:** *Explicit and symbolic-dimensional tensor geometry for Wolfram Language.*

RAY is designed around a simple workflow: define an explicit metric matrix and coordinates, optionally define a congruence $u^\mu$, and then query curvature, invariants, kinematics, mixed-index tensors, nonzero components, or a complete report using compact commands.


## Constant warp factors now simplify correctly (v1.3.1)

If the first crossed warp factor is constant, its covariant Hessian, partial
derivatives, Laplace–Beltrami operator, and gradient norms are mathematically
zero. This is now automatic for numeric constants, including A=0 and A=1.

~~~mathematica
ClearAll[d,n,t,B,c];

g=RAYCrossWarpedGeometry[4,6,1,B[t]];
g["RicciExternal"] // RAYPretty
g["RicciInternal"] // RAYPretty
g["RicciMixed"] // RAYPretty           (* 0 *)
g["RicciScalar"] // RAYPretty

(* Unit external warp factor is A=0, since Exp[2A]=1. *)
unit=RAYCrossWarpedGeometry[4,6,0,B[t]];

(* User-declared constant symbolic warp amplitude c *)
symbolic=RAYCrossWarpedGeometry[d,n,c,B[t],
 "ConstantInternalWarp"->True];
~~~

A constant external warp is separately supported by
"ConstantExternalWarp"->True. These are explicit user assumptions for
symbolic fields; they should not be used for coordinate-dependent functions.

A symbolic B[t] indicates a field with a specified time argument, but the
reference external metric must also be specified before its abstract covariant
Hessian can be resolved into coordinate components. See the [paper-style
guide](PAPER_STYLE_WARPED_GUIDE.md) and [v1.3.1 release notes](RELEASE_NOTES_v1.3.1.md).

---

## Appendix C-style crossed doubly warped geometry (v1.3.0)

**New: exactly symbolic d+n Ricci/Einstein blocks in covariant or partial-plus-Christoffel form**, following the notation of arXiv:2512.19793 Appendix C (C.20–C.26). The metric class is Exp[2 A(y)] * hat[g](x) + Exp[2 B(x)] * tilde[g](y); unlike the previous time-only warped model, the two warp factors live on opposite coordinate factors.

~~~mathematica
ClearAll[d,n,A,B];
geo=RAYCrossWarpedGeometry[d,n,A,B,
 "DerivativeForm"->"Covariant"];
geo["RicciExternal"] // RAYPretty
geo["RicciInternal"] // RAYPretty
geo["RicciMixed"] // RAYPretty
geo["RicciScalar"] // RAYPretty
geo["EinsteinExternal"] // RAYPretty
RAYCrossWarpedReport[geo]

partial=RAYCrossWarpedGeometry[d,n,A,B,
 "DerivativeForm"->"Partial"];
Expand[RAYCrossToCovariant[partial["RicciExternal"]]-
 geo["RicciExternal"]]     (* 0 *)
~~~

[Complete paper-style guide](PAPER_STYLE_WARPED_GUIDE.md) · [Worked notebook code](Examples/RAY_AppendixC_CrossWarped.wl).

**Keep standalone updated:** GitHub Releases automatically builds the new downloadable standalone on every version. From Mathematica run RAYUpdateStandalone[] to retrieve the latest standalone with SHA256 verification and a backup, then restart the kernel.

---

## Coordinate-covariant warped geometry (v1.2.1)

**Correctness safeguard:** time-only symbolic warp calculations now reject A[t,x], B[t,x] and multivariable lapse functions; otherwise spatial derivative terms would be missing. To distinguish coordinates from genuine constant symbolic coefficients, list constant coefficients explicitly using "Parameters"->{c1,c2} in the time-only API. The new coordinate-covariant API supports a general d-dimensional base metric (with explicit integer d coordinates) and a fiber dimension n that remains symbolic.

~~~mathematica
ClearAll[d,n,t,x,A,B,sigma];
abstract = RAYAbstractWarpedCurvature[d,n,B[t,x]];
abstract["RicciScalar"] // RAYPretty

baseMetric = DiagonalMatrix[{-Exp[sigma[t]],Exp[2A[t,x]]}];
model = RAYCovariantWarpedMetric[
 "WarpedExample",{t,x},baseMetric,n,B[t,x],
 "IntrinsicGeometry"->"General"];
model["WarpCovariantHessian"] // MatrixForm
model["FullBaseRicciTensor"] // MatrixForm
model["FullFiberRicciTensor"] // RAYPretty
model["FullRicciScalar"] // RAYReadable

RAYWeylRescale[d,B[t,x]]["RicciScalar"] // RAYReadable
~~~

The covariant Hessian includes Christoffel terms; partial and covariant derivatives have separate notation. Intrinsic Ricci tensors render with tildes. Partial derivative fractions are the default; use RAYReadable[expr,"DerivativeNotation"->"Dot"] for optional time dots.

[Notebook examples](Examples/RAY_CovariantWarped_Example.wl) · [v1.2.1 release notes](RELEASE_NOTES_v1.2.1.md). Verification: **278/278 Wolfram kernel tests passed**, including independent full 3D/4D Ricci tensors and 3D Weyl curvature.

---

## Fully symbolic d+n warped products (v1.2.0)

**New:** exact symbolic Ricci, Einstein and field equations with external spacetime dimension **d** and internal dimension **n** left unassigned. This does not build a finite matrix of symbolic size. The exact formulas hold for time-orthogonal warped products with time-independent intrinsic spatial reference metrics.

~~~mathematica
ClearAll[d,n,t,A,B];

g=RAYGeneralWarpedMetric[d,n,A[t],B[t],
 "Time"->t,"InternalGeometry"->"General"];

g["TotalDimension"]                (* d+n *)
g["RicciTimeTime"] // RAYReadable
g["RicciScalar"] // RAYReadable
g["EinsteinTimeTime"] // RAYReadable
g["Blocks"][[2,"RicciTensor"]] // RAYPretty
RAYWarpedReport[g]
~~~

Supports arbitrary internal Ricci tensors, constant curvature, Einstein reference metrics, a nontrivial lapse and any number of warped spatial blocks. The new RAYWarpedFieldEquations handles Lambda plus homogeneous energy density and block pressures while retaining tensor constraints on non-Einstein blocks. RAYWarpedToComponents specializes integer dimensions into the older component geometry engine.

**Complete derivations, scope and examples:** [SYMBOLIC_DN_GUIDE.md](SYMBOLIC_DN_GUIDE.md). **Executable checks:** Tests/RAY_SymbolicWarped_Tests.wl (82 new cases). **Wolfram verification:** 82 new cases and 150 existing regression/benchmark cases pass (232/232).

---

## Development branch: matter, equations, numerics and symbolic tools

The v1.1 API extends the explicit-component toolkit with:

- direct raw expressions from full calls such as `RAYRaw[RAYRicci["dd"]]`;
- scalar/Maxwell and general algebraic inverse-metric matter Lagrangians, with Hilbert stress tensors;
- `RAYEinsteinEquations` with vacuum default and configurable cosmological constant/coupling;
- `RAYSolve`, `RAYPlot` and a front-end `RAYSolveWizard` for multiple initial conditions;
- `RAYCovD`, `RAYWarpedMetric`, formal `RAYSymbolicMetric`, and `RAYConventions[]`.

See **[DEVELOPMENT_API.md](DEVELOPMENT_API.md)** for examples, detailed options, and the boundary between implemented component calculations and the future xAct-level symbolic engine. Run `Tests/RAY_Development_Tests.wl` for the new regression cases. The documented APIs are included in v1.1.0 on the main branch.

## Current scope

RAY currently provides:

- arbitrary-dimensional explicit metrics;
- either mostly-plus or mostly-minus signature, carried directly by the metric;
- Christoffel symbols;
- Riemann tensor with configurable index positions;
- Ricci tensor and Ricci scalar;
- Einstein tensor;
- Weyl tensor;
- Kretschmann scalar;
- $R_{\mu\nu}R^{\mu\nu}$;
- $C_{\mu\nu\rho\sigma}C^{\mu\nu\rho\sigma}$;
- mixed-index tensor access;
- nonzero-component tables in readable `TraditionalForm`;
- normalized non-null congruences;
- $\nabla_\mu u_\nu$ and $\nabla_\mu u^\nu$;
- expansion, acceleration, shear, and vorticity;
- shear and vorticity scalars;
- $R_{\mu\nu}u^\mu u^\nu$;
- $\nabla_\mu a^\mu$;
- the Raychaudhuri equation term-by-term;
- consistency checks for the kinematical decomposition and Raychaudhuri identity;
- raw symbolic output for further algebra.

The Raychaudhuri implementation uses expanded definitions built directly from covariant derivatives, the metric, the congruence, and acceleration. It does **not** explicitly introduce a spatial-projector tensor in the shear/vorticity implementation.

---

## Single-file installation (Windows, Linux, macOS)

Download the **[latest RAY.wl release asset](https://github.com/shaikot996/RAY/releases/latest/download/RAY.wl)**. This is the entire package bundled into a single Wolfram Language file. Open Mathematica and run:

~~~mathematica
Get["C:\\Users\\YourUser\\Downloads\\RAY.wl"]
RAYVersion
RAYHelp[]
~~~

Replace the path with the actual location. No other RAY package files are required.

If you prefer the conventional application installation, download the **whole repository** (including the Kernel folder) and follow the steps below. Only that form is loaded through Needs["RAY`"] by default.

The extended API is described in [DEVELOPMENT_API.md](DEVELOPMENT_API.md), and [release notes](RELEASE_NOTES_v1.1.0.md) explain the implemented and still-experimental parts.

**Kernel verification:** 7 original regression tests, 11 development tests, 62 benchmarks, 35 formatting and 35 handwritten curvature cases passed (150/150). Run Tests/RAY_Benchmarks.wl for reproducible functional benchmarks; GUI wizard interaction requires a local Mathematica front end.

---

## Handwritten curvature output — v1.1.2

RAY now displays Ricci and Einstein tensors **as labeled, nonzero coordinate components**, rather than one huge sideways matrix. For example, `RAYRicci["dd"]` shows lines for R_tt, R_xx, R_yy and R_zz. This presentation is backed by the exact computed array.

~~~mathematica
RAYRicci["dd"]                      (* concise component-wise equations *)
RAYRicciScalar[]                    (* time dots, explicit partial derivatives *)
RAYEinstein["dd"]                   (* coordinate-labeled Einstein components *)
RAYNonzeroRicci["dd"]               (* existing sparse report, improved math *)
RAYRicci["dd","Matrix"]             (* original full matrix, handwritten math *)
RAYRicci["dd",2,2]                  (* one component with readable notation *)

RAYRicciScalar[] // RAW             (* normal Mathematica input, e.g. A'[t] *)
RAYRicci["dd"] // RAW               (* full component array in Mathematica input *)
RAYReadable[RAYRaw["RicciScalar"]]  (* pretty display of an algebra-ready expression *)

ric = RAYRaw["Ricci","dd"];         (* unchanged, actual array for algebra *)
MatrixForm[ric]                     (* raw full matrix if you prefer *)
~~~

**Notation:** a function of time renders with dots over the function name; derivatives of multivariable metric functions are displayed as explicit partial derivative fractions. Large scalar expressions collect common exponential warp factors where feasible; they do **not** substitute assumed curvature identities or modify RAY's physics.

**RAW means notebook input syntax**, not the old literal `InputForm` printer. It uses Mathematica StandardForm-style source, preserving square brackets, primes such as `A'[t]`, and ordinary Wolfram function syntax for abstract tensors. Copying the output back into an input cell reconstructs the original algebraic expression. RAW is a **display wrapper**; for computation retain your variable or call `RAYRaw[...]`.

`RAYReadable` and `RAYPretty` are presentation conveniences; if you explicitly request `RAYRaw[...] // TraditionalForm` you are invoking Mathematica's own derivative formatting rather than RAY's improved handwritten display. Use `RAYReadable[RAYRaw[...]]` instead.

Tests: `Tests/RAY_Handwritten_Tests.wl` (35 cases). Combined with 35 formatting, 7 geometry, 11 development and 62 benchmark cases, **150 Wolfram kernel tests passed**.

---

## Notebook-friendly mathematical output (v1.1.1)

Abstract RAY tensors now render automatically in Mathematica's default **StandardForm** and **TraditionalForm** as \(A^i\), \(B_i\), \(g_{ab}\), \(R^a{}_{bcd}\), \(\nabla_a A^b\), etc. The display is backed by an **InterpretationBox**, so copying the box back into an input cell preserves the underlying RAYTensor or RAYNabla expression. Mathematical formatting does not change symbolic evaluation, tensor canonicalization or contractions.

~~~mathematica
expr = RAYTensor["A",{RAYUp[i]}] RAYTensor["B",{RAYDown[i]}] -
       RAYTensor["A",{RAYUp[j]}] RAYTensor["B",{RAYDown[j]}];

expr                             (* mathematical notation by default *)
expr // RAYPretty                (* request handwritten mathematics *)
expr // RAW                      (* show input syntax: RAYTensor[...] *)
RAYCanonicalize[expr]            (* 0 *)

RAYTensor["Riemann",
  {RAYUp[a],RAYDown[b],RAYDown[c],RAYDown[d]}]

RAYAbstractCovD[RAYTensor["A",{RAYUp[b]}],a]
~~~

**Postfix RAW**: `expr // RAW` is equivalent to `RAW[expr]`. It unwraps common TraditionalForm/MatrixForm/TableForm wrappers and **displays** the exact Wolfram Language syntax using notebook-style StandardForm. `RAW` returns a source-code **display wrapper**, not a replacement for the algebraic expression; keep the original `expr` for further tensor manipulation (or use RAYRaw[...] for explicit tensors). For example, `RAYRicci["dd"] // RAW` shows an unformatted component matrix.

The v1.1.2 package has **150 passing Wolfram kernel checks**, including a separate 35-case handwritten curvature presentation suite. These include programmatic notebook-box round trips; graphical notebook front-end interaction has not been tested separately.

---

## Installation

RAY can be loaded either as a normal Wolfram application, as a paclet, or directly from the repository.

### Recommended on Linux / EndeavourOS

First ask Mathematica where your personal Wolfram directory is:

```mathematica
$UserBaseDirectory
```

On current Wolfram installations this is commonly something like:

```text
/home/your-username/.Wolfram
```

RAY should then live inside the `Applications` directory as

```text
~/.Wolfram/Applications/RAY/
```

with a structure like

```text
RAY/
├── Kernel/
│   └── RAY.wl
├── RAY.m
├── RAY.wl
├── PacletInfo.wl
├── README.md
└── ...
```

If you downloaded or cloned the repository as `RAY`, install it with:

```bash
mkdir -p ~/.Wolfram/Applications
cp -r RAY ~/.Wolfram/Applications/
```

If a previous copy is already installed and you want to replace it:

```bash
rm -rf ~/.Wolfram/Applications/RAY
cp -r RAY ~/.Wolfram/Applications/
```

Then restart Mathematica and load RAY with:

```mathematica
Needs["RAY`"]
```

Check the installation with:

```mathematica
RAYVersion
RAYHelp[]
```

### Automatic Linux installer

The repository includes `install-linux.sh`. From inside the repository:

```bash
chmod +x install-linux.sh
./install-linux.sh
```

It copies the package to:

```text
~/.Wolfram/Applications/RAY/
```

and replaces an older installed copy if one exists.

After that, restart Mathematica and run:

```mathematica
Needs["RAY`"]
RAYHelp[]
```

### Paclet installation

You can also install the repository as a paclet:

```mathematica
PacletInstall["/full/path/to/RAY"]
Needs["RAY`"]
```

For development without permanently installing it:

```mathematica
PacletDirectoryLoad["/full/path/to/RAY"]
Needs["RAY`"]
```

### Direct load

To use RAY directly from a cloned/downloaded repository:

```mathematica
Get["/full/path/to/RAY/RAY.wl"]
```

### Confirm where Mathematica searches for packages

Inside Mathematica:

```mathematica
$Path
```

and:

```mathematica
FileNameJoin[{$UserBaseDirectory, "Applications"}]
```

These show the package search paths and your user `Applications` directory.

---

## First commands

```mathematica
RAYHelp[]
RAYAbout[]
```

Focused help:

```mathematica
RAYHelp["Ricci"]
RAYHelp["RAYShear"]
```

Standard Wolfram Language usage messages also work:

```mathematica
?RAYRicci
?RAYShear
?RAYRiemann
```

---

# Example 1 — anisotropic Bianchi-I and Raychaudhuri kinematics

Define

```math
ds^2=-dt^2+e^{2b_1(t)}dx^2+e^{2b_2(t)}dy^2+e^{2b_3(t)}dz^2.
```

```mathematica
RAYDefineMetric[
  "BianchiI",
  {t, x, y, z},
  DiagonalMatrix[{
    -1,
    Exp[2 b1[t]],
    Exp[2 b2[t]],
    Exp[2 b3[t]]
  }],
  Assumptions -> Element[{t, x, y, z}, Reals]
];
```

Define a comoving congruence. `RAYDefineCongruence` takes **contravariant** components $u^\mu$:

```mathematica
RAYDefineCongruence[
  "Comoving",
  {1, 0, 0, 0}
];
```

Now query the kinematics:

```mathematica
RAYExpansion[]
RAYAcceleration["u"]
RAYShear["dd"]
RAYVorticity["dd"]
RAYShearScalar[]
RAYVorticityScalar[]
```

Request individual components using physical indices $0,1,2,3$:

```mathematica
RAYShear["dd", 1, 1]
RAYShear["ud", 1, 1]
RAYCovariantDerivativeU["dd", 0, 1]
```

Display only nonzero components:

```mathematica
RAYNonzeroShear["dd"]
RAYNonzeroVorticity["dd"]
```

Inspect the Raychaudhuri equation:

```mathematica
RAYRaychaudhuriTerms[]
RAYRaychaudhuriResidual[]
RAYKinematicChecks[]
```

For the default Bianchi-I example, the expansion is

```math
\Theta=\dot b_1+\dot b_2+\dot b_3.
```

---

# Example 2 — Schwarzschild geometry

Using the mostly-plus convention,

```math
ds^2=
-\left(1-\frac{2M}{r}\right)dt^2
+\left(1-\frac{2M}{r}\right)^{-1}dr^2
+r^2d\theta^2+r^2\sin^2\theta\,d\phi^2.
```

```mathematica
RAYDefineMetric[
  "Schwarzschild",
  {t, r, \[Theta], \[Phi]},
  DiagonalMatrix[{
    -(1 - 2 M/r),
    1/(1 - 2 M/r),
    r^2,
    r^2 Sin[\[Theta]]^2
  }],
  Assumptions -> r > 2 M > 0 && 0 < \[Theta] < Pi
];
```

Curvature quantities:

```mathematica
RAYNonzeroChristoffel[]
RAYNonzeroRiemann["uddd"]
RAYRicci["dd"]
RAYRicciScalar[]
RAYWeyl["dddd"]
RAYKretschmann[]
```

Expected vacuum checks:

```math
R_{\mu\nu}=0,
\qquad
R=0,
```

and

```math
R_{\mu\nu\rho\sigma}R^{\mu\nu\rho\sigma}
=
\frac{48M^2}{r^6}.
```

You can request a single component directly:

```mathematica
RAYRiemann["uddd", 1, 0, 1, 0]
RAYRicci["dd", 0, 0]
RAYWeyl["dddd", 0, 1, 0, 1]
```

---

# Example 3 — arbitrary dimension

RAY does not hard-code four dimensions. The dimension is inferred from the metric and coordinate list.

For 5D Minkowski spacetime:

```mathematica
RAYDefineMetric[
  "Minkowski5D",
  {t, x1, x2, x3, x4},
  DiagonalMatrix[{-1, 1, 1, 1, 1}]
];

RAYDimension[]
RAYRiemann["uddd"]
RAYRicci["dd"]
```

Define a 5D inertial congruence:

```mathematica
RAYDefineCongruence[
  "Inertial5D",
  {1, 0, 0, 0, 0}
];

RAYExpansion[]
RAYRaychaudhuriResidual[]
```

---

# Example 4 — mixed index positions

Index-configuration strings use:

- `u` = upper index;
- `d` = lower index.

Examples:

```mathematica
RAYRicci["dd"]
RAYRicci["ud"]
RAYRicci["uu"]

RAYRiemann["uddd"]
RAYRiemann["dddd"]
RAYRiemann["uudd"]
RAYRiemann["uuuu"]

RAYShear["dd"]
RAYShear["ud"]
RAYShear["uu"]
```

For example,

```mathematica
RAYShear["ud", 1, 1]
```

returns the component corresponding to

```math
\sigma^1{}_1.
```

---

# Example 5 — one-command reports

Geometry report:

```mathematica
RAYGeometry[]
```

Raychaudhuri/kinematics report:

```mathematica
RAYRaychaudhuri[]
```

Full report:

```mathematica
RAYReport[]
```

---

## Raw symbolic output

Human-facing commands are formatted for notebook readability. For subsequent symbolic manipulation, use `RAYRaw`.

```mathematica
rawRicci = RAYRaw["Ricci", "dd"];
rawRiemann = RAYRaw["Riemann", "uddd"];
rawShearMixed = RAYRaw["Shear", "ud"];

rawR = RAYRaw["RicciScalar"];
rawK = RAYRaw["Kretschmann"];
rawTheta = RAYRaw["Expansion"];
rawResidual = RAYRaw["RaychaudhuriResidual"];
```

---

## Curvature convention

RAY uses

```math
R^\rho{}_{\sigma\mu\nu}
=
\partial_\mu\Gamma^\rho{}_{\nu\sigma}
-\partial_\nu\Gamma^\rho{}_{\mu\sigma}
+\Gamma^\rho{}_{\mu\lambda}\Gamma^\lambda{}_{\nu\sigma}
-\Gamma^\rho{}_{\nu\lambda}\Gamma^\lambda{}_{\mu\sigma},
```

with

```math
R_{\sigma\nu}
=
R^\rho{}_{\sigma\rho\nu}.
```

---

## Raychaudhuri convention

For a normalized non-null congruence in $d>1$ dimensions,

```math
\epsilon=u^\mu u_\mu=\pm1,
```

and RAY evaluates

```math
u^\alpha\nabla_\alpha\Theta
=
-\frac{\Theta^2}{d-1}
-\sigma_{\mu\nu}\sigma^{\mu\nu}
+\omega_{\mu\nu}\omega^{\mu\nu}
-R_{\mu\nu}u^\mu u^\nu
+\nabla_\mu a^\mu.
```

The metric itself carries the signature; RAY does not hard-code mostly-plus or mostly-minus.

---

## Development status

**RAY 1.1.1 includes matter variations, numerical workflows, and an initial abstract-index algebra layer.**

The current release is intended to provide a clean explicit-component foundation. The project is actively evolving, and the present API should be regarded as usable but not yet frozen.

Current priorities are:

- correctness and transparent conventions;
- readable notebook output;
- explicit component access;
- dimension-independent formulas;
- reproducible regression tests;
- a simple interface suitable for research calculations.

---

## Future directions

Planned or exploratory directions include:

### Tensor and geometry infrastructure

- coordinate transformations;
- tensor symmetries and canonicalization;
- more efficient sparse tensor storage;
- faster high-dimensional calculations;
- parallel component evaluation;
- additional curvature invariants;
- geodesics and geodesic deviation;
- tetrads/vielbeins;
- orthonormal-frame components;
- spin connections;
- Cartan structure equations;
- differential forms and exterior calculus;
- ADM / $3+1$ decomposition.

### xAct interoperability

A major future goal is interoperability with the **xAct** ecosystem, including:

- importing/exporting explicit RAY metrics;
- converting RAY component tensors into xAct-compatible objects;
- using xAct for abstract-index manipulations while retaining RAY's explicit-component interface;
- cross-checking curvature and kinematical quantities between the two systems.

### Supergravity and higher-dimensional gravity

Longer-term extensions are intended to support calculations useful in string theory and supergravity, including:

- arbitrary $p$-form field strengths;
- Hodge duals;
- flux contractions and stress tensors;
- Einstein-form systems in higher dimensions;
- vielbein and spin-connection utilities;
- gamma-matrix infrastructure;
- Killing-spinor equations;
- bosonic supergravity equations of motion;
- Bianchi identities for form fields;
- dimensional reduction and compactification utilities;
- warped products;
- flux compactifications;
- effective lower-dimensional quantities.

These directions are **not yet implemented** in Version 1 unless explicitly present in the current API.

---

## Testing

Regression tests are included in:

```text
Tests/RAY_Tests.wl
```

Run them after loading RAY:

```mathematica
Get["/full/path/to/RAY/Tests/RAY_Tests.wl"]
```

The current suite covers representative checks including Bianchi-I, Schwarzschild, FLRW, higher-dimensional flat spacetime, signature changes, rotating congruences, and low-dimensional Weyl behavior.

---


## Fully general coordinate-independent double warp

RAY 1.4.0 includes RAYDoubleWarpedGeometry[d,n,A,B] for arbitrary smooth A(x,y) and B(x,y). Neither warp is silently restricted to external-only or internal-only coordinates. Returns the full symbolic d+n Ricci tensor external/internal/mixed sectors, Ricci scalar, and Einstein tensors. Use RAYDoubleWarpedToComponents to supply reference coordinate lists and matrices, compute exact tensor components and verify the general analytic identities against an independent Levi-Civita calculation.

**[Full formulas, conventions, and Mathematica examples](GENERAL_DOUBLE_WARP.md)**

~~~mathematica
ClearAll[d,n,A,B];
model = RAYDoubleWarpedGeometry[d,n,A,B];
RAYDoubleWarpedReport[model]
model["RicciMixed"] // RAYPretty
~~~

The legacy RAYCrossWarpedGeometry retains its separable semantics; set "WarpDependence"->"General" for the unrestricted formula.

## Repository structure

```text
RAY/
├── Kernel/
│   └── RAY.wl
├── Examples/
│   └── RAY_QuickStart.wl
├── Tests/
│   └── RAY_Tests.wl
├── .github/
│   ├── ISSUE_TEMPLATE/
│   ├── workflows/
│   └── pull_request_template.md
├── PacletInfo.wl
├── RAY.wl
├── RAY.m
├── install-linux.sh
├── README.md
├── LICENSE
├── CITATION.cff
├── CHANGELOG.md
├── CONTRIBUTING.md
├── CONTRIBUTORS.md
├── AI_ASSISTANCE.md
└── ROADMAP.md
```

---

## Citation

If RAY contributes to a research calculation, please cite the repository. GitHub can generate citation metadata from the included `CITATION.cff`.

---

## AI-assisted development

Parts of the package architecture, code review, testing strategy, documentation, and repository preparation were developed with assistance from **ChatGPT by OpenAI**.

See [`AI_ASSISTANCE.md`](AI_ASSISTANCE.md) for the attribution statement.

---

## License

RAY is released under the **MIT License**. See [`LICENSE`](LICENSE).

---

## Project status

**Version:** 1.7.1
**Status:** under active development  
**Language:** Wolfram Language  
**Primary focus:** explicit-component tensor geometry, general relativity, and Raychaudhuri kinematics
