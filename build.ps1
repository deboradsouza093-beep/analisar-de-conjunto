# Script de compilacao e testes para Windows (PowerShell)
# Uso: .\build.ps1 [build|test|run|clean|zip]
param([string]$Acao = "build")

$ErrorActionPreference = "Stop"
$cflags = @("-std=gnu11", "-Wall", "-Wextra", "-O2")
$modulos = @(
    "src/common.c", "src/utf8.c", "src/platform.c", "src/logger.c", "src/greek.c",
    "src/set.c", "src/venn.c", "src/import.c", "src/expr.c", "src/relation.c",
    "src/report.c", "src/export.c", "src/input.c", "src/menus.c"
)

$extBloqueadas = @(
    ".exe", ".dll", ".so", ".dylib", ".o", ".obj", ".a", ".lib",
    ".ps1", ".bat", ".cmd", ".vbs", ".js", ".sh", ".jar", ".msi", ".zip"
)

function Find-Gcc {
    $found = Get-Command gcc -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($found) { return $found.Source }

    $paths = @(
        "C:\msys64\ucrt64\bin\gcc.exe",
        "C:\msys64\mingw64\bin\gcc.exe",
        "C:\mingw64\bin\gcc.exe",
        "C:\MinGW\bin\gcc.exe"
    )
    if ($env:LOCALAPPDATA) {
        $paths += (Join-Path $env:LOCALAPPDATA "Programs\mingw64\bin\gcc.exe")
    }

    foreach ($p in $paths) {
        if (Test-Path -LiteralPath $p) {
            $dir = Split-Path -Parent $p
            if ($env:PATH -notlike "*$dir*") { $env:PATH = "$dir;$env:PATH" }
            return $p
        }
    }
    throw "GCC nao encontrado. Instale o MinGW/MSYS2 e adicione ao PATH."
}

function Run-Compile([string[]]$ArgsGcc, [string]$OutFile) {
    $gcc = Find-Gcc
    & $gcc @ArgsGcc
    if ($LASTEXITCODE -ne 0) {
        throw "Erro na compilacao (codigo $LASTEXITCODE)."
    }
    if (-not (Test-Path -LiteralPath $OutFile)) {
        throw "Arquivo '$OutFile' nao foi gerado."
    }
}

function Create-Package([string]$DestZip) {
    Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem

    $baseDir = (Get-Location).Path
    $folder = "Analisador-de-Conjuntos"
    $lista = New-Object System.Collections.Generic.List[object]

    foreach ($f in @("README.md", "LICENSE", "Makefile")) {
        $full = Join-Path $baseDir $f
        if (Test-Path -LiteralPath $full -PathType Leaf) {
            $lista.Add([pscustomobject]@{ Full = $full; Rel = $f })
        }
    }

    $regras = @(
        @{ Dir = "src";   Exts = @(".c", ".h") },
        @{ Dir = "tests"; Exts = @(".c", ".h") },
        @{ Dir = "docs";  Exts = @(".md", ".txt") }
    )

    foreach ($r in $regras) {
        $dPath = Join-Path $baseDir $r.Dir
        if (-not (Test-Path -LiteralPath $dPath -PathType Container)) { continue }
        Get-ChildItem -LiteralPath $dPath -File -Recurse | Sort-Object FullName | ForEach-Object {
            $ext = $_.Extension.ToLowerInvariant()
            if (($extBloqueadas -notcontains $ext) -and ($r.Exts -contains $ext)) {
                $rel = $_.FullName.Substring($baseDir.Length).TrimStart('\', '/').Replace('\', '/')
                $lista.Add([pscustomobject]@{ Full = $_.FullName; Rel = $rel })
            }
        }
    }

    if (Test-Path -LiteralPath $DestZip) { Remove-Item -LiteralPath $DestZip -Force }

    $zip = [System.IO.Compression.ZipFile]::Open($DestZip, [System.IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($item in $lista) {
            [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                $zip, $item.Full, "$folder/$($item.Rel)",
                [System.IO.Compression.CompressionLevel]::Optimal
            ) | Out-Null
        }
    } finally {
        $zip.Dispose()
    }

    Write-Host "Pacote criado: $DestZip ($($lista.Count) arquivos)"
}

$opt = $Acao.Trim().ToLowerInvariant()
Push-Location -LiteralPath $PSScriptRoot
try {
    switch ($opt) {
        "build" {
            Run-Compile ($cflags + $modulos + @("src/main.c", "-o", "conjuntos.exe", "-lm")) "conjuntos.exe"
            Write-Host "Compilado: conjuntos.exe"
        }
        "test" {
            Run-Compile ($cflags + @("-Isrc") + $modulos + @("tests/test_main.c", "-o", "tests/test_runner.exe", "-lm")) "tests/test_runner.exe"
            & .\tests\test_runner.exe
            exit $LASTEXITCODE
        }
        "run" {
            Run-Compile ($cflags + $modulos + @("src/main.c", "-o", "conjuntos.exe", "-lm")) "conjuntos.exe"
            & .\conjuntos.exe
        }
        "clean" {
            Remove-Item -ErrorAction SilentlyContinue conjuntos.exe, tests\test_runner.exe, src\*.o, tests\*.o, tests\out_test.*
            Write-Host "Arquivos temporarios removidos."
        }
        "zip" {
            Create-Package (Join-Path $PSScriptRoot "Analisador-de-Conjuntos.zip")
        }
        default {
            Write-Host "Uso: .\build.ps1 [build | test | run | clean | zip]"
        }
    }
} finally {
    Pop-Location
}
