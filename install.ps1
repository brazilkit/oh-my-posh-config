#Requires -Version 5.1
<#
.SYNOPSIS
    部署 PowerShell 7 + Oh My Posh 提示符配置（Windows Terminal）。

.DESCRIPTION
    可重复执行（幂等）：缺依赖时用 winget 安装；把主题与 profile 复制到用户目录；
    修改 Windows Terminal 的 settings.json（默认配置文件、字体、配色）。
    任何被覆盖的文件都会在同目录保留 *.bak-时间戳 备份。

.PARAMETER SkipInstall
    跳过 winget 安装依赖这一步，只部署配置文件。
#>
[CmdletBinding()]
param(
    [switch]$SkipInstall
)

$ErrorActionPreference = 'Stop'

$RepoDir   = Split-Path -Parent $MyInvocation.MyCommand.Path
$ThemeSrc  = Join-Path $RepoDir 'themes\powerlevel10k-pill.omp.json'
$ProfSrc   = Join-Path $RepoDir 'profile\Microsoft.PowerShell_profile.ps1'
$ThemeDst  = Join-Path $env:USERPROFILE '.config\oh-my-posh\powerlevel10k-pill.omp.json'
$ProfDst   = Join-Path $env:USERPROFILE 'Documents\PowerShell\Microsoft.PowerShell_profile.ps1'
$Stamp     = Get-Date -Format 'yyyyMMdd-HHmmss'
$PwshGuid  = '{574e775e-4f2a-5b96-ac1e-a2962a402336}'   # Windows Terminal 自动识别的 PowerShell (Core) 配置文件
$WtFont    = 'MesloLGS NF'
$WtScheme  = 'One Half Dark'
$WtDefault = '{574e775e-4f2a-5b96-ac1e-a2962a402336}'

function Write-Step([string]$msg) { Write-Host "==> $msg" -ForegroundColor Cyan }

function Ensure-ParentDir([string]$path) {
    $dir = Split-Path -Parent $path
    if ($dir -and -not (Test-Path -LiteralPath $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
}

# 覆盖前先备份；内容相同则跳过，返回 $true 表示需要写
function Need-Write([string]$dst, [string]$content) {
    if (Test-Path -LiteralPath $dst) {
        $old = Get-Content -Raw -LiteralPath $dst -ErrorAction SilentlyContinue
        if ($old -ne $null -and $old.Replace("`r`n", "`n").TrimEnd() -eq $content.Replace("`r`n", "`n").TrimEnd()) {
            return $false
        }
        $bak = "$dst.bak-$Stamp"
        Copy-Item -LiteralPath $dst -Destination $bak -Force
        Write-Host "    备份: $bak"
    }
    return $true
}

function Test-CommandOrPath([string]$name, [string]$fallbackPath) {
    if (Get-Command $name -ErrorAction SilentlyContinue) { return $true }
    if ($fallbackPath -and (Test-Path -LiteralPath $fallbackPath)) { return $true }
    return $false
}

# ---------- 1. 依赖 ----------
if (-not $SkipInstall) {
    $winget = Get-Command winget -ErrorAction SilentlyContinue
    if (-not $winget) {
        Write-Warning '未找到 winget，跳过依赖安装；请手动安装 PowerShell 7 与 Oh My Posh。'
    }
    else {
        if (-not (Test-CommandOrPath 'oh-my-posh' "$env:LOCALAPPDATA\Microsoft\WindowsApps\oh-my-posh.exe")) {
            Write-Step 'winget 安装 Oh My Posh ...'
            winget install --id JanDeDobbeleer.OhMyPosh -e --source winget --accept-source-agreements --accept-package-agreements
        }
        if (-not (Test-CommandOrPath 'pwsh' "$env:LOCALAPPDATA\Microsoft\WindowsApps\pwsh.exe")) {
            Write-Step 'winget 安装 PowerShell 7 ...'
            winget install --id Microsoft.PowerShell -e --source winget --accept-source-agreements --accept-package-agreements
        }
    }
}

# ---------- 2. 主题 ----------
Write-Step "写入主题: $ThemeDst"
$themeText = Get-Content -Raw -LiteralPath $ThemeSrc -Encoding utf8
if (Need-Write $ThemeDst $themeText) {
    Ensure-ParentDir $ThemeDst
    Set-Content -LiteralPath $ThemeDst -Value $themeText -Encoding utf8 -NoNewline
}

# ---------- 3. PowerShell profile ----------
Write-Step "写入 profile: $ProfDst"
$profText = Get-Content -Raw -LiteralPath $ProfSrc -Encoding utf8
if (Need-Write $ProfDst $profText) {
    Ensure-ParentDir $ProfDst
    Set-Content -LiteralPath $ProfDst -Value $profText -Encoding utf8 -NoNewline
}

# ---------- 4. Windows Terminal ----------
$wt = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json'
if (Test-Path -LiteralPath $wt) {
    Write-Step "修改 Windows Terminal 配置: $wt"
    $cfg = Get-Content -Raw -LiteralPath $wt -Encoding utf8 | ConvertFrom-Json

    if (-not $cfg.profiles) { $cfg | Add-Member NoteProperty profiles ([pscustomobject]@{}) -Force }
    if (-not $cfg.profiles.defaults) { $cfg.profiles | Add-Member NoteProperty defaults ([pscustomobject]@{}) -Force }
    $cfg.profiles.defaults | Add-Member NoteProperty font ([pscustomobject]@{ face = $WtFont }) -Force
    $cfg.profiles.defaults | Add-Member NoteProperty colorScheme $WtScheme -Force

    $psProfile = @($cfg.profiles.list) | Where-Object { $_.guid -eq $PwshGuid -or $_.source -eq 'Windows.Terminal.PowershellCore' }
    if ($psProfile) {
        $cfg.defaultProfile = $psProfile[0].guid
    }
    else {
        Write-Warning 'Windows Terminal 尚未识别到 PowerShell 7 配置文件，跳过默认配置设置（打开一次 WT 后再运行本脚本即可）。'
    }

    $bak = "$wt.bak-$Stamp"
    Copy-Item -LiteralPath $wt -Destination $bak -Force
    Write-Host "    备份: $bak"
    ($cfg | ConvertTo-Json -Depth 30) | Set-Content -LiteralPath $wt -Encoding utf8
}
else {
    Write-Warning "未找到 Windows Terminal 配置（$wt），跳过。"
}

Write-Step '完成。新开一个 Windows Terminal 标签页即可生效。'
Write-Host '提示：字体 MesloLGS NF 需已安装并注册，否则图标/圆角显示为方块（https://www.nerdfonts.com/font-downloads）。'