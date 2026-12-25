param(
    [string[]]$WorkshopRoots = @(),
    [string]$OutFile = (Join-Path $PSScriptRoot 'workshop_installed.txt')
)

$appId = '3339810'
$candidates = New-Object System.Collections.Generic.List[string]

if ($WorkshopRoots.Count -gt 0) {
    foreach ($root in $WorkshopRoots) {
        if ($root) { $candidates.Add($root) }
    }
} else {
    $steamPaths = New-Object System.Collections.Generic.List[string]
    foreach ($reg in @('HKCU:\Software\Valve\Steam', 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam', 'HKLM:\SOFTWARE\Valve\Steam')) {
        try {
            $props = Get-ItemProperty -Path $reg -ErrorAction Stop
            foreach ($name in @('SteamPath', 'InstallPath')) {
                $value = $props.$name
                if ($value) { $steamPaths.Add([string]$value) }
            }
        } catch {}
    }
    foreach ($drive in [System.IO.DriveInfo]::GetDrives()) {
        if ($drive.DriveType.ToString() -notin @('Fixed', 'Removable', 'Network')) { continue }
        $root = $drive.Name
        foreach ($rel in @(
            'Program Files (x86)\Steam',
            'Program Files\Steam',
            'Steam',
            'SteamLibrary',
            'Games\Steam',
            'Games\SteamLibrary',
            'Steam\SteamLibrary'
        )) {
            $steamPaths.Add((Join-Path $root $rel))
        }
    }
    $seenSteam = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($steamPath in $steamPaths) {
        if (-not $steamPath) { continue }
        $clean = $steamPath.Trim().TrimEnd('\')
        if (-not $seenSteam.Add($clean)) { continue }
        $candidates.Add((Join-Path $clean "steamapps\workshop\content\$appId"))
        $libraryVdf = Join-Path $clean 'steamapps\libraryfolders.vdf'
        if (Test-Path -LiteralPath $libraryVdf) {
            try {
                $text = Get-Content -LiteralPath $libraryVdf -Raw -Encoding UTF8 -ErrorAction Stop
                foreach ($m in [regex]::Matches($text, '"path"\s+"([^"]+)"', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)) {
                    $lib = $m.Groups[1].Value -replace '\\\\', '\'
                    if ($lib) { $candidates.Add((Join-Path $lib "steamapps\workshop\content\$appId")) }
                }
            } catch {}
        }
    }
}

$seenRoots = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
$roots = New-Object System.Collections.Generic.List[string]
foreach ($candidate in $candidates) {
    if (-not $candidate) { continue }
    try { $full = [System.IO.Path]::GetFullPath($candidate) } catch { continue }
    if ($seenRoots.Add($full) -and (Test-Path -LiteralPath $full -PathType Container)) { $roots.Add($full) }
}
if ($roots.Count -eq 0) {
    Write-Error "No Steam workshop folder for app $appId was found. Searched: $($candidates -join '; ')"
    exit 1
}

$byId = @{}
foreach ($root in $roots) {
    foreach ($dir in Get-ChildItem -LiteralPath $root -Directory) {
        if ($dir.Name -notmatch '^\d+$') { continue }
        $id = $dir.Name
        $title = ''
        $map = Get-ChildItem -LiteralPath $dir.FullName -Filter '*.ballmap' -File | Select-Object -First 1
        if ($map) {
            $fallback = [System.IO.Path]::GetFileNameWithoutExtension($map.Name) -replace '^Map_LevelEditorMain&', ''
            try {
                $fs = [System.IO.File]::Open($map.FullName, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
                $sr = New-Object System.IO.StreamReader($fs, [System.Text.Encoding]::UTF8)
                $buf = New-Object char[] 8192
                $n = $sr.ReadBlock($buf, 0, $buf.Length)
                $sr.Close()
                $head = -join $buf[0..($n - 1)]
                if ($head -match '"title"\s*:\s*"((?:[^"\\]|\\.)*)"') {
                    try { $title = [System.Text.RegularExpressions.Regex]::Unescape($matches[1]) }
                    catch { $title = $matches[1] }
                }
            } catch {
                $title = ''
            }
            if (-not $title -or $title.Trim() -eq '' -or $title.Trim() -ieq 'Title') { $title = $fallback }
        }
        if (-not $title) { $title = 'Workshop ' + $id }
        $title = $title -replace '[\t\r\n]+', ' '
        if (-not $byId.ContainsKey($id)) {
            $byId[$id] = [pscustomobject]@{ Id = $id; Title = $title; Root = $root }
        }
    }
}

$rows = $byId.Values
$sorted = $rows | Sort-Object -Property @{ Expression = { $_.Title.ToLowerInvariant() } }, @{ Expression = { $_.Id } }
$lines = New-Object System.Collections.Generic.List[string]
foreach ($row in $sorted) { $lines.Add("$($row.Id)`t$($row.Title)") }
[System.IO.File]::WriteAllLines($OutFile, $lines, (New-Object System.Text.UTF8Encoding($false)))
Write-Output "Searched: $($roots -join '; ')"
Write-Output "Wrote $($lines.Count) workshop maps to $OutFile"
