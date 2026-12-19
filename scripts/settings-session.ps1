# This runtime reads the last valid occurrence of a key. F10 rewrites that
# line without its inline comment. Never replace the file with a template.
$iniBegin = '; --- BTHW.VI per-launch settings begin ---'
$iniEnd   = '; --- BTHW.VI per-launch settings end ---'
$utf8 = [Text.UTF8Encoding]::new($false, $true)

function Test-RuntimeOpen {
    return [Diagnostics.Process]::GetProcessesByName('vodka').Length -gt 0
}

function Read-IniText($Path) {
    # Decode raw bytes so the BOM, mixed newlines and final newline round trip.
    $text = $utf8.GetString([IO.File]::ReadAllBytes($Path))
    if ($text.Contains([char]0)) { throw 'settings.ini contains NUL bytes. Expected UTF-8.' }
    return $text
}

function Add-SessionBlock([string]$Text, $Values) {
    $nl = if ($Text.Contains("`r`n")) { "`r`n" } else { "`n" }
    $entries = foreach ($pair in $Values.GetEnumerator()) {
        $line = "$($pair.Key) = $($pair.Value)"
        "$line ; BTHW.VI: $line"
    }
    return $Text + $nl + $iniBegin + $nl + ($entries -join $nl) + $nl + $iniEnd + $nl
}

function Remove-SessionBlock([string]$Text) {
    if (!$Text.Contains($iniBegin) -and !$Text.Contains($iniEnd)) { return $Text }
    $pattern = '(?s)(\r?\n)' + [regex]::Escape($iniBegin) + '\r?\n(.*?)' + [regex]::Escape($iniEnd) + '(?:\r?\n|\z)'
    $blocks = [regex]::Matches($Text, $pattern)
    if ($blocks.Count -ne 1 -or $Text.IndexOf($iniBegin) -ne $Text.LastIndexOf($iniBegin) -or
        $Text.IndexOf($iniEnd) -ne $Text.LastIndexOf($iniEnd)) {
        throw 'Incomplete BTHW settings markers. Check settings.ini and profile\settings-backups.'
    }
    $block = $blocks[0]
    # Keep F10 additions, changed values, and hand edits. Only matching tagged
    # lines are disposable. This also recovers an interrupted previous session.
    $edits = $block.Groups[2].Value -creplace '(?m)^([a-z_0-9]+ = [a-z0-9.]+) ; BTHW\.VI: \1\r?\n', ''
    if ($edits) { $edits = $block.Groups[1].Value + $edits }
    return $Text.Remove($block.Index, $block.Length).Insert($block.Index, $edits)
}

function Assert-LocalPath($Path) {
    if ((Test-Path -LiteralPath $Path) -and ([IO.File]::GetAttributes($Path) -band [IO.FileAttributes]::ReparsePoint)) {
        throw "Unexpected linked profile path: $Path"
    }
}

function Write-IniVersion($Path, $Previous, [string]$Next, $Backup) {
    $temp = "$Path.$([guid]::NewGuid().ToString('N')).new"
    $stream = [IO.File]::Open($temp, 'CreateNew', 'Write', 'None')
    try {
        $bytes = $utf8.GetBytes($Next)
        $stream.Write($bytes, 0, $bytes.Length)
        $stream.Flush($true)
    } finally { $stream.Dispose() }
    if ($null -eq $Previous) {
        [IO.File]::Move($temp, $Path)
        return
    }
    Assert-LocalPath $Path
    if (![string]::Equals((Read-IniText $Path), $Previous, [StringComparison]::Ordinal)) {
        throw "settings.ini changed while saving. Left it in place. Staged copy: $temp"
    }
    [IO.File]::Replace($temp, $Path, $Backup)
    if (![string]::Equals((Read-IniText $Backup), $Previous, [StringComparison]::Ordinal)) {
        throw "Concurrent settings.ini edit detected. Recover the other version from $Backup"
    }
}

function Invoke-WithSettings($Data, $Values, [scriptblock]$Run) {
    $dir = Join-Path $Data '7952987A'
    $ini = Join-Path $dir 'settings.ini'
    $backups = Join-Path (Split-Path $Data) 'settings-backups'
    foreach ($p in $Data, $dir, $ini, $backups) { Assert-LocalPath $p }
    [void][IO.Directory]::CreateDirectory($dir)
    [void][IO.Directory]::CreateDirectory($backups)
    $id = Join-Path $backups (Get-Date -Format 'yyyyMMdd-HHmmss-fffffff')
    $before = if ([IO.File]::Exists($ini)) { Read-IniText $ini }
    $clean = Remove-SessionBlock $before
    $session = Add-SessionBlock $clean $Values
    Write-IniVersion $ini $before $session "$id.before.ini"
    try {
        & $Run
    } finally {
        # The title can relaunch itself. Leave the block in place for the next
        # launcher to recover if the runtime is still using this profile.
        if (Test-RuntimeOpen) {
            Write-Warning 'Runtime still open. Session settings will be recovered next launch.'
        } else {
            Assert-LocalPath $ini
            $current = Read-IniText $ini
            $restored = Remove-SessionBlock $current
            if ($null -eq $before -and $current -ceq $session) {
                [IO.File]::Move($ini, "$id.session.ini")
            } elseif ($current -cne $restored) {
                Write-IniVersion $ini $current $restored "$id.session.ini"
            }
        }
    }
}
