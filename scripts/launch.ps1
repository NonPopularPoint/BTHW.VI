# Windows PowerShell 5.1. The CMD front end supplies the installation paths
# and shared policy. Menu input is never evaluated or passed to cmd.exe.
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\settings-session.ps1"

function Read-Choice([string]$Title, [string[]]$Choices, [int]$Default = 1) {
    $labels = for ($i = 0; $i -lt $Choices.Length; $i++) { "$($i+1) $($Choices[$i])" }
    while ($true) {
        [Console]::Write("$Title - $($labels -join ', ') [$Default]: ")
        $answer = [Console]::ReadLine()
        if ($null -eq $answer) { throw 'Input ended. Launch cancelled.' }
        $answer = $answer.Trim()
        if (!$answer) { return $Choices[$Default-1] }
        if ($answer -match '^[1-9][0-9]?$' -and [int]$answer -le $Choices.Length) {
            return $Choices[([int]$answer - 1)]
        }
        [Console]::WriteLine("Choose a number from 1 to $($Choices.Length).")
    }
}

function Read-Yes([string]$Title) {
    while ($true) {
        [Console]::Write("$Title Y/N [N]: ")
        $answer = [Console]::ReadLine()
        if ($null -eq $answer) { throw 'Input ended. Launch cancelled.' }
        if ($answer.Trim() -in '', 'n', 'no') { return $false }
        if ($answer.Trim() -in 'y', 'yes') { return $true }
        [Console]::WriteLine('Enter Y or N.')
    }
}

# Only options with no runtime environment equivalent belong in this block.
$iniSettings = [ordered]@{
    motion_blur = 'off'; neural_rendering = 'off'; frame_warp = 'off'; sync_interval = '1'
    bvh_quality = 'low'; rt_directional_shadows = 'low'; rt_local_shadows = 'low'
    rt_dynamic_shadows = 'off'; texture_streaming_quality = 'medium'; max_tex_upgrades_per_frame = '20'
    vehicle_max_texture_quality = 'ultra'; ped_max_texture_quality = 'ultra'; weapon_max_texture_quality = 'high'
    mirror_quality = 'low'; particle_quality = 'low'; shadow_particle_shadows = 'off'
    subsurface_scatter_quality = 'low'; directional_shadow_quality = 'low'
    global_illumination_quality = 'medium'; shadow_soft_shadows = 'medium'
    volumetrics_quality = 'high'; water_quality = 'high'; vrs_enabled = 'on'; ssro_sample_count = '1'; lod_scale = '0.5'
}

function Read-Graphics {
    Write-Host 'BTHW.VI v1.0.44 Optimized - Custom. Enter keeps the test settings.'
    $up = Read-Choice 'Upscaler' 'DLSS','FSR','XeSS','Native DLAA'
    if ($up -eq 'Native DLAA') {
        $env:LARP_UPSCALER_SCALE = '1.0'
    } else {
        $env:LARP_UPSCALER = $up.ToLowerInvariant()
        $sizes = [ordered]@{'Performance 50%'='0.5'; 'Quality 67%'='0.6666666666666666'; 'Balanced 58%'='0.58'}
        $env:LARP_UPSCALER_SCALE = $sizes[(Read-Choice 'Render scale' @($sizes.Keys))]
    }
    if (Read-Yes 'FSR 2x frame generation? Can add ghosting and VRAM use; does not raise base FPS.') {
        $env:FG = 'fsr2x'
    }
    Write-Host 'Full textures can exceed the 6 GB card budget and cause pauses.'
    $env:LARP_TEXTURE_DETAIL = Read-Choice 'Textures' 'full','1 level down','2 levels down' 2
    $env:LARP_DRAW_SCALE = Read-Choice 'Draw distance' '40%','50%','60%','80%','100%','125%','150%' 3
    $density = '0%','25%','40%','50%','65%','75%','85%','100%','125%','150%'
    $env:LARP_CROWD_DENSITY = Read-Choice 'Crowds' $density 5
    $env:LARP_TRAFFIC_DENSITY = Read-Choice 'Traffic' $density 4
    $iniSettings.motion_blur = Read-Choice 'Motion blur' 'off','on'
    $env:LARP_FRAME_RATE = Read-Choice 'Base frame cap' '30','40','60' 3
    $env:LARP_SHARPENING = Read-Choice 'Sharpening' 'off','0.1','0.2','0.3','0.4','0.5','0.7','1' 4
    $env:LARP_REFLEX = Read-Choice 'NVIDIA Reflex' 'off','on','boost' 3
    if (Read-Yes 'Change texture streaming, shadows, lighting, water or other advanced settings?') {
        Write-Host 'These title quality controls are experimental. Their visible effect can vary.'
        $levels = 'low','medium','high','ultra'
        $iniSettings.texture_streaming_quality = Read-Choice 'Texture streaming' $levels 2
        $iniSettings.max_tex_upgrades_per_frame = Read-Choice 'Texture upgrades per frame' '1','2','5','10','20','40' 5
        $iniSettings.vehicle_max_texture_quality = Read-Choice 'Vehicle texture limit' $levels 4
        $iniSettings.ped_max_texture_quality = Read-Choice 'People texture limit' $levels 4
        $iniSettings.weapon_max_texture_quality = Read-Choice 'Weapon texture limit' $levels 3
        $iniSettings.lod_scale = Read-Choice 'Object detail distance' '0.25','0.5','0.75','1','1.5','2' 2
        $iniSettings.directional_shadow_quality = Read-Choice 'Sun shadows' $levels
        $iniSettings.shadow_soft_shadows = Read-Choice 'Soft shadows' $levels 2
        $iniSettings.global_illumination_quality = Read-Choice 'Global illumination' $levels 2
        $iniSettings.mirror_quality = Read-Choice 'Mirrors' $levels
        $iniSettings.particle_quality = Read-Choice 'Particles' $levels
        $iniSettings.volumetrics_quality = Read-Choice 'Volumetrics' $levels 3
        $iniSettings.water_quality = Read-Choice 'Water' $levels 3
    }
    if (Read-Yes 'Change screen effects? Changing effects may require shader recompilation.') {
        $env:LARP_DEPTH_OF_FIELD = Read-Choice 'Depth of field' 'off','on'
        $env:LARP_VIGNETTE = Read-Choice 'Vignette' 'off','on'
        $env:LARP_AIM_VIGNETTE = Read-Choice 'Aim vignette' 'off','on'
        $env:LARP_DARK_EDGES = Read-Choice 'Dark edges' 'off','on'
        $env:LARP_HEAT_HAZE = Read-Choice 'Heat haze' 'off','on'
    }
    Write-Host ''
}

$scales = @{performance='0.5'; quality='0.6666666666666666'; native='1.0'; prepare='0.5'}
if (!$env:MODE -or !$env:LARP_DATA_DIR -or !$env:GAME) { throw 'Start with a BTHW.VI CMD file.' }
$mode = $env:MODE.ToLowerInvariant()
if ($scales.ContainsKey($mode)) {
    $env:LARP_UPSCALER_SCALE = $scales[$mode]
    $env:FG = 'off'
} elseif ($mode -eq 'custom') {
    if (!$env:FG -and !$env:UPS -and !$env:SCALE) {
        $env:FG = 'off'
        Read-Graphics
    } else {
        if (!$env:FG) { $env:FG = 'off' }
        if (!$env:UPS) { $env:UPS = 'dlss' }
        if ($env:UPS -in 'native','dlaa' -and $env:SCALE -eq '1.0') { $env:UPS = 'dlss' }
        if ($env:FG -notin 'off','fsr2x' -or $env:UPS -notin 'dlss','fsr','xess','off' -or
            $env:SCALE -notin '0.5','0.58','0.6666666666666666','1.0' -or
            ($env:UPS -eq 'off' -and $env:FG -ne 'off')) {
            Write-Host 'Invalid Custom arguments. Use run-custom.cmd to choose supported options.'
            exit 2
        }
        $env:FG = $env:FG.ToLowerInvariant()
        $env:LARP_UPSCALER = $env:UPS.ToLowerInvariant()
        $env:LARP_UPSCALER_SCALE = $env:SCALE
    }
} else { Write-Host 'Unknown mode. Use performance, quality, native, custom or prepare.'; exit 2 }

$up = $env:LARP_UPSCALER
$scale = $env:LARP_UPSCALER_SCALE
if ($up -eq 'dlss') { $env:LARP_DLSS_PRESET = 'K' }
if ($env:FG -eq 'fsr2x') {
    $env:LARP_FRAME_GENERATOR = 'fsr'
    $env:LARP_FRAME_GENERATION = '2x'
}
$required = switch ($up) {
    'dlss' { 'dlss\nvngx_dlss.dll' }
    'xess' { 'xess\libxess.dll' }
    'fsr'  { 'fsr\amd_fidelityfx_loader_dx12.dll'; 'fsr\amd_fidelityfx_upscaler_dx12.dll' }
}
if ($env:FG -eq 'fsr2x') { $required = @($required) + 'fsr\amd_fidelityfx_loader_dx12.dll','fsr\amd_fidelityfx_framegeneration_dx12.dll' }
foreach ($file in $required) {
    if (!(Test-Path -LiteralPath $file -PathType Leaf)) { Write-Host "Missing $file. Check scripts\get-runtimes.ps1."; exit 3 }
}
if ($env:BTHW_PRINT_ONLY) {
    "MODE=$mode FG=$env:FG UPSCALER=$up SCALE=$scale"
    "GAME=$env:GAME"
    if ($mode -eq 'prepare') { 'ACTION=prepare-shaders --prepare-mode full' }
    else { foreach ($entry in $iniSettings.GetEnumerator()) { "INI.$($entry.Key)=$($entry.Value)" } }
    $vars = [Environment]::GetEnvironmentVariables()
    foreach ($k in ($vars.Keys -like 'LARP_*' | Sort-Object)) { "$k=$($vars[$k])" }
    exit 0
}

if (Test-RuntimeOpen) { Write-Host 'Close the running vodka.exe first.'; exit 4 }
if ([IO.Path]::GetFileName($env:GAME) -ne 'game_scarlett_master.exe' -or
    [IO.File]::ReadAllText((Join-Path $env:GAME_DIR 'MicrosoftGame.config')) -notmatch '<TitleId>\s*7952987A\s*</TitleId>') {
    throw 'Expected the installed game and its matching MicrosoftGame.config. Check set-game.cmd.'
}
$logs = Join-Path $env:PROFILE 'logs'
$lockFile = Join-Path $env:PROFILE 'launch.lock'
foreach ($p in $env:PROFILE, $logs, $lockFile) { Assert-LocalPath $p }
[void][IO.Directory]::CreateDirectory($logs)
try { $lock = [IO.File]::Open($lockFile, 'OpenOrCreate', 'ReadWrite', 'None') }
catch [IO.IOException] { Write-Host 'Profile is busy. Close the previous launcher first.'; exit 4 }
try {
    if (Test-RuntimeOpen) { Write-Host 'Close the running vodka.exe first.'; exit 4 }
    $env:LOG = Join-Path $logs "bthw-$mode-$env:FG-$(Get-Date -Format 'yyyyMMdd-HHmmss-fffffff').log"
    if (Test-Path -LiteralPath $env:LOG) { throw 'Log already exists.' }
    Write-Host "BTHW.VI 1.0.44 | $mode | $up $scale | frame generation $env:FG | Delta $env:LARP_C6_DELTA"
    Write-Host "Cache: $env:LARP_CACHE_DIR"
    Write-Host "Log: $env:LOG"
    # Use native redirection to keep raw runtime output and stream order.
    $cmd = "$env:SystemRoot\System32\cmd.exe"
    if ($mode -eq 'prepare') {
        $env:BTHW_NO_DRIVER_WRITES = '1'
        Write-Host 'Preparing shaders offline. Linked game pipelines are built separately on startup.'
        & $cmd /d /v:off /c '.\vodka.exe prepare-shaders "%GAME_DIR%" --prepare-mode full > "%LOG%" 2>&1'
        $rc = $LASTEXITCODE
        $summary = [IO.File]::ReadLines($env:LOG) -match '^(timing |prepared |Shader preparation:)'
        $summary | ForEach-Object { Write-Host $_ }
        if ($rc -ne 0) { exit $rc }
        $done = @($summary -match '^prepared +[1-9]\d*/[1-9]\d* shaders \(\d+ cached, \d+ newly translated, [1-9]\d* pipelines, \d+ skipped\)$')
        if ($done.Count -ne 1 -or ($summary -match '^Shader preparation:') -or !($summary -match '^timing .*mode=Full\b')) {
            Write-Host 'Preparation incomplete. See the log for details.'; exit 5
        }
        Write-Host 'Offline pass finished. Check the skipped count above, then use a normal launcher.'
        exit 0
    }
    Write-Host "Textures: $env:LARP_TEXTURE_DETAIL | draw $env:LARP_DRAW_SCALE | crowds $env:LARP_CROWD_DENSITY | traffic $env:LARP_TRAFFIC_DENSITY | blur $($iniSettings.motion_blur)"
    Write-Host 'Allow startup compilation to finish, including after Start. New states can still cause pauses.'
    if ($env:LARP_QUAD_VARIANT_WAIT -eq '0') {
        Write-Host 'New fade masks can briefly draw unmasked. BTHW_STRICT_QUADS=1 waits for exact masks instead.'
    }
    if ($scale -eq '1.0') { Write-Host 'Native can fall back to Quality if render pools are unavailable.' }
    if ($env:FG -eq 'fsr2x') { Write-Host 'F9: BASE FPS is rendered; Presented includes generated frames.' }
    $rc = Invoke-WithSettings $env:LARP_DATA_DIR $iniSettings {
        & $cmd /d /v:off /c '.\vodka.exe run "%GAME%" --execute --console series-s --stream-budget 2400 --profile rtx3050-6gb -- -skipToIIS > "%LOG%" 2>&1'
        return $LASTEXITCODE
    }
    Write-Host "Runtime exited with code $rc."
    exit $rc
} finally { $lock.Dispose() }
