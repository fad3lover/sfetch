# sfetch

A tiny neofetch-style system summary for Windows, written in S+ from
[`fad3lover/s`](https://github.com/fad3lover/s).

## Run

```powershell
powershell -ExecutionPolicy Bypass -File .\splus.ps1 .\sfetch.sp
```

If you have installed the short `s` command from the S+ project, you can run:

```powershell
s .\sfetch.sp
```

## What It Shows

- user and computer name
- Windows edition and build
- kernel string
- uptime
- shell version
- CPU
- memory
- C: drive usage
- primary display resolution

The script stays in S+ for formatting and uses one temporary PowerShell collector
file for Windows system facts.
