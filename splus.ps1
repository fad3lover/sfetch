param(
    [Parameter(Position=0)][string]$Path,
    [switch]$Tokens
)

Import-Module "$PSScriptRoot\src\SPlus.psm1" -Force -DisableNameChecking

if (-not $Path) {
    Write-Host "S+ 0.1 REPL. Type :quit to exit."
    while ($true) {
        $line = Read-Host "s+"
        if ($line -eq ":quit") { break }
        try { Invoke-SPlus "$line;" -Output { param($outLine) Write-Host $outLine } }
        catch { Write-Host $_.Exception.Message -ForegroundColor Red }
    }
    exit 0
}

$ResolvedPath = $Path
if (-not (Test-Path -LiteralPath $ResolvedPath)) {
    $ExamplePath = Join-Path $PSScriptRoot (Join-Path "examples" $Path)
    if (Test-Path -LiteralPath $ExamplePath) {
        $ResolvedPath = $ExamplePath
    }
}

if (-not (Test-Path -LiteralPath $ResolvedPath)) {
    Write-Error "File not found: $Path"
    exit 1
}

$source = Get-Content -LiteralPath $ResolvedPath -Raw
$BaseDir = Split-Path -Parent (Resolve-Path -LiteralPath $ResolvedPath)
try {
    if ($Tokens) {
        ConvertTo-SPlusTokens $source | Format-Table Type, Lexeme, Literal, Line
    } else {
        Invoke-SPlus $source -BaseDir $BaseDir -Output { param($outLine) Write-Host $outLine }
    }
} catch {
    Write-Error $_.Exception.Message
    exit 1
}
