param([switch]$Uninstall, [string]$Layer, [string]$Game, [string]$Folder, [string]$Vise, [ValidateSet('', 'yes', 'no')][string]$Row = '')
$ErrorActionPreference = 'Stop'
$modName = 'signal-jammer-phone-row'
$exe     = Join-Path $PSScriptRoot 'vicerpf.exe'
$names   = Join-Path $PSScriptRoot 'names.txt'
$modDir  = Join-Path (Split-Path $PSScriptRoot) 'phone-row'
# The phone file alone, for layers without the mod loader: vise-vfs finds the stock asset by the joaat of the file name.
# This name has the same joaat (0xBD432D0F) as phone/app_settings/screens/app_settings_main, so don't rename it.
$rowEntry = 'data/ui/ui_content.rpf/phone/app_settings/screens/app_settings_main.zmt'
$rowFile  = 'mods\stream\signal_jammer\signal_jammer_phone_1rmeih7.zmt'
$script  = Join-Path (Split-Path $PSScriptRoot) 'scripts\signal_jammer.luau'
$old     = @{ Version = '0.2.0';  File = Join-Path $PSScriptRoot 'vicerpf_mods.dll';     Hash = '6E7FDF778CFDF6BFDA37163CB4CFE75550572338E2643A6BA6164BF11C8A008F' }
# larp-more-better opens the archives itself, which older loaders don't follow.
$new     = @{ Version = '0.2.10'; File = Join-Path $PSScriptRoot 'lmb\vicerpf_mods.dll'; Hash = 'DABC568192277FB67C71FE68D9835CE3D312624F3EEFF28B7544F095DA2C2B97' }

# Exe: the mods folder is beside it. Home: the mods folder is in that variable's folder, else in %LOCALAPPDATA%\<Data>.
# Vfs: the phone entry goes through VISE's own vise-vfs.asi, without the mod loader.
$layers = @(
    @{ Id = 'vodka';            Name = 'VODKA';            Exe = 'vodka.exe';           Process = 'vodka*';           Loader = $old }
    @{ Id = 'vodka-continued';  Name = 'Vodka Continued';  Exe = 'vodka-continued.exe'; Process = 'vodka-continued*'; Loader = $old }
    @{ Id = 'larp';             Name = 'larp (LarpCity)';  Data = 'larp';               Process = 'larp*';            Loader = $old }
    @{ Id = 'larp-more-better'; Name = 'larp-more-better'; Exe = 'larp-launcher.exe';   Process = 'larp*';            Loader = $new }
    @{ Id = 'victory';          Name = 'VIctory';          Data = 'victory'; Home = 'VICTORY_HOME'; Process = 'victory*'; Loader = $old }
    @{ Id = 'darner';           Name = 'darner';           Data = 'darner';  Home = 'DARNER_HOME';  Process = 'darner*';  Loader = $old }
    @{ Id = 'suspect';          Name = 'Suspect Classic';  Exe = 'suspect-classic.exe'; Process = 'suspect*';        Vfs = $true }
)

function Get-Folder([string]$value, [string]$text, [string[]]$needs, [string]$sub) {
    $fixed = [bool]$value
    while ($true) {
        if (-not $value) { $value = Read-Host $text }
        $value = "$value".Trim().Trim('"').TrimEnd('\', '/')
        foreach ($dir in @($value, "$value\$sub")) {
            if (-not $value) { break }
            $missing = @($needs | Where-Object { -not (Test-Path -LiteralPath "$dir\$_" -PathType Leaf) })
            if ($missing.Count -eq 0) { return (Get-Item -LiteralPath $dir).FullName.TrimEnd('\') }
        }
        $msg = "Not found there / Dort nicht gefunden: $($needs -join ', ')"
        if ($fixed) { throw $msg }
        Write-Host $msg -ForegroundColor Yellow
        $value = ''
    }
}

# The script goes beside VISE, which sits next to the program that runs the game (sometimes in bin or native).
function Get-Vise([string]$value, [string]$near, [string]$name) {
    if (-not $value -and $near) {
        $hits = @(Get-ChildItem -LiteralPath $near -Filter 'vise_core.dll' -File -Recurse -Depth 2 -ErrorAction SilentlyContinue)
        if ($hits.Count -eq 1) { return $hits[0].DirectoryName }
    }
    if (-not $value) {
        Write-Host "`nVISE is needed: https://github.com/letilav0/VISE/releases / VISE wird gebraucht (Link)."
        Write-Host "Install it for $name first if you don't have it yet. / Falls es fehlt, zuerst fuer $name installieren."
    }
    Get-Folder $value 'Folder with vise_core.dll / Ordner mit vise_core.dll' @('vise_core.dll') 'bin'
}

# Builds the phone entry in a temporary folder and puts only the changed file beside VISE.
function Install-VfsRow([string]$game, [string]$vise) {
    if (-not (Test-Path -LiteralPath "$vise\plugins\vise-vfs.asi" -PathType Leaf)) {
        throw 'The phone entry needs plugins\vise-vfs.asi from VISE 1.2.2 or newer. F6 works. / Der Handy-Eintrag braucht plugins\vise-vfs.asi aus VISE ab 1.2.2. F6 geht.'
    }
    $work = Join-Path ([IO.Path]::GetTempPath()) ('signal-jammer-' + [guid]::NewGuid().ToString('N'))
    if ((New-Object IO.DriveInfo ([IO.Path]::GetPathRoot($work))).AvailableFreeSpace -lt 2GB) {
        throw 'At least 2 GB of free space needed for the temporary files. / Mindestens 2 GB freier Speicher fuer die temporaeren Dateien noetig.'
    }
    New-Item -ItemType Directory -Path $work | Out-Null
    try {
        Write-Host "`nBuilding from your own game files... / Wird aus deinen eigenen Spieldateien gebaut...`n"
        & $exe mod pack $game $modDir -o "$work\rpf" --names $names | Out-Host
        if ($LASTEXITCODE) { throw 'Building the phone entry failed, F6 works. It only fits game build 1.0.2.1. / Der Handy-Eintrag liess sich nicht bauen, F6 geht. Er passt nur zu Spielversion 1.0.2.1.' }
        & $exe extract "$work\rpf\data.rpf" -r -p '*app_settings_main*' -o "$work\out" --exe "$game\game_scarlett_master.exe" --names $names | Out-Host
        $built = @(Get-ChildItem -LiteralPath "$work\out" -Recurse -File -Filter (Split-Path $rowEntry -Leaf) -ErrorAction SilentlyContinue)
        if ($LASTEXITCODE -or $built.Count -ne 1) { throw 'The phone file was not found in the built archive, F6 works. / Die Handy-Datei fehlt im gebauten Archiv, F6 geht.' }
        New-Item -ItemType Directory -Force -Path (Split-Path "$vise\$rowFile") | Out-Null
        Copy-Item -LiteralPath $built[0].FullName -Destination "$vise\$rowFile" -Force
    } finally {
        Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
    }
}

function Get-Layer([string]$value) {
    if ($value) {
        $hit = $layers | Where-Object { $_.Id -eq $value }
        if (-not $hit) { throw "Unknown layer / Unbekannter Layer: $value ($(($layers | ForEach-Object { $_.Id }) -join ', '))" }
        return $hit
    }
    Write-Host 'What do you play with? / Womit spielst du?'
    for ($i = 0; $i -lt $layers.Count; $i++) { Write-Host "  $($i + 1)  $($layers[$i].Name)" }
    while ($true) {
        $n = 0
        if ([int]::TryParse((Read-Host "Number / Nummer (1-$($layers.Count))"), [ref]$n) -and $n -ge 1 -and $n -le $layers.Count) { return $layers[$n - 1] }
    }
}

try {
    Write-Host "Signal Jammer 1.3.0`n"
    $l    = Get-Layer $Layer
    if (-not $Uninstall -and -not $Row) {
        $size = if ($l.Vfs) { '' } else { ' (500 MB)' }
        $a = Read-Host "`nAdd the entry in the phone too$size? Without it, F6 works. / Auch den Eintrag im Handy einbauen$size? Ohne ihn geht F6. (Y/n)"
        $Row = if ("$a".Trim() -match '^(n|no|nein)$') { 'no' } else { 'yes' }
    }
    if ($Row -eq 'yes' -or ($Uninstall -and -not $l.Vfs)) {
    $Game = Get-Folder $Game 'Game folder (with data.rpf) / Spielordner (mit data.rpf)' @('data.rpf', 'game_scarlett_master.exe') 'game'
    }
    if ($l.Exe) {
        $root = Get-Folder $Folder "$($l.Name) folder (with $($l.Exe)) / $($l.Name)-Ordner (mit $($l.Exe))" @($l.Exe) $l.Id
    } else {
        $root = if ($l.Home) { [Environment]::GetEnvironmentVariable($l.Home) }
        if (-not $root) { $root = Join-Path $env:LOCALAPPDATA $l.Data }
        $root = $root.TrimEnd('\', '/')
        if (-not (Test-Path -LiteralPath $root -PathType Container)) {
            throw "Folder not found. Start $($l.Name) once first. / Ordner nicht gefunden. Bitte $($l.Name) zuerst einmal starten:`n$root"
        }
    }
    $mods = Join-Path $root 'mods'
    $dll  = Join-Path $mods 'vicerpf_mods.dll'
    $list = Join-Path $mods 'vicerpf\mods.json'
    $rpf  = Join-Path $mods 'rpf'
    $Vise = Get-Vise $Vise $(if ($l.Exe) { $root }) $l.Name
    $target = Join-Path $Vise 'scripts\signal_jammer.luau'
    Write-Host "`nScript / Skript: $target"
    if ($l.Vfs) { Write-Host "Phone entry / Handy-Eintrag: $(Join-Path $Vise $rowFile)" } else { Write-Host "Mods folder / Mod-Ordner: $mods" }

    # With a known program folder only programs in it count; a path that can't be read counts too, to be safe.
    $running = @(Get-Process -Name $l.Process, 'game_scarlett_master' -ErrorAction SilentlyContinue |
        Where-Object { -not $l.Exe -or -not $_.Path -or $_.Path.StartsWith("$root\", [StringComparison]::OrdinalIgnoreCase) })
    if ($running.Count) { throw "Close the game and $($l.Name) first. / Bitte zuerst das Spiel und $($l.Name) beenden." }

    if ($Uninstall -and $l.Vfs) {
        $files = @($target, (Join-Path $Vise $rowFile) | Where-Object { Test-Path -LiteralPath $_ })
        if (-not $files.Count) { throw 'The mod is not installed here. / Der Mod ist hier nicht installiert.' }
        $files | ForEach-Object { Remove-Item -LiteralPath $_ }
        $dir = Split-Path (Join-Path $Vise $rowFile)
        if ((Test-Path -LiteralPath $dir) -and -not (Get-ChildItem -LiteralPath $dir -Force)) { Remove-Item -LiteralPath $dir }
        Write-Host "`nRemoved. VISE stays. / Entfernt. VISE bleibt." -ForegroundColor Green
        exit 0
    }
    if ($Uninstall) {
        $hasRow = (Test-Path -LiteralPath $list) -and (Select-String -LiteralPath $list -SimpleMatch $modName -Quiet)
        $hasScript = Test-Path -LiteralPath $target
        if (-not $hasRow -and -not $hasScript) { throw 'The mod is not installed here. / Der Mod ist hier nicht installiert.' }
        if ($hasRow) {
            & $exe mod uninstall $Game $modName --mods $mods --names $names
            if ($LASTEXITCODE) { throw 'Uninstall failed, see above. / Entfernen fehlgeschlagen, siehe oben.' }
        }
        if ($hasScript) { Remove-Item -LiteralPath $target }
        Write-Host "`nRemoved. VISE and the mod loader stay. / Entfernt. VISE und der Mod-Loader bleiben." -ForegroundColor Green
        exit 0
    }

    # A changed copy (own settings) is kept as .bak.
    New-Item -ItemType Directory -Force -Path (Split-Path $target) | Out-Null
    if ((Test-Path -LiteralPath $target) -and (Get-FileHash -LiteralPath $target).Hash -ne (Get-FileHash -LiteralPath $script).Hash) {
        Copy-Item -LiteralPath $target -Destination "$target.bak" -Force
        Write-Host "Your old script is kept as / Dein altes Skript bleibt als: $target.bak" -ForegroundColor Yellow
    }
    Copy-Item -LiteralPath $script -Destination $target -Force
    Write-Host 'Script installed, F6 switches the mod. / Skript installiert, F6 schaltet den Mod.' -ForegroundColor Green
    if ($Row -eq 'no') { exit 0 }
    if ($l.Vfs) {
        Install-VfsRow $Game $Vise
        Write-Host "`nDone! In the phone: Settings > third-party plug-ins. / Fertig! Im Handy: Einstellungen > Plug-ins von Drittanbietern." -ForegroundColor Green
        exit 0
    }

    # Archives packed by hand are not in vicerpf's list and would be overwritten.
    if (-not (Test-Path -LiteralPath $list) -and (Test-Path -LiteralPath "$rpf\data.rpf")) {
        throw "There already is a data.rpf that was not installed by vicerpf; move it away first. / Dort liegt schon eine data.rpf, die nicht von vicerpf installiert wurde; bitte zuerst verschieben:`n$rpf\data.rpf"
    }
    $loader = $l.Loader
    if (-not (Test-Path -LiteralPath $loader.File) -or (Get-FileHash -LiteralPath $loader.File -Algorithm SHA256).Hash -ne $loader.Hash) {
        throw "The mod loader is missing or damaged; download the mod again. / Der Mod-Loader fehlt oder ist beschaedigt; bitte den Mod neu herunterladen:`n$($loader.File)"
    }
    $free = (New-Object IO.DriveInfo ([IO.Path]::GetPathRoot($root))).AvailableFreeSpace
    if ($free -lt 2GB) { throw 'At least 2 GB of free space needed. / Mindestens 2 GB freier Speicher noetig.' }

    $newLoader = -not (Test-Path -LiteralPath $dll)
    if (-not $newLoader) {
        $have = (Get-FileHash -LiteralPath $dll -Algorithm SHA256).Hash
        if ($loader -eq $new -and $have -eq $old.Hash) {
            throw "This vicerpf_mods.dll is too old for $($l.Name). Delete it and run install.bat again. / Diese vicerpf_mods.dll ist zu alt fuer $($l.Name). Bitte loeschen und install.bat nochmal starten:`n$dll"
        }
        if ($have -ne $loader.Hash) {
            Write-Host "Keeping your other version of vicerpf_mods.dll (this mod comes with $($loader.Version)). / Deine andere Version von vicerpf_mods.dll bleibt (dieser Mod bringt $($loader.Version) mit)." -ForegroundColor Yellow
        }
    }
    New-Item -ItemType Directory -Force -Path $mods | Out-Null
    if ($newLoader) { Copy-Item -LiteralPath $loader.File -Destination $dll }
    Write-Host "`nBuilding from your own game files... / Wird aus deinen eigenen Spieldateien gebaut...`n"
    & $exe mod install $Game $modDir --mods $mods --names $names
    if ($LASTEXITCODE) {
        if ($newLoader) { Remove-Item -LiteralPath $dll }
        throw 'Install failed, the phone entry was not added, F6 works. It only fits game build 1.0.2.1. / Installation fehlgeschlagen, der Handy-Eintrag fehlt, F6 geht. Er passt nur zu Spielversion 1.0.2.1.'
    }
    Write-Host "`nDone! In the phone: Settings > third-party plug-ins. / Fertig! Im Handy: Einstellungen > Plug-ins von Drittanbietern." -ForegroundColor Green
    exit 0
} catch {
    Write-Host "`n$($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
