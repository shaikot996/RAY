# RAY: one-file installation

[Download RAY.wl from main](https://github.com/shaikot996/RAY/raw/main/RAY.wl) · [Versioned releases](https://github.com/shaikot996/RAY/releases)

RAY.wl is the complete Wolfram Language package. No compilation or additional modules required.

## Load directly

Save RAY.wl to Downloads:

~~~mathematica
Get[FileNameJoin[{$HomeDirectory,"Downloads","RAY.wl"}]];
RAYVersion
RAYHelp[]
~~~

## Install for Needs (Windows, Linux, macOS)

~~~mathematica
src=FileNameJoin[{$HomeDirectory,"Downloads","RAY.wl"}];
dir=FileNameJoin[{$UserBaseDirectory,"Applications"}];
If[!DirectoryQ[dir],CreateDirectory[dir,CreateIntermediateDirectories->True]];
CopyFile[src,FileNameJoin[{dir,"RAY.wl"}],OverwriteTarget->True];
~~~

Restart kernel and run:

~~~mathematica
Needs["RAY`"];
RAYVersion
~~~

## Updating an installed copy

Loading RAY does not access GitHub. From 1.7.0, run `RAYCheckUpdate[]` to compare with the latest release. From 1.6.0 or later, install the latest published release with

~~~mathematica
RAYUpdate[]
~~~

Restart the kernel and evaluate the following cells separately to bypass older copies elsewhere on the search path.

~~~mathematica
Get[FileNameJoin[{$UserBaseDirectory,"Applications","RAY.wl"}]]
RAYVersion
~~~

Examples in a source checkout prefer the package in that checkout. Update the checkout or extract a new [master folder](https://github.com/shaikot996/RAY/archive/refs/heads/main.zip) to use the new notebooks. A running kernel retains its definitions until restarted.

RAYUpdateStandalone[] remains an older command name for the same verified updater.
Existing installations are backed up to RAY.wl.previous.
If the older updater reports a SHA256 mismatch, install the RAY.wl release file manually once using the first two sections.

## Test general d+n geometry

~~~mathematica
ClearAll[d,n,t,A,B];
g=RAYGeneralWarpedMetric[d,n,A[t],B[t],
 "Time"->t,"InternalGeometry"->"General"];
g["TotalDimension"]
g["RicciScalar"]//RAYReadable
~~~

## Arbitrary doubly twisted d+n metric

~~~mathematica
ClearAll[d,n,A,B];
geo=RAYDoubleWarpedGeometry[d,n,A,B];
RAYDoubleWarpedReport[geo]
~~~

For both warps varying in all external and internal coordinates, see GENERAL_DOUBLE_WARP.md. The reference metrics need not be diagonal, Kähler, Einstein, or constant curvature.
