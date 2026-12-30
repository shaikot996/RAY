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

### Upgrading from 1.6 or 1.7.0

Run `RAYUpdate[]` once, restart the kernel, then evaluate these lines in **separate cells**.

~~~mathematica
Get[FileNameJoin[{$UserBaseDirectory,"Applications","RAY.wl"}]]
RAYEnableAutoUpdate[]
~~~

Restart once more. Use `FindFile["RAY`"]` if an old installation shadows the loader. It should resolve to RAY.wl in the user Applications directory. Directly loading a checkout bypasses the installed loader.

### Files and recovery

The installer preserves the old standalone as RAY.wl.before-auto. The small loader occupies Applications/RAY.wl and loads RAY-current.wl in that directory. Each upgrade stages a tag-specific download, checks its manifest, preserves RAY-current.wl.previous and renames the staged file into place. The checksum detects mismatched bytes. It comes from the same release as the code. A failure inside the newly loaded package may require restarting and restoring the previous file manually. After an interrupted install, remove RAY-current.wl.lock only when no updates are running.

For permanent manual mode, copy RAY-current.wl over Applications/RAY.wl and restart. Preserve or move the separate cache before enabling again. Keep a pinned checkout for reproducing published work.

## Manual updates

Without the optional loader, loading RAY does not access GitHub. From 1.7.0, run `RAYCheckUpdate[]` to compare with the latest release. From 1.6.0 or later, install the latest published release with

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
