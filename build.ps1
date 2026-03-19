# Office AI Agent 自动编译脚本 (Windows PowerShell)
# 用法：.\build.ps1 [-Configuration Release] [-BuildInstaller]

param(
    [string]$Configuration = "Release",
    [switch]$BuildInstaller
)

$ErrorActionPreference = "Stop"
$SolutionPath = Join-Path $PSScriptRoot "AiHelper.sln"
$OutputDir = Join-Path $PSScriptRoot "build_output"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Office AI Agent 编译脚本" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 检查 MSBuild
Write-Host "[1/5] 检查 MSBuild..." -ForegroundColor Yellow
$msbuildPath = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -requires Microsoft.Component.MSBuild -find MSBuild\**\Bin\MSBuild.exe

if ([string]::IsNullOrEmpty($msbuildPath)) {
    Write-Host "错误：未找到 MSBuild，请安装 Visual Studio 2022" -ForegroundColor Red
    Write-Host "下载地址：https://visualstudio.microsoft.com/" -ForegroundColor Yellow
    exit 1
}
Write-Host "  MSBuild: $msbuildPath" -ForegroundColor Green

# 还原 NuGet 包
Write-Host ""
Write-Host "[2/5] 还原 NuGet 包..." -ForegroundColor Yellow
& nuget restore $SolutionPath
if ($LASTEXITCODE -ne 0) {
    Write-Host "错误：NuGet 还原失败" -ForegroundColor Red
    exit 1
}
Write-Host "  NuGet 还原完成" -ForegroundColor Green

# 编译解决方案
Write-Host ""
Write-Host "[3/5] 编译 $Configuration 版本..." -ForegroundColor Yellow
& $msbuildPath $SolutionPath /p:Configuration=$Configuration /p:Platform="Any CPU" /t:rebuild /verbosity:minimal
if ($LASTEXITCODE -ne 0) {
    Write-Host "错误：编译失败" -ForegroundColor Red
    exit 1
}
Write-Host "  编译完成" -ForegroundColor Green

# 收集输出文件
Write-Host ""
Write-Host "[4/5] 收集输出文件..." -ForegroundColor Yellow
New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null

$projects = @("ShareRibbon", "ExcelAi", "WordAi", "PowerPointAi")
foreach ($project in $projects) {
    $binPath = Join-Path $PSScriptRoot "$project\bin\$Configuration"
    $destPath = Join-Path $OutputDir $project
    if (Test-Path $binPath) {
        Copy-Item -Path $binPath\* -Destination $destPath -Recurse -Force
        Write-Host "  ✓ $project" -ForegroundColor Green
    } else {
        Write-Host "  ⚠ $project 未找到输出" -ForegroundColor Yellow
    }
}

# 编译安装程序 (可选)
if ($BuildInstaller) {
    Write-Host ""
    Write-Host "[5/5] 编译安装程序..." -ForegroundColor Yellow
    & $msbuildPath "OfficeAgent\OfficeAgent.vdproj" /p:Configuration=$Configuration /verbosity:minimal
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  安装程序编译完成" -ForegroundColor Green
    } else {
        Write-Host "  ⚠ 安装程序编译失败 (需要 Visual Studio Installer 项目支持)" -ForegroundColor Yellow
    }
}

# 创建压缩包
Write-Host ""
Write-Host "[可选] 创建压缩包..." -ForegroundColor Yellow
$zipPath = Join-Path $PSScriptRoot "OfficeAiAgent-$Configuration.zip"
if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
Compress-Archive -Path "$OutputDir\*" -DestinationPath $zipPath -Force
Write-Host "  压缩包：$zipPath" -ForegroundColor Green

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  编译成功!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "输出目录：$OutputDir" -ForegroundColor White
Write-Host "压缩包：$zipPath" -ForegroundColor White
Write-Host ""
