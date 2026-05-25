Set-StrictMode -Version 2.0

function New-SPlusError($Message) {
    throw [System.Exception]::new("S+ error: $Message")
}

function New-Token($Type, $Lexeme, $Literal, $Line) {
    [pscustomobject]@{ Type = $Type; Lexeme = $Lexeme; Literal = $Literal; Line = $Line }
}

function ConvertTo-SPlusTokens {
    param([string]$Source)
    $tokens = New-Object System.Collections.ArrayList
    $keywords = @{
        "let"="LET"; "fn"="FN"; "return"="RETURN"; "if"="IF"; "else"="ELSE";
        "while"="WHILE"; "true"="TRUE"; "false"="FALSE"; "nil"="NIL";
        "and"="AND"; "or"="OR"; "import"="IMPORT"
    }
    $i = 0; $line = 1
    $single = @{
        "("="LEFT_PAREN"; ")"="RIGHT_PAREN"; "{"="LEFT_BRACE"; "}"="RIGHT_BRACE";
        "["="LEFT_BRACKET"; "]"="RIGHT_BRACKET"; ","="COMMA"; "."="DOT";
        "-"="MINUS"; "+"="PLUS"; ";"="SEMICOLON"; "*"="STAR"; ":"="COLON"
    }
    while ($i -lt $Source.Length) {
        $c = [string]$Source[$i]
        if ($c -eq " " -or $c -eq "`r" -or $c -eq "`t") { $i++; continue }
        if ($c -eq "`n") { $line++; $i++; continue }
        if ($single.ContainsKey($c)) { [void]$tokens.Add((New-Token $single[$c] $c $null $line)); $i++; continue }
        if ($c -eq "/") {
            if ($i + 1 -lt $Source.Length -and [string]$Source[$i + 1] -eq "/") {
                while ($i -lt $Source.Length -and [string]$Source[$i] -ne "`n") { $i++ }
            } else {
                [void]$tokens.Add((New-Token "SLASH" "/" $null $line)); $i++
            }
            continue
        }
        if ($c -eq "!") {
            if ($i + 1 -lt $Source.Length -and [string]$Source[$i + 1] -eq "=") { [void]$tokens.Add((New-Token "BANG_EQUAL" "!=" $null $line)); $i += 2 }
            else { [void]$tokens.Add((New-Token "BANG" "!" $null $line)); $i++ }
            continue
        }
        if ($c -eq "=") {
            if ($i + 1 -lt $Source.Length -and [string]$Source[$i + 1] -eq "=") { [void]$tokens.Add((New-Token "EQUAL_EQUAL" "==" $null $line)); $i += 2 }
            else { [void]$tokens.Add((New-Token "EQUAL" "=" $null $line)); $i++ }
            continue
        }
        if ($c -eq "<") {
            if ($i + 1 -lt $Source.Length -and [string]$Source[$i + 1] -eq "=") { [void]$tokens.Add((New-Token "LESS_EQUAL" "<=" $null $line)); $i += 2 }
            else { [void]$tokens.Add((New-Token "LESS" "<" $null $line)); $i++ }
            continue
        }
        if ($c -eq ">") {
            if ($i + 1 -lt $Source.Length -and [string]$Source[$i + 1] -eq "=") { [void]$tokens.Add((New-Token "GREATER_EQUAL" ">=" $null $line)); $i += 2 }
            else { [void]$tokens.Add((New-Token "GREATER" ">" $null $line)); $i++ }
            continue
        }
        if ($c -eq '"') {
            $startLine = $line; $i++; $value = ""
            while ($i -lt $Source.Length -and [string]$Source[$i] -ne '"') {
                if ([string]$Source[$i] -eq "`n") { $line++ }
                if ([string]$Source[$i] -eq "\" -and $i + 1 -lt $Source.Length) {
                    $i++
                    switch ([string]$Source[$i]) {
                        "n" { $value += "`n" }
                        "t" { $value += "`t" }
                        '"' { $value += '"' }
                        default { $value += [string]$Source[$i] }
                    }
                } else { $value += [string]$Source[$i] }
                $i++
            }
            if ($i -ge $Source.Length) { New-SPlusError "Unterminated string at line $startLine." }
            $i++
            [void]$tokens.Add((New-Token "STRING" $value $value $startLine))
            continue
        }
        switch -Exact ($c) {
            " " { $i++; continue }
            "`r" { $i++; continue }
            "`t" { $i++; continue }
            "`n" { $line++; $i++; continue }
            "(" { [void]$tokens.Add((New-Token "LEFT_PAREN" "(" $null $line)); $i++; continue }
            ")" { [void]$tokens.Add((New-Token "RIGHT_PAREN" ")" $null $line)); $i++; continue }
            "{" { [void]$tokens.Add((New-Token "LEFT_BRACE" "{" $null $line)); $i++; continue }
            "}" { [void]$tokens.Add((New-Token "RIGHT_BRACE" "}" $null $line)); $i++; continue }
            "[" { [void]$tokens.Add((New-Token "LEFT_BRACKET" "[" $null $line)); $i++; continue }
            "]" { [void]$tokens.Add((New-Token "RIGHT_BRACKET" "]" $null $line)); $i++; continue }
            "," { [void]$tokens.Add((New-Token "COMMA" "," $null $line)); $i++; continue }
            "." { [void]$tokens.Add((New-Token "DOT" "." $null $line)); $i++; continue }
            "-" { [void]$tokens.Add((New-Token "MINUS" "-" $null $line)); $i++; continue }
            "+" { [void]$tokens.Add((New-Token "PLUS" "+" $null $line)); $i++; continue }
            ";" { [void]$tokens.Add((New-Token "SEMICOLON" ";" $null $line)); $i++; continue }
            "*" { [void]$tokens.Add((New-Token "STAR" "*" $null $line)); $i++; continue }
            ":" { [void]$tokens.Add((New-Token "COLON" ":" $null $line)); $i++; continue }
            "!" {
                if ($i + 1 -lt $Source.Length -and $Source[$i + 1] -eq "=") { [void]$tokens.Add((New-Token "BANG_EQUAL" "!=" $null $line)); $i += 2 }
                else { [void]$tokens.Add((New-Token "BANG" "!" $null $line)); $i++ }
                continue
            }
            "=" {
                if ($i + 1 -lt $Source.Length -and $Source[$i + 1] -eq "=") { [void]$tokens.Add((New-Token "EQUAL_EQUAL" "==" $null $line)); $i += 2 }
                else { [void]$tokens.Add((New-Token "EQUAL" "=" $null $line)); $i++ }
                continue
            }
            "<" {
                if ($i + 1 -lt $Source.Length -and $Source[$i + 1] -eq "=") { [void]$tokens.Add((New-Token "LESS_EQUAL" "<=" $null $line)); $i += 2 }
                else { [void]$tokens.Add((New-Token "LESS" "<" $null $line)); $i++ }
                continue
            }
            ">" {
                if ($i + 1 -lt $Source.Length -and $Source[$i + 1] -eq "=") { [void]$tokens.Add((New-Token "GREATER_EQUAL" ">=" $null $line)); $i += 2 }
                else { [void]$tokens.Add((New-Token "GREATER" ">" $null $line)); $i++ }
                continue
            }
            "/" {
                if ($i + 1 -lt $Source.Length -and $Source[$i + 1] -eq "/") {
                    while ($i -lt $Source.Length -and $Source[$i] -ne "`n") { $i++ }
                } else {
                    [void]$tokens.Add((New-Token "SLASH" "/" $null $line)); $i++
                }
                continue
            }
            '"' {
                $startLine = $line; $i++; $value = ""
                while ($i -lt $Source.Length -and $Source[$i] -ne '"') {
                    if ($Source[$i] -eq "`n") { $line++ }
                    if ($Source[$i] -eq "\" -and $i + 1 -lt $Source.Length) {
                        $i++
                        switch ($Source[$i]) {
                            "n" { $value += "`n" }
                            "t" { $value += "`t" }
                            '"' { $value += '"' }
                            default { $value += [string]$Source[$i] }
                        }
                    } else { $value += [string]$Source[$i] }
                    $i++
                }
                if ($i -ge $Source.Length) { New-SPlusError "Unterminated string at line $startLine." }
                $i++
                [void]$tokens.Add((New-Token "STRING" $value $value $startLine))
                continue
            }
        }
        if ([char]::IsDigit($c)) {
            $start = $i
            while ($i -lt $Source.Length -and [char]::IsDigit($Source[$i])) { $i++ }
            if ($i -lt $Source.Length -and $Source[$i] -eq "." -and $i + 1 -lt $Source.Length -and [char]::IsDigit($Source[$i + 1])) {
                $i++
                while ($i -lt $Source.Length -and [char]::IsDigit($Source[$i])) { $i++ }
            }
            $text = $Source.Substring($start, $i - $start)
            [void]$tokens.Add((New-Token "NUMBER" $text ([double]$text) $line))
            continue
        }
        if ([char]::IsLetter($c) -or $c -eq "_") {
            $start = $i
            while ($i -lt $Source.Length -and ([char]::IsLetterOrDigit($Source[$i]) -or $Source[$i] -eq "_")) { $i++ }
            $text = $Source.Substring($start, $i - $start)
            $type = if ($keywords.ContainsKey($text)) { $keywords[$text] } else { "IDENTIFIER" }
            [void]$tokens.Add((New-Token $type $text $null $line))
            continue
        }
        New-SPlusError "Unexpected character '$c' at line $line."
    }
    [void]$tokens.Add((New-Token "EOF" "" $null $line))
    return @($tokens)
}

function New-Node($Kind, $Props) {
    $o = [ordered]@{ Kind = $Kind }
    foreach ($key in $Props.Keys) { $o[$key] = $Props[$key] }
    [pscustomobject]$o
}

function New-SPlusParser {
    param($Tokens)
    $script:p_tokens = $Tokens; $script:p_current = 0
}
function Peek { $script:p_tokens[$script:p_current] }
function Previous { $script:p_tokens[$script:p_current - 1] }
function IsAtEnd { (Peek).Type -eq "EOF" }
function Check($Type) { if (IsAtEnd) { return $false }; return (Peek).Type -eq $Type }
function Advance { if (-not (IsAtEnd)) { $script:p_current++ }; Previous }
function Match([string[]]$Types) { foreach ($t in $Types) { if (Check $t) { [void](Advance); return $true } }; return $false }
function Consume($Type, $Message) { if (Check $Type) { return Advance }; New-SPlusError "$Message at line $((Peek).Line)." }

function Parse-SPlus {
    param($Tokens)
    New-SPlusParser $Tokens
    $statements = New-Object System.Collections.ArrayList
    while (-not (IsAtEnd)) { [void]$statements.Add((Declaration)) }
    return @($statements)
}

function Declaration {
    if (Match @("IMPORT")) { return ImportDeclaration }
    if (Match @("FN")) { return FunctionDeclaration }
    if (Match @("LET")) { return LetDeclaration }
    return Statement
}
function ImportDeclaration {
    $path = Consume "STRING" "Expected string path after import"
    Consume "SEMICOLON" "Expected ';' after import" | Out-Null
    New-Node "Import" @{ Path=$path }
}
function FunctionDeclaration {
    $name = Consume "IDENTIFIER" "Expected function name"
    Consume "LEFT_PAREN" "Expected '(' after function name" | Out-Null
    $params = New-Object System.Collections.ArrayList
    if (-not (Check "RIGHT_PAREN")) {
        do { [void]$params.Add((Consume "IDENTIFIER" "Expected parameter name")) } while (Match @("COMMA"))
    }
    Consume "RIGHT_PAREN" "Expected ')' after parameters" | Out-Null
    Consume "LEFT_BRACE" "Expected '{' before function body" | Out-Null
    $body = Block
    New-Node "Function" @{ Name=$name; Params=@($params); Body=$body }
}
function LetDeclaration {
    $name = Consume "IDENTIFIER" "Expected variable name"
    $value = $null
    if (Match @("EQUAL")) { $value = Expression }
    Consume "SEMICOLON" "Expected ';' after variable declaration" | Out-Null
    New-Node "Let" @{ Name=$name; Value=$value }
}
function Statement {
    if (Match @("RETURN")) { return ReturnStatement }
    if (Match @("IF")) { return IfStatement }
    if (Match @("WHILE")) { return WhileStatement }
    if (Match @("LEFT_BRACE")) { return New-Node "Block" @{ Statements=(Block) } }
    return ExpressionStatement
}
function ReturnStatement {
    $keyword = Previous; $value = $null
    if (-not (Check "SEMICOLON")) { $value = Expression }
    Consume "SEMICOLON" "Expected ';' after return value" | Out-Null
    New-Node "Return" @{ Keyword=$keyword; Value=$value }
}
function IfStatement {
    Consume "LEFT_PAREN" "Expected '(' after if" | Out-Null
    $condition = Expression
    Consume "RIGHT_PAREN" "Expected ')' after if condition" | Out-Null
    $thenBranch = Statement
    $elseBranch = $null
    if (Match @("ELSE")) { $elseBranch = Statement }
    New-Node "If" @{ Condition=$condition; Then=$thenBranch; Else=$elseBranch }
}
function WhileStatement {
    Consume "LEFT_PAREN" "Expected '(' after while" | Out-Null
    $condition = Expression
    Consume "RIGHT_PAREN" "Expected ')' after condition" | Out-Null
    $body = Statement
    New-Node "While" @{ Condition=$condition; Body=$body }
}
function Block {
    $statements = New-Object System.Collections.ArrayList
    while ((-not (Check "RIGHT_BRACE")) -and (-not (IsAtEnd))) { [void]$statements.Add((Declaration)) }
    Consume "RIGHT_BRACE" "Expected '}' after block" | Out-Null
    @($statements)
}
function ExpressionStatement {
    $expr = Expression
    Consume "SEMICOLON" "Expected ';' after expression" | Out-Null
    New-Node "ExprStmt" @{ Expr=$expr }
}
function Expression { Assignment }
function Assignment {
    $expr = OrExpr
    if (Match @("EQUAL")) {
        $equals = Previous; $value = Assignment
        if ($expr.Kind -eq "Variable") { return New-Node "Assign" @{ Name=$expr.Name; Value=$value } }
        if ($expr.Kind -eq "Index") { return New-Node "SetIndex" @{ Object=$expr.Object; Index=$expr.Index; Value=$value } }
        New-SPlusError "Invalid assignment target at line $($equals.Line)."
    }
    $expr
}
function OrExpr {
    $expr = AndExpr
    while (Match @("OR")) { $expr = New-Node "Logical" @{ Left=$expr; Operator=(Previous); Right=(AndExpr) } }
    $expr
}
function AndExpr {
    $expr = Equality
    while (Match @("AND")) { $expr = New-Node "Logical" @{ Left=$expr; Operator=(Previous); Right=(Equality) } }
    $expr
}
function Equality {
    $expr = Comparison
    while (Match @("BANG_EQUAL","EQUAL_EQUAL")) { $expr = New-Node "Binary" @{ Left=$expr; Operator=(Previous); Right=(Comparison) } }
    $expr
}
function Comparison {
    $expr = Term
    while (Match @("GREATER","GREATER_EQUAL","LESS","LESS_EQUAL")) { $expr = New-Node "Binary" @{ Left=$expr; Operator=(Previous); Right=(Term) } }
    $expr
}
function Term {
    $expr = Factor
    while (Match @("MINUS","PLUS")) { $expr = New-Node "Binary" @{ Left=$expr; Operator=(Previous); Right=(Factor) } }
    $expr
}
function Factor {
    $expr = Unary
    while (Match @("SLASH","STAR")) { $expr = New-Node "Binary" @{ Left=$expr; Operator=(Previous); Right=(Unary) } }
    $expr
}
function Unary {
    if (Match @("BANG","MINUS")) { return New-Node "Unary" @{ Operator=(Previous); Right=(Unary) } }
    CallExpr
}
function CallExpr {
    $expr = Primary
    while ($true) {
        if (Match @("LEFT_PAREN")) {
            $args = New-Object System.Collections.ArrayList
            if (-not (Check "RIGHT_PAREN")) {
                do { [void]$args.Add((Expression)) } while (Match @("COMMA"))
            }
            $paren = Consume "RIGHT_PAREN" "Expected ')' after arguments"
            $expr = New-Node "Call" @{ Callee=$expr; Paren=$paren; Args=@($args) }
        } elseif (Match @("LEFT_BRACKET")) {
            $index = Expression
            Consume "RIGHT_BRACKET" "Expected ']' after index" | Out-Null
            $expr = New-Node "Index" @{ Object=$expr; Index=$index }
        } else { break }
    }
    $expr
}
function Primary {
    if (Match @("FALSE")) { return New-Node "Literal" @{ Value=$false } }
    if (Match @("TRUE")) { return New-Node "Literal" @{ Value=$true } }
    if (Match @("NIL")) { return New-Node "Literal" @{ Value=$null } }
    if (Match @("NUMBER","STRING")) { return New-Node "Literal" @{ Value=(Previous).Literal } }
    if (Match @("IDENTIFIER")) { return New-Node "Variable" @{ Name=(Previous) } }
    if (Match @("LEFT_PAREN")) { $expr = Expression; Consume "RIGHT_PAREN" "Expected ')' after expression" | Out-Null; return New-Node "Grouping" @{ Expr=$expr } }
    if (Match @("LEFT_BRACKET")) {
        $items = New-Object System.Collections.ArrayList
        if (-not (Check "RIGHT_BRACKET")) { do { [void]$items.Add((Expression)) } while (Match @("COMMA")) }
        Consume "RIGHT_BRACKET" "Expected ']' after array" | Out-Null
        return New-Node "Array" @{ Items=@($items) }
    }
    New-SPlusError "Expected expression at line $((Peek).Line)."
}

function New-Env($Parent = $null) { [pscustomobject]@{ Values=@{}; Parent=$Parent } }
function Env-Define($Env, $Name, $Value) { $Env.Values[$Name] = $Value }
function Env-Get($Env, $NameToken) {
    $name = $NameToken.Lexeme
    if ($Env.Values.ContainsKey($name)) { return ,$Env.Values[$name] }
    if ($null -ne $Env.Parent) { return Env-Get $Env.Parent $NameToken }
    New-SPlusError "Undefined variable '$name' at line $($NameToken.Line)."
}
function Env-Assign($Env, $NameToken, $Value) {
    $name = $NameToken.Lexeme
    if ($Env.Values.ContainsKey($name)) { $Env.Values[$name] = $Value; return }
    if ($null -ne $Env.Parent) { Env-Assign $Env.Parent $NameToken $Value; return }
    New-SPlusError "Undefined variable '$name' at line $($NameToken.Line)."
}

function Format-SPlusValue($Value) {
    if ($null -eq $Value) { return "nil" }
    if ($Value -is [bool]) { if ($Value) { return "true" } else { return "false" } }
    if ($Value -is [System.Collections.IList]) { return "[" + (($Value | ForEach-Object { Format-SPlusValue $_ }) -join ", ") + "]" }
    if ($Value -is [System.Collections.IDictionary]) {
        $parts = New-Object System.Collections.ArrayList
        foreach ($key in $Value.Keys) { [void]$parts.Add(([string]$key + ": " + (Format-SPlusValue $Value[$key]))) }
        return "{" + ($parts -join ", ") + "}"
    }
    if ($Value -is [double] -and $Value % 1 -eq 0) { return ([int64]$Value).ToString() }
    return [string]$Value
}
function IsTruthy($Value) { if ($null -eq $Value) { return $false }; if ($Value -is [bool]) { return $Value }; return $true }

function Resolve-SPlusPath($Path) {
    if ([System.IO.Path]::IsPathRooted($Path)) { return $Path }
    $fromBase = Join-Path $script:BaseDir $Path
    if (Test-Path -LiteralPath $fromBase) { return $fromBase }
    $fromExamples = Join-Path (Join-Path $script:RootDir "examples") $Path
    if (Test-Path -LiteralPath $fromExamples) { return $fromExamples }
    return $fromBase
}

function ConvertTo-SPlusHtml($Title, $Body) {
    $safeTitle = [System.Net.WebUtility]::HtmlEncode([string]$Title)
    return @"
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>$safeTitle</title>
  <style>
    body { margin: 0; min-height: 100vh; font-family: system-ui, sans-serif; background: #101418; color: #f5f7fb; display: grid; place-items: center; }
    main { width: min(760px, calc(100vw - 32px)); padding: 28px; border: 1px solid #34404d; background: #161d24; border-radius: 8px; box-shadow: 0 20px 60px rgba(0,0,0,.35); }
    h1 { margin: 0 0 14px; font-size: clamp(28px, 5vw, 48px); }
    p { line-height: 1.6; color: #d7dee8; }
    button { border: 0; border-radius: 6px; padding: 10px 14px; background: #3b82f6; color: white; font: inherit; cursor: pointer; }
  </style>
</head>
<body>
  <main>
    $Body
  </main>
</body>
</html>
"@
}

function New-Native($Name, $Arity, [scriptblock]$Body) {
    [pscustomobject]@{ Kind="native"; Name=$Name; Arity=$Arity; ToString={ "<native fn $Name>" } }
}
function New-SPlusFunction($Declaration, $Closure) {
    [pscustomobject]@{ Kind="function"; Declaration=$Declaration; Closure=$Closure }
}
function Call-SPlusFunction($Function, [object[]]$CallArguments) {
    if ($Function.Kind -eq "native") {
        switch ($Function.Name) {
            "print" { & $script:Output (Format-SPlusValue $CallArguments[0]); return $null }
            "input" { return (Read-Host (Format-SPlusValue $CallArguments[0])) }
            "len" { return [double]$CallArguments[0].Count }
            "str" { return (Format-SPlusValue $CallArguments[0]) }
            "num" { return [double]$CallArguments[0] }
            "type" {
                $v = $CallArguments[0]
                if ($null -eq $v) { return "nil" }
                if ($v -is [bool]) { return "bool" }
                if ($v -is [double] -or $v -is [int]) { return "number" }
                if ($v -is [string]) { return "string" }
                if ($v -is [System.Collections.IList]) { return "array" }
                if ($v -is [System.Collections.IDictionary]) { return "map" }
                if ($v.Kind -eq "function" -or $v.Kind -eq "native") { return "function" }
                return "object"
            }
            "map" { return @{} }
            "set" { $CallArguments[0][[string]$CallArguments[1]] = $CallArguments[2]; return $CallArguments[2] }
            "get" { if ($CallArguments[0].ContainsKey([string]$CallArguments[1])) { return $CallArguments[0][[string]$CallArguments[1]] }; return $null }
            "keys" { $a=New-Object System.Collections.ArrayList; foreach($key in $CallArguments[0].Keys){[void]$a.Add([string]$key)}; return ,$a }
            "push" { [void]$CallArguments[0].Add($CallArguments[1]); return ,$CallArguments[0] }
            "pop" { $a=$CallArguments[0]; if($a.Count -eq 0){ return $null }; $v=$a[$a.Count-1]; $a.RemoveAt($a.Count-1); return $v }
            "join" { return (($CallArguments[0] | ForEach-Object { Format-SPlusValue $_ }) -join [string]$CallArguments[1]) }
            "split" { $a=New-Object System.Collections.ArrayList; foreach($part in ([string]$CallArguments[0]).Split([string]$CallArguments[1])){[void]$a.Add($part)}; return ,$a }
            "lower" { return ([string]$CallArguments[0]).ToLowerInvariant() }
            "upper" { return ([string]$CallArguments[0]).ToUpperInvariant() }
            "contains" { return ([string]$CallArguments[0]).Contains([string]$CallArguments[1]) }
            "replace" { return ([string]$CallArguments[0]).Replace([string]$CallArguments[1], [string]$CallArguments[2]) }
            "range" { $a=New-Object System.Collections.ArrayList; for($i=[int]$CallArguments[0];$i -lt [int]$CallArguments[1];$i++){[void]$a.Add([double]$i)}; return ,$a }
            "clock" { return [double][DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds() / 1000.0 }
            "random" { return (Get-Random -Minimum 0.0 -Maximum 1.0) }
            "floor" { return [double][Math]::Floor([double]$CallArguments[0]) }
            "ceil" { return [double][Math]::Ceiling([double]$CallArguments[0]) }
            "round" { return [double][Math]::Round([double]$CallArguments[0]) }
            "sqrt" { return [double][Math]::Sqrt([double]$CallArguments[0]) }
            "pow" { return [double][Math]::Pow([double]$CallArguments[0], [double]$CallArguments[1]) }
            "cwd" { return (Get-Location).Path }
            "read" { return [System.IO.File]::ReadAllText((Resolve-SPlusPath ([string]$CallArguments[0]))) }
            "write" { [System.IO.File]::WriteAllText((Resolve-SPlusPath ([string]$CallArguments[0])), [string]$CallArguments[1]); return $null }
            "append" { [System.IO.File]::AppendAllText((Resolve-SPlusPath ([string]$CallArguments[0])), [string]$CallArguments[1]); return $null }
            "exists" { return (Test-Path -LiteralPath (Resolve-SPlusPath ([string]$CallArguments[0]))) }
            "mkdir" { [void][System.IO.Directory]::CreateDirectory((Resolve-SPlusPath ([string]$CallArguments[0]))); return $null }
            "ls" { $a=New-Object System.Collections.ArrayList; foreach($item in (Get-ChildItem -LiteralPath (Resolve-SPlusPath ([string]$CallArguments[0])))){[void]$a.Add($item.Name)}; return ,$a }
            "shell" {
                $commandText = [string]$CallArguments[0]
                $isWindowsHost = ($env:OS -like "*Windows*")
                if (Get-Variable -Name IsWindows -Scope Global -ErrorAction SilentlyContinue) { $isWindowsHost = $Global:IsWindows }
                if ($isWindowsHost) { return (& cmd /c $commandText 2>&1 | Out-String).TrimEnd() }
                return (& sh -c $commandText 2>&1 | Out-String).TrimEnd()
            }
            "gui" {
                $path = Resolve-SPlusPath ([string]$CallArguments[2])
                $html = ConvertTo-SPlusHtml $CallArguments[0] $CallArguments[1]
                [System.IO.File]::WriteAllText($path, $html)
                return $path
            }
            "open" {
                $target = Resolve-SPlusPath ([string]$CallArguments[0])
                $isWindowsHost = ($env:OS -like "*Windows*")
                $isMacHost = ($false)
                if (Get-Variable -Name IsWindows -Scope Global -ErrorAction SilentlyContinue) { $isWindowsHost = $Global:IsWindows }
                if (Get-Variable -Name IsMacOS -Scope Global -ErrorAction SilentlyContinue) { $isMacHost = $Global:IsMacOS }
                if ($isWindowsHost) { Start-Process $target }
                elseif ($isMacHost) { & open $target | Out-Null }
                else { & xdg-open $target | Out-Null }
                return $null
            }
        }
    }
    $env = New-Env $Function.Closure
    for ($i = 0; $i -lt $Function.Declaration.Params.Count; $i++) {
        Env-Define $env $Function.Declaration.Params[$i].Lexeme $CallArguments[$i]
    }
    try { Execute-Block $Function.Declaration.Body $env } catch {
        if ($_.Exception.Data.Contains("SPlusReturn")) { return $_.Exception.Data["SPlusReturn"] }
        throw
    }
    return $null
}

$script:Output = $null
$script:RootDir = Split-Path -Parent (Split-Path -Parent $PSCommandPath)
$script:BaseDir = (Get-Location).Path
function New-GlobalEnv {
    param([scriptblock]$Output)
    $script:Output = $Output
    $env = New-Env
    Env-Define $env "print" (New-Native "print" 1 {})
    Env-Define $env "input" (New-Native "input" 1 {})
    Env-Define $env "len" (New-Native "len" 1 {})
    Env-Define $env "str" (New-Native "str" 1 {})
    Env-Define $env "num" (New-Native "num" 1 {})
    Env-Define $env "type" (New-Native "type" 1 {})
    Env-Define $env "map" (New-Native "map" 0 {})
    Env-Define $env "set" (New-Native "set" 3 {})
    Env-Define $env "get" (New-Native "get" 2 {})
    Env-Define $env "keys" (New-Native "keys" 1 {})
    Env-Define $env "push" (New-Native "push" 2 {})
    Env-Define $env "pop" (New-Native "pop" 1 {})
    Env-Define $env "join" (New-Native "join" 2 {})
    Env-Define $env "split" (New-Native "split" 2 {})
    Env-Define $env "lower" (New-Native "lower" 1 {})
    Env-Define $env "upper" (New-Native "upper" 1 {})
    Env-Define $env "contains" (New-Native "contains" 2 {})
    Env-Define $env "replace" (New-Native "replace" 3 {})
    Env-Define $env "range" (New-Native "range" 2 {})
    Env-Define $env "clock" (New-Native "clock" 0 {})
    Env-Define $env "random" (New-Native "random" 0 {})
    Env-Define $env "floor" (New-Native "floor" 1 {})
    Env-Define $env "ceil" (New-Native "ceil" 1 {})
    Env-Define $env "round" (New-Native "round" 1 {})
    Env-Define $env "sqrt" (New-Native "sqrt" 1 {})
    Env-Define $env "pow" (New-Native "pow" 2 {})
    Env-Define $env "cwd" (New-Native "cwd" 0 {})
    Env-Define $env "read" (New-Native "read" 1 {})
    Env-Define $env "write" (New-Native "write" 2 {})
    Env-Define $env "append" (New-Native "append" 2 {})
    Env-Define $env "exists" (New-Native "exists" 1 {})
    Env-Define $env "mkdir" (New-Native "mkdir" 1 {})
    Env-Define $env "ls" (New-Native "ls" 1 {})
    Env-Define $env "shell" (New-Native "shell" 1 {})
    Env-Define $env "gui" (New-Native "gui" 3 {})
    Env-Define $env "open" (New-Native "open" 1 {})
    $env
}

function Execute-Block($Statements, $Env) {
    $previous = $script:Environment
    try {
        $script:Environment = $Env
        foreach ($stmt in $Statements) { Execute $stmt }
    } finally { $script:Environment = $previous }
}
function Execute($Stmt) {
    switch ($Stmt.Kind) {
        "Import" {
            $importPath = Resolve-SPlusPath $Stmt.Path.Literal
            if (-not (Test-Path -LiteralPath $importPath)) { New-SPlusError "Import not found: $($Stmt.Path.Literal)" }
            $previousBase = $script:BaseDir
            try {
                $script:BaseDir = Split-Path -Parent $importPath
                $source = [System.IO.File]::ReadAllText($importPath)
                $statements = Parse-SPlus (ConvertTo-SPlusTokens $source)
                foreach ($importedStmt in $statements) { Execute $importedStmt }
            } finally {
                $script:BaseDir = $previousBase
            }
        }
        "Let" { $value = $null; if ($null -ne $Stmt.Value) { $value = Evaluate $Stmt.Value }; Env-Define $script:Environment $Stmt.Name.Lexeme $value }
        "Function" { Env-Define $script:Environment $Stmt.Name.Lexeme (New-SPlusFunction $Stmt $script:Environment) }
        "ExprStmt" { [void](Evaluate $Stmt.Expr) }
        "Block" { Execute-Block $Stmt.Statements (New-Env $script:Environment) }
        "If" { if (IsTruthy (Evaluate $Stmt.Condition)) { Execute $Stmt.Then } elseif ($null -ne $Stmt.Else) { Execute $Stmt.Else } }
        "While" { while (IsTruthy (Evaluate $Stmt.Condition)) { Execute $Stmt.Body } }
        "Return" {
            $value = $null; if ($null -ne $Stmt.Value) { $value = Evaluate $Stmt.Value }
            $ex = [System.Exception]::new("return"); $ex.Data["SPlusReturn"] = $value; throw $ex
        }
    }
}
function Evaluate($Expr) {
    switch ($Expr.Kind) {
        "Literal" { return $Expr.Value }
        "Grouping" { return Evaluate $Expr.Expr }
        "Variable" { return Env-Get $script:Environment $Expr.Name }
        "Assign" { $value = Evaluate $Expr.Value; Env-Assign $script:Environment $Expr.Name $value; return $value }
        "Array" { $a=New-Object System.Collections.ArrayList; foreach($item in $Expr.Items){[void]$a.Add((Evaluate $item))}; return ,$a }
        "Index" {
            $obj = Evaluate $Expr.Object; $idx = [int](Evaluate $Expr.Index)
            if ($idx -lt 0 -or $idx -ge $obj.Count) { New-SPlusError "Index $idx out of bounds." }
            return $obj[$idx]
        }
        "SetIndex" {
            $obj = Evaluate $Expr.Object; $idx = [int](Evaluate $Expr.Index); $value = Evaluate $Expr.Value
            if ($idx -lt 0 -or $idx -ge $obj.Count) { New-SPlusError "Index $idx out of bounds." }
            $obj[$idx] = $value; return $value
        }
        "Unary" {
            $right = Evaluate $Expr.Right
            switch ($Expr.Operator.Type) { "MINUS" { return -[double]$right } "BANG" { return -not (IsTruthy $right) } }
        }
        "Logical" {
            $left = Evaluate $Expr.Left
            if ($Expr.Operator.Type -eq "OR") { if (IsTruthy $left) { return $left } }
            else { if (-not (IsTruthy $left)) { return $left } }
            return Evaluate $Expr.Right
        }
        "Binary" {
            $left = Evaluate $Expr.Left; $right = Evaluate $Expr.Right
            switch ($Expr.Operator.Type) {
                "PLUS" { if ($left -is [string] -or $right -is [string]) { return (Format-SPlusValue $left) + (Format-SPlusValue $right) }; return [double]$left + [double]$right }
                "MINUS" { return [double]$left - [double]$right }
                "STAR" { return [double]$left * [double]$right }
                "SLASH" { if ([double]$right -eq 0) { New-SPlusError "Division by zero." }; return [double]$left / [double]$right }
                "GREATER" { return [double]$left -gt [double]$right }
                "GREATER_EQUAL" { return [double]$left -ge [double]$right }
                "LESS" { return [double]$left -lt [double]$right }
                "LESS_EQUAL" { return [double]$left -le [double]$right }
                "EQUAL_EQUAL" { return $left -eq $right }
                "BANG_EQUAL" { return $left -ne $right }
            }
        }
        "Call" {
            $callee = Evaluate $Expr.Callee
            $callArgs = @(); foreach($argExpr in $Expr.Args){ $callArgs += ,(Evaluate $argExpr) }
            if ($null -eq $callee.Kind) { New-SPlusError "Can only call functions." }
            $arityProp = $callee.PSObject.Properties["Arity"]
            if ($null -ne $arityProp -and $callArgs.Count -ne $callee.Arity) { New-SPlusError "Expected $($callee.Arity) args but got $($callArgs.Count)." }
            if ($callee.Kind -eq "function" -and $callArgs.Count -ne $callee.Declaration.Params.Count) { New-SPlusError "Expected $($callee.Declaration.Params.Count) args but got $($callArgs.Count)." }
            return Call-SPlusFunction -Function $callee -CallArguments $callArgs
        }
    }
}

function Invoke-SPlus {
    param(
        [Parameter(Mandatory=$true)][string]$Source,
        [scriptblock]$Output = { param($line) Write-Output $line },
        [string]$BaseDir = (Get-Location).Path
    )
    $tokens = ConvertTo-SPlusTokens $Source
    $statements = Parse-SPlus $tokens
    $script:Environment = New-GlobalEnv $Output
    $script:BaseDir = $BaseDir
    foreach ($stmt in $statements) { Execute $stmt }
}

Export-ModuleMember -Function Invoke-SPlus, ConvertTo-SPlusTokens, Parse-SPlus
