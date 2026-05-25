// sfetch: a tiny neofetch-style system summary for Windows, written in S+.

fn firstLine(text) {
  let parts = split(text, "\n");
  return parts[0];
}

fn at(items, index) {
  if (index < len(items)) {
    return firstLine(items[index]);
  }
  return "unknown";
}

fn info(label, value) {
  return label + " " + value;
}

fn colorBlocks() {
  return "[][][][][][]";
}

let collector =
"$ErrorActionPreference = 'SilentlyContinue'\n" +
"function Emit($Name, $Value) { if ([string]::IsNullOrWhiteSpace([string]$Value)) { $Value = 'unknown' }; Write-Output ([string]$Value).Trim() }\n" +
"$cv = Get-ItemProperty 'HKLM:\\SOFTWARE\\Microsoft\\Windows NT\\CurrentVersion'\n" +
"Add-Type -AssemblyName Microsoft.VisualBasic\n" +
"$ci = New-Object Microsoft.VisualBasic.Devices.ComputerInfo\n" +
"$mm = Get-Counter '\\Memory\\Available MBytes'\n" +
"$totalMem = [math]::Round($ci.TotalPhysicalMemory / 1GB)\n" +
"$freeMem = [math]::Round($mm.CounterSamples[0].CookedValue / 1024)\n" +
"$usedMem = $totalMem - $freeMem\n" +
"$disk = New-Object System.IO.DriveInfo 'C'\n" +
"$usedDisk = [math]::Round(($disk.TotalSize - $disk.AvailableFreeSpace) / 1GB)\n" +
"$totalDisk = [math]::Round($disk.TotalSize / 1GB)\n" +
"$diskPct = [math]::Round((($disk.TotalSize - $disk.AvailableFreeSpace) / $disk.TotalSize) * 100)\n" +
"$uptimeSource = Get-Counter '\\System\\System Up Time'\n" +
"$upSeconds = [int]$uptimeSource.CounterSamples[0].CookedValue\n" +
"$up = [TimeSpan]::FromSeconds($upSeconds)\n" +
"Add-Type -AssemblyName System.Windows.Forms\n" +
"$screen = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds\n" +
"Emit userhost ($env:USERNAME + '@' + $env:COMPUTERNAME)\n" +
"Emit os ($cv.ProductName + ' ' + $cv.DisplayVersion)\n" +
"Emit version ($cv.CurrentBuild + '.' + $cv.UBR)\n" +
"Emit kernel ([System.Environment]::OSVersion.VersionString)\n" +
"Emit uptime (([math]::Floor($up.TotalDays).ToString() + 'd ' + $up.Hours + 'h ' + $up.Minutes + 'm'))\n" +
"Emit shell ('PowerShell ' + $PSVersionTable.PSVersion.ToString())\n" +
"Emit cpu $env:PROCESSOR_IDENTIFIER\n" +
"Emit gpu 'unknown'\n" +
"Emit memory ($usedMem.ToString() + ' GiB / ' + $totalMem + ' GiB')\n" +
"Emit disk ($usedDisk.ToString() + ' GiB / ' + $totalDisk + ' GiB (' + $diskPct + '% used)')\n" +
"Emit display ($screen.Width.ToString() + 'x' + $screen.Height)\n" +
"Emit board 'unknown'\n" +
"Emit bios 'unknown'\n";

let helper = ".sfetch-collect.ps1";
write(helper, collector);
let facts = split(shell("powershell -NoProfile -ExecutionPolicy Bypass -File " + helper), "\n");

let logo = [
  "        ,.=:!!t3Z3z.,                 ",
  "       :tt:::tt333EE3                 ",
  "       Et:::ztt33EEE @Ee.,      ..,   ",
  "      ;tt:::tt333EE7 ;EEEEEEttttt33# ",
  "     :Et:::zt333EEQ. $EEEEEttttt33QL ",
  "     it::::tt333EEF @EEEEEEttttt33F  ",
  "    ;3=*^```\"*4EEV :EEEEEEttttt33@.  ",
  "    ,.=::::!t=., ` @EEEEEEtttz33QF   ",
  "   ;::::::::zt33)   \"4EEEtttji3P*    ",
  "  :t::::::::tt33.:Z3z..  `` ,..g.    ",
  "  i::::::::zt33F AEEEtttt::::ztF     ",
  " ;:::::::::t33V ;EEEttttt::::t3      ",
  " E::::::::zt33L @EEEtttt::::z3F      ",
  "{3=*^```\"*4E3) ;EEEtttt:::::tZ`      ",
  "             ` :EEEEtttt::::z7       ",
  "                 \"VEzjt:;;z>*`       "
];

let lines = [
  at(facts, 0),
  "----------------",
  info("OS:       ", at(facts, 1)),
  info("Version:  ", at(facts, 2)),
  info("Kernel:   ", at(facts, 3)),
  info("Uptime:   ", at(facts, 4)),
  info("Shell:    ", at(facts, 5)),
  info("CPU:      ", at(facts, 6)),
  info("GPU:      ", at(facts, 7)),
  info("Memory:   ", at(facts, 8)),
  info("Disk C:   ", at(facts, 9)),
  info("Display:  ", at(facts, 10)),
  info("Board:    ", at(facts, 11)),
  info("BIOS:     ", at(facts, 12)),
  "",
  colorBlocks()
];

let i = 0;
while (i < len(logo)) {
  print(logo[i] + "  " + lines[i]);
  i = i + 1;
}
