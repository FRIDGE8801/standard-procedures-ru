[CmdletBinding()]
param(
    [ValidateSet('Install','Uninstall')][string]$Mode = 'Install',
    [string]$GamePath
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$marker = 'standard-procedures-ru-v1'
$files = @('standard_procedures_ru.po', 'language_selector.gd', 'ZelTerminalMono-Regular.ttf', 'ZelTerminalMono-OFL.txt', 'ZelTerminalMono-README.txt')

function Test-GameFolder([string]$Folder) {
    if (-not $Folder) { return $false }
    return ((Test-Path -LiteralPath (Join-Path $Folder 'Standard_Procedures.exe') -PathType Leaf) -and
            (Test-Path -LiteralPath (Join-Path $Folder 'Standard_Procedures.pck') -PathType Leaf))
}
function Find-GameFolder {
    $steam = @()
    try { $steam += (Get-ItemProperty -LiteralPath 'HKCU:\Software\Valve\Steam' -Name SteamPath).SteamPath } catch {}
    $pf = [Environment]::GetEnvironmentVariable('ProgramFiles(x86)')
    if ($pf) { $steam += (Join-Path $pf 'Steam') }
    $libraries = @($steam)
    foreach ($s in $steam) {
        $vdf = Join-Path $s 'steamapps\libraryfolders.vdf'
        if (Test-Path -LiteralPath $vdf) {
            foreach ($m in [regex]::Matches([IO.File]::ReadAllText($vdf), '"path"\s+"([^"]+)"')) {
                $libraries += $m.Groups[1].Value.Replace('\\','\')
            }
        }
    }
    $found = @($libraries | ForEach-Object { Join-Path $_ 'steamapps\common\Standard Procedures' } |
        Where-Object { Test-GameFolder $_ } | Select-Object -Unique)
    if ($found.Count -eq 1) { return $found[0] }
    Add-Type -AssemblyName System.Windows.Forms
    $dialog = New-Object System.Windows.Forms.FolderBrowserDialog
    $dialog.Description = 'Выбери папку Standard Procedures (с файлами EXE и PCK)'
    $dialog.ShowNewFolderButton = $false
    try {
        if ($dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) { return $dialog.SelectedPath }
    } finally { $dialog.Dispose() }
    throw 'Папка игры не выбрана.'
}
if (-not $GamePath) { $GamePath = Find-GameFolder }
if (-not (Test-GameFolder $GamePath)) { throw 'Не найдены Standard_Procedures.exe и Standard_Procedures.pck. Выбери папку игры.' }
$game = (Get-Item -LiteralPath $GamePath).FullName
if ((Get-Item -LiteralPath $game).Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'Папка игры является ссылкой; выбери её фактическое расположение.' }
if (Get-Process -Name Standard_Procedures -ErrorAction SilentlyContinue) { throw 'Сначала закрой игру.' }
$mod = Join-Path $game 'StandardProceduresRU'
$override = Join-Path $game 'override.cfg'
$manifest = Join-Path $mod 'installed.json'
$utf8 = New-Object System.Text.UTF8Encoding($false)
function Get-Hash([string]$Path) { (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash }
function Write-NewFile([string]$Path,[string]$Text) {
    $stream = [IO.File]::Open($Path,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
    try { $b = $utf8.GetBytes($Text); $stream.Write($b,0,$b.Length) } finally { $stream.Dispose() }
}
if ($Mode -eq 'Install') {
    if ((Test-Path -LiteralPath $override) -or (Test-Path -LiteralPath $mod)) {
        throw 'Уже есть override.cfg или StandardProceduresRU. Сначала отключи старый русификатор. Установщик не перезаписывает существующие настройки.'
    }
    foreach ($name in $files) {
        if (-not (Test-Path -LiteralPath (Join-Path (Join-Path $PSScriptRoot 'payload') $name) -PathType Leaf)) { throw "Отсутствует $name. Распакуй весь архив." }
    }
    [void](New-Item -ItemType Directory -Path $mod -ErrorAction Stop)
    $state = [ordered]@{ marker=$marker; files=[ordered]@{}; overrideHash='' }
    foreach ($name in $files) {
        $source = Join-Path (Join-Path $PSScriptRoot 'payload') $name
        $target = Join-Path $mod $name
        [IO.File]::Copy($source,$target,$false)
        $state.files[$name] = Get-Hash $target
    }
    $po = (Join-Path $mod 'standard_procedures_ru.po').Replace('\','/')
    $gd = (Join-Path $mod 'language_selector.gd').Replace('\','/')
    $cfg = @("; $marker",'[internationalization]',('locale/translations=PackedStringArray("{0}")' -f $po),'locale/test="ru"','','[autoload]',('SPRussianLanguage="*{0}"' -f $gd),'') -join [Environment]::NewLine
    $sha = [Security.Cryptography.SHA256]::Create()
    try { $state.overrideHash = [BitConverter]::ToString($sha.ComputeHash($utf8.GetBytes($cfg))).Replace('-','') } finally { $sha.Dispose() }
    Write-NewFile $manifest ($state | ConvertTo-Json -Depth 3)
    Write-NewFile $override $cfg
    if ((Get-Hash $override) -ne $state.overrideHash) { throw 'Проверка установленного конфига не пройдена.' }
    Write-Host "Русификатор установлен: $game" -ForegroundColor Green
} else {
    if (-not (Test-Path -LiteralPath $manifest -PathType Leaf)) { throw 'Установленная этим пакетом версия не найдена. Ничего не удалено.' }
    if ((Get-Item -LiteralPath $mod).Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'Папка перевода является ссылкой. Отмена.' }
    $state = Get-Content -LiteralPath $manifest -Raw | ConvertFrom-Json
    if ($state.marker -ne $marker) { throw 'Неизвестный манифест. Ничего не удалено.' }
    if (-not (Test-Path -LiteralPath $override -PathType Leaf) -or (Get-Hash $override) -ne $state.overrideHash) { throw 'Конфиг отсутствует или изменён. Чтобы не потерять чужие изменения, удаление отменено.' }
    foreach ($name in $files) {
        $target = Join-Path $mod $name
        if (-not (Test-Path -LiteralPath $target -PathType Leaf) -or
            ((Get-Item -LiteralPath $target).Attributes -band [IO.FileAttributes]::ReparsePoint) -or
            (Get-Hash $target) -ne $state.files.$name) { throw "Файл $name изменён или отсутствует. Удаление отменено." }
    }
    Remove-Item -LiteralPath $override -ErrorAction Stop
    foreach ($name in $files) { Remove-Item -LiteralPath (Join-Path $mod $name) -ErrorAction Stop }
    Remove-Item -LiteralPath $manifest -ErrorAction Stop
    if (-not (Get-ChildItem -LiteralPath $mod -Force)) { Remove-Item -LiteralPath $mod -ErrorAction Stop }
    Write-Host 'Русификатор отключён. Оригинальные файлы и сохранения остались на месте.' -ForegroundColor Green
}
