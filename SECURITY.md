# Security policy

## What this project touches

- **On the stick:** the folder `ventoy/<theme>` and the `theme` section of `ventoy/ventoy.json`. ISO files, partitions and the boot loader are not touched.
- **Linux:** no root. A stick is recognised by its `VTOYEFI` partition. If the script mounted the stick itself, it unmounts it. `--shortcut` writes one file to your applications folder.
- **Windows:** no administrator rights. The `.bat` file starts PowerShell with `-ExecutionPolicy Bypass` for this one run only.
- **Network:** none. Nothing is downloaded.
- **The tests** use temporary folders and a fake `lsblk`.

## Reporting a vulnerability

Please use GitHub's private reporting: **Security → Report a vulnerability** on this repository.
Do not open a public issue for security problems.

## Supported versions

Only the latest release.
