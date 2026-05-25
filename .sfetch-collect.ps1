$ErrorActionPreference = 'SilentlyContinue'
function Emit($Name, $Value) { if ([string]::IsNullOrWhiteSpace([string]$Value)) { $Value = 'unknown' }; Write-Output ([string]$Value).Trim() }
$cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
Add-Type -AssemblyName Microsoft.VisualBasic
$ci = New-Object Microsoft.VisualBasic.Devices.ComputerInfo
$mm = Get-Counter '\Memory\Available MBytes'
$totalMem = [math]::Round($ci.TotalPhysicalMemory / 1GB)
$freeMem = [math]::Round($mm.CounterSamples[0].CookedValue / 1024)
$usedMem = $totalMem - $freeMem
$disk = New-Object System.IO.DriveInfo 'C'
$usedDisk = [math]::Round(($disk.TotalSize - $disk.AvailableFreeSpace) / 1GB)
$totalDisk = [math]::Round($disk.TotalSize / 1GB)
$diskPct = [math]::Round((($disk.TotalSize - $disk.AvailableFreeSpace) / $disk.TotalSize) * 100)
$uptimeSource = Get-Counter '\System\System Up Time'
$upSeconds = [int]$uptimeSource.CounterSamples[0].CookedValue
$up = [TimeSpan]::FromSeconds($upSeconds)
Add-Type -AssemblyName System.Windows.Forms
$screen = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
Emit userhost ($env:USERNAME + '@' + $env:COMPUTERNAME)
Emit os ($cv.ProductName + ' ' + $cv.DisplayVersion)
Emit version ($cv.CurrentBuild + '.' + $cv.UBR)
Emit kernel ([System.Environment]::OSVersion.VersionString)
Emit uptime (([math]::Floor($up.TotalDays).ToString() + 'd ' + $up.Hours + 'h ' + $up.Minutes + 'm'))
Emit shell ('PowerShell ' + $PSVersionTable.PSVersion.ToString())
Emit cpu $env:PROCESSOR_IDENTIFIER
Emit gpu 'unknown'
Emit memory ($usedMem.ToString() + ' GiB / ' + $totalMem + ' GiB')
Emit disk ($usedDisk.ToString() + ' GiB / ' + $totalDisk + ' GiB (' + $diskPct + '% used)')
Emit display ($screen.Width.ToString() + 'x' + $screen.Height)
Emit board 'unknown'
Emit bios 'unknown'
