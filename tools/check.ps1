$ErrorActionPreference = "Stop"

if (-not $env:GODOT) {
    throw "Set GODOT to the path of the Godot 4.8 executable."
}

$Godot = $env:GODOT
if ($Godot -match '[\\/]' -and -not [System.IO.Path]::IsPathRooted($Godot)) {
    $Godot = [System.IO.Path]::GetFullPath((Join-Path (Get-Location) $Godot))
}
$Project = Split-Path -Parent $PSScriptRoot

function Invoke-GodotCheck {
    param([string]$Title, [string[]]$GodotArgs)

    # Capture native stderr even when Godot returns exit code zero.
    $ErrorActionPreference = "Continue"
    $Output = & $Godot --headless --path $Project @GodotArgs 2>&1
    $Status = $LASTEXITCODE
    if ($Status -ne 0 -or ($Output -match 'SCRIPT ERROR|Parse Error|ERROR:|WARNING:')) {
        $Output | ForEach-Object { Write-Host $_ }
        throw "$Title failed."
    }
    if ($Title -ne "Headless import") {
        $Output | ForEach-Object { Write-Host $_ }
    }
}

Push-Location $Project
try {
    $Scripts = @(Get-ChildItem -Path src, tests, tools -Filter *.gd -File -Recurse)
    foreach ($Script in $Scripts) {
        if (Select-String -Path $Script.FullName -SimpleMatch '"""' -Quiet) {
            throw "$($Script.FullName): Python-style docstring in GDScript."
        }
    }
    Invoke-GodotCheck "Headless import" @("--editor", "--import", "--lsp-port", "0", "--dap-port", "0")
    Write-Host "Headless import passed."
    Write-Host "Docstring check passed."
    Invoke-GodotCheck "Parse check" @("--script", "res://tools/parse_scripts.gd")
    Invoke-GodotCheck "Data validation" @("--script", "res://tools/validate_data.gd")
    Invoke-GodotCheck "Unit tests" @("--script", "res://tests/run_tests.gd")
    Write-Host "All checks passed."
}
finally {
    Pop-Location
}
