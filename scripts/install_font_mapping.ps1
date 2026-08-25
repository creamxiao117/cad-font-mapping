# CAD 字体自动配置脚本
# 用途：将所有缺失字体自动映射到 hztxt.shx
# 使用方法：以管理员身份运行 PowerShell 执行此脚本

$ErrorActionPreference = "Stop"

$workDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$sourceFont = Join-Path $workDir "fonts\hztxt.shx"
$fmpTemplate = Join-Path $workDir "config\acad.fmp\acad_2024.fmp"
$lspTemplate = Join-Path $workDir "scripts\acaddoc_2024.lsp"

# 支持的 CAD 版本
$versions = @("2018", "2020", "2022", "2023", "2024")

Write-Host "=== CAD 字体自动配置 ===" -ForegroundColor Cyan
Write-Host ""

# 1. 复制字体文件到各版本 Fonts 目录
Write-Host "[1/4] 复制 hztxt.shx 到各 CAD 版本..." -ForegroundColor Yellow
foreach($ver in $versions) {
  $fontsDir = "C:\Program Files\Autodesk\AutoCAD $ver\Fonts"
  if(Test-Path $fontsDir) {
    Copy-Item $sourceFont (Join-Path $fontsDir "hztxt.shx") -Force
    Write-Host "  OK: CAD $ver Fonts"
  }
}

# 2. 复制 acad.fmp 到各版本用户配置
Write-Host "[2/4] 部署 acad.fmp 字体映射..." -ForegroundColor Yellow
$userProfile = $env:APPDATA
$versionMap = @{
  "2018" = "R22.0"
  "2020" = "R23.1"
  "2022" = "R24.1"
  "2023" = "R24.2"
  "2024" = "R24.3"
}
foreach($ver in $versions) {
  $relVer = $versionMap[$ver]
  $supportDir = "$userProfile\Autodesk\AutoCAD $ver\$relVer\chs\Support"
  if(-not (Test-Path $supportDir)) {
    $supportDir = "$userProfile\Autodesk\AutoCAD $ver\$relVer\Support"
  }
  if(Test-Path $supportDir) {
    Copy-Item $fmpTemplate (Join-Path $supportDir "acad.fmp") -Force
    Write-Host "  OK: CAD $ver acad.fmp"
  }
}

# 3. 复制 acaddoc.lsp 到各版本
Write-Host "[3/4] 部署 acaddoc.lsp (FONTALT 自动设置)..." -ForegroundColor Yellow
foreach($ver in $versions) {
  # 用户配置 Support 目录
  $relVer = $versionMap[$ver]
  $supportDir = "$userProfile\Autodesk\AutoCAD $ver\$relVer\chs\Support"
  if(-not (Test-Path $supportDir)) {
    $supportDir = "$userProfile\Autodesk\AutoCAD $ver\$relVer\Support"
  }
  if(Test-Path $supportDir) {
    Copy-Item $lspTemplate (Join-Path $supportDir "acaddoc.lsp") -Force
    Write-Host "  OK: CAD $ver user acaddoc.lsp"
  }
  # 安装目录 Support
  $installSupport = "C:\Program Files\Autodesk\AutoCAD $ver\Support"
  if(Test-Path $installSupport) {
    Copy-Item $lspTemplate (Join-Path $installSupport "acaddoc.lsp") -Force
    Write-Host "  OK: CAD $ver install acaddoc.lsp"
  }
}

# T20 支持
$t20Sys = "C:\Tangent\TArchT20V7\SYS"
if(Test-Path $t20Sys) {
  Copy-Item $lspTemplate (Join-Path $t20Sys "acaddoc.lsp") -Force
  Copy-Item $sourceFont (Join-Path $t20Sys "hztxt.shx") -Force
  Write-Host "  OK: T20 acaddoc.lsp + hztxt.shx"
}

# 4. 生成 AAA-ZZZ 字体名覆盖
Write-Host "[4/4] 生成常用字体名覆盖 (AAA-ZZZ)..." -ForegroundColor Yellow
$fontDirs = @()
foreach($ver in $versions) {
  $d = "C:\Program Files\Autodesk\AutoCAD $ver\Fonts"
  if(Test-Path $d) { $fontDirs += $d }
}
# T20 Fonts
if(Test-Path $t20Sys) { $fontDirs += $t20Sys }

$letters = @("A","B","C","D","E","F","G","H","I","J","K","L","M","N","O","P","Q","R","S","T","U","V","W","X","Y","Z")
$commonFirst = @("A","B","C","D","E","F","G","H","P","T","Z","S","W")
$commonSecond = @("A","C","H","S","T","D","F","G","K","L","N","P","R","W")

$totalCreated = 0
foreach($fontDir in $fontDirs) {
  $created = 0
  foreach($a in $commonFirst) {
    foreach($b in $commonSecond) {
      foreach($c in $letters) {
        $name = "$a$b$c.SHX"
        $dest = Join-Path $fontDir $name
        if(-not (Test-Path $dest)) {
          Copy-Item $sourceFont $dest -Force -ErrorAction SilentlyContinue
          if($?) { $created++ }
        }
        $lowerName = "$($a.ToLower())$($b.ToLower())$($c.ToLower()).shx"
        $dest2 = Join-Path $fontDir $lowerName
        if(-not (Test-Path $dest2)) {
          Copy-Item $sourceFont $dest2 -Force -ErrorAction SilentlyContinue
          if($?) { $created++ }
        }
      }
    }
  }
  Write-Host "  OK: $(Split-Path $fontDir -Leaf) - 新增 $created 个字体别名"
  $totalCreated += $created
}

Write-Host ""
Write-Host "=== 配置完成 ===" -ForegroundColor Green
Write-Host "共创建 $totalCreated 个字体别名"
Write-Host "请关闭所有 CAD 程序后重新打开即可生效。"
