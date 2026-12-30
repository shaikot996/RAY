# RAY 1.7.1

RAYEnableAutoUpdate[] installs an optional loader for the first Needs call in a fresh kernel. It compares numeric versions, fetches assets for the specific newer release, checks SHA256, backs up the package and loads the update immediately. Use $RAYOffline=True before loading to skip the online check. Plain standalone files and source checkouts remain manual. See [setup and recovery](https://github.com/shaikot996/RAY/blob/main/QUICKSTART.md).
