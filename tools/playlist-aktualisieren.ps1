# Fireside Music Player - Playlist aktualisieren (Krottenwerk)
# Benennt Pixabay-Dateien in "music" um ("Titel - Künstler.mp3") und schreibt playlist.js neu.
# Look, Credit und die Reihenfolge bestehender Songs bleiben erhalten.

$ErrorActionPreference = "Stop"
$root     = Split-Path -Parent $PSScriptRoot
$musicDir = Join-Path $root "music"
$listFile = Join-Path $root "playlist.js"
$nameFile = Join-Path $root "namen.txt"
$utf8     = New-Object System.Text.UTF8Encoding($false)
$exts     = @(".mp3", ".ogg", ".wav", ".m4a")

function Clean([string]$s) {
  # Zeichen, die in Dateinamen oder Web-Adressen stören, entfernen
  $s = $s -replace '[\\/:*?"<>|#%&]', ''
  return ($s -replace '\s+', ' ').Trim()
}
function JsStr([string]$s) { return '"' + ($s -replace '\\', '\\' -replace '"', '\"') + '"' }

# 1) Namens-Korrekturen lesen:  pixabayname = Schöner Name
$names = @{}
if (Test-Path $nameFile) {
  foreach ($line in [IO.File]::ReadAllLines($nameFile, $utf8)) {
    $l = $line.Trim()
    if ($l -eq "" -or $l.StartsWith("#")) { continue }
    $i = $l.IndexOf("=")
    if ($i -lt 1) { continue }
    $names[$l.Substring(0, $i).Trim().ToLower()] = $l.Substring($i + 1).Trim()
  }
}
function Artist([string]$a) {
  $k = $a.Trim().ToLower()
  if ($names.ContainsKey($k)) { return $names[$k] }
  return $a.Trim()
}

# 2) Bestehende playlist.js lesen (Look, Credit, Songs)
$look = "compact"; $credit = "Music: Pixabay"; $old = @()
if (Test-Path $listFile) {
  $js = [IO.File]::ReadAllText($listFile, $utf8)
  $js = [regex]::Replace($js, '(?m)^\s*//.*$', '')   # Kommentarzeilen ignorieren
  $m = [regex]::Match($js, 'look\s*:\s*"([^"]*)"');   if ($m.Success) { $look = $m.Groups[1].Value }
  $m = [regex]::Match($js, 'credit\s*:\s*"([^"]*)"'); if ($m.Success) { $credit = $m.Groups[1].Value }
  $q = '"((?:[^"\\]|\\.)*)"'
  foreach ($m in [regex]::Matches($js, "\[\s*$q\s*,\s*$q\s*,\s*$q\s*\]")) {
    $old += ,@(($m.Groups[1].Value -replace '\\(.)', '$1'), ($m.Groups[2].Value -replace '\\(.)', '$1'), ($m.Groups[3].Value -replace '\\(.)', '$1'))
  }
}

if (-not (Test-Path $musicDir)) { New-Item -ItemType Directory $musicDir | Out-Null }
$ti = (Get-Culture).TextInfo
$renamed = @{}   # alter Dateiname -> neuer Dateiname
$count = 0

# 3) Dateien umbenennen
foreach ($f in Get-ChildItem -LiteralPath $musicDir -File) {
  $ext = $f.Extension.ToLower()
  if ($exts -notcontains $ext) { continue }
  $base = $f.BaseName
  $title = $null; $artist = $null

  $m = [regex]::Match($base, '^([A-Za-z0-9_.]+)-(.+)-(\d{4,})(?: \(\d+\))?$')
  if ($m.Success) {
    # Pixabay: kuenstler-titel-mit-bindestrichen-123456
    $artist = Artist $m.Groups[1].Value
    $title  = $ti.ToTitleCase(($m.Groups[2].Value -replace '[-_]+', ' ').ToLower())
  } else {
    $m = [regex]::Match($base, '^(.+) - (.+)$')
    if ($m.Success) { $title = $m.Groups[1].Value; $artist = Artist $m.Groups[2].Value }
  }
  if (-not $title) { continue }

  $newName = (Clean $title) + " - " + (Clean $artist) + $ext
  if ($newName -ceq $f.Name) { continue }
  $target = Join-Path $musicDir $newName
  if ((Test-Path -LiteralPath $target) -and ($newName -ne $f.Name)) {
    Write-Host "  Übersprungen (gibt es schon): $newName" -ForegroundColor Yellow
    continue
  }
  if ($newName -eq $f.Name) {
    # nur Groß/Kleinschreibung anders: über Zwischennamen umbenennen
    $tmp = $f.Name + ".tmp"
    Rename-Item -LiteralPath $f.FullName -NewName $tmp
    Rename-Item -LiteralPath (Join-Path $musicDir $tmp) -NewName $newName
  } else {
    Rename-Item -LiteralPath $f.FullName -NewName $newName
  }
  $renamed[$f.Name] = $newName
  Write-Host "  $($f.Name)" -ForegroundColor DarkGray
  Write-Host "  -> $newName" -ForegroundColor Green
  $count++
}

# 4) Playlist neu aufbauen: bestehende Reihenfolge behalten, neue Songs hinten anhängen
$files = @(Get-ChildItem -LiteralPath $musicDir -File | Where-Object { $exts -contains $_.Extension.ToLower() } | Sort-Object Name | ForEach-Object { $_.Name })
$songs = @(); $used = @{}
foreach ($s in $old) {
  $file = $s[2]
  if ($renamed.ContainsKey($file)) { $file = $renamed[$file] }
  if ($files -contains $file -and -not $used.ContainsKey($file)) {
    $songs += ,@($s[0], (Artist $s[1]), $file); $used[$file] = $true
  }
}
$added = 0
foreach ($file in $files) {
  if ($used.ContainsKey($file)) { continue }
  $base = [IO.Path]::GetFileNameWithoutExtension($file)
  $m = [regex]::Match($base, '^(.+) - (.+)$')
  if ($m.Success) { $songs += ,@($m.Groups[1].Value, (Artist $m.Groups[2].Value), $file) }
  else            { $songs += ,@($base, "", $file) }
  $used[$file] = $true; $added++
}
$removed = $old.Count - ($songs.Count - $added)

$lines = @()
foreach ($s in $songs) { $lines += "    [" + (JsStr $s[0]) + ", " + (JsStr $s[1]) + ", " + (JsStr $s[2]) + "]" }
$out  = "// Wird von playlist-aktualisieren.bat neu geschrieben. Titel und Künstler darfst du hier`n"
$out += "// trotzdem von Hand ändern, sie bleiben beim nächsten Durchlauf erhalten.`n"
$out += "window.PLAYLIST = {`n  look: " + (JsStr $look) + ",`n  credit: " + (JsStr $credit) + ",`n  songs: [`n"
$out += ($lines -join ",`n") + "`n  ]`n};`n"
[IO.File]::WriteAllText($listFile, $out, $utf8)

Write-Host ""
Write-Host "Fertig: $count umbenannt, $added neu in der Playlist, $removed entfernt, $($songs.Count) Songs gesamt." -ForegroundColor Cyan
