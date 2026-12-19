<#
.SYNOPSIS
  从 spec-starter 模板生成一个新的规格驱动项目。

.DESCRIPTION
  把模板复制到 <放置路径>\<项目名>，排除 .git、.openidea、node_modules、scripts 与模板自身的规格库，
  改写 openspec/config.yaml、AGENTS.md、README.md、openspec/constitution.md，
  重建空的 openspec/specs 与 openspec/changes/archive，并初始化 git 仓库。

.PARAMETER Name
  项目名称（kebab-case，例如 my-system）。

.PARAMETER ParentPath
  放置路径（父目录，项目会创建在 <ParentPath>\<Name>）。

.PARAMETER Description
  系统一句话描述（可选）。

.PARAMETER TechStack
  技术栈与部署约束（可选）。

.PARAMETER NoGit
  跳过 git 仓库初始化与初始提交。

.EXAMPLE
  .\new-project.bat my-system D:\codes "订单与库存管理系统" "Spring Boot 3 + Vue 3 + MySQL"
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0)][string]$Name = '',
    [Parameter(Position = 1)][string]$ParentPath = '',
    [Parameter(Position = 2)][string]$Description = '',
    [Parameter(Position = 3)][string]$TechStack = '',
    [switch]$NoGit
)

$ErrorActionPreference = 'Stop'
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Fail([string]$Message) {
    Write-Host ""
    Write-Host "[错误] $Message" -ForegroundColor Red
    exit 1
}

function Warn([string]$Message) {
    Write-Host "[警告] $Message" -ForegroundColor Yellow
}

function Info([string]$Message) {
    Write-Host $Message
}

function Read-Text([string]$Path) {
    return [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8)
}

function Write-Text([string]$Path, [string]$Text) {
    [IO.File]::WriteAllText($Path, $Text, $utf8NoBom)
}

function Replace-Once([string]$Path, [string]$Old, [string]$New, [string]$Label) {
    $text = Read-Text $Path
    if ($text.Contains($Old)) {
        Write-Text $Path ($text.Replace($Old, $New))
        return $true
    }
    Warn "$Label：未找到预期模板文本，已跳过该处替换（模板可能已被修改）"
    return $false
}

function Invoke-Native([string]$Exe, [string[]]$Arguments) {
    $oldEap = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $output = & $Exe @Arguments 2>&1 | Out-String
        $code = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $oldEap
    }
    return @{ ExitCode = $code; Output = $output }
}

# ---------- 定位模板根目录 ----------
$TemplateRoot = Split-Path -Parent $PSScriptRoot
$templateConfig = Join-Path (Join-Path $TemplateRoot 'openspec') 'config.yaml'
$templateSchema = Join-Path (Join-Path (Join-Path $TemplateRoot 'openspec') 'schemas') 'default-sdd\schema.yaml'
if (-not (Test-Path -LiteralPath $templateConfig) -or -not (Test-Path -LiteralPath $templateSchema)) {
    Fail "未找到模板结构，请确认脚本位于 spec-starter 模板的 scripts 目录下：$PSScriptRoot"
}

# ---------- 参数：缺失时交互补全 ----------
$interactive = $false
if ([string]::IsNullOrWhiteSpace($Name)) {
    $interactive = $true
    $Name = Read-Host "请输入项目名称（kebab-case，如 my-system）"
}
if ([string]::IsNullOrWhiteSpace($ParentPath)) {
    $interactive = $true
    $ParentPath = Read-Host "请输入放置路径（父目录，如 D:\codes）"
}
if ($interactive) {
    if ([string]::IsNullOrWhiteSpace($Description)) {
        $Description = Read-Host "请输入系统一句话描述（可留空）"
    }
    if ([string]::IsNullOrWhiteSpace($TechStack)) {
        $TechStack = Read-Host "请输入技术栈与部署约束（可留空）"
    }
}

$Name = $Name.Trim()
$Description = $Description.Trim()
$TechStack = $TechStack.Trim()
$ParentPath = $ParentPath.Trim().Trim('"')

# ---------- 校验 ----------
if ($Name -notmatch '^[a-z0-9][a-z0-9-]{0,49}$') {
    Fail "项目名称须为 kebab-case（小写字母、数字、连字符，以字母或数字开头，最长 50 字符），当前：$Name"
}
if ([string]::IsNullOrWhiteSpace($ParentPath)) {
    Fail "放置路径不能为空。"
}
if (-not [IO.Path]::IsPathRooted($ParentPath)) {
    $ParentPath = Join-Path (Get-Location).Path $ParentPath
}
$ParentPath = [IO.Path]::GetFullPath($ParentPath)
$Target = [IO.Path]::GetFullPath((Join-Path $ParentPath $Name))

$srcFull = [IO.Path]::GetFullPath($TemplateRoot).TrimEnd('\')
$targetFull = $Target.TrimEnd('\')
if ($targetFull -ieq $srcFull -or $targetFull.StartsWith($srcFull + '\', [StringComparison]::OrdinalIgnoreCase)) {
    Fail "目标目录不能位于模板目录内：$Target"
}

if (Test-Path -LiteralPath $Target) {
    if (-not (Test-Path -LiteralPath $Target -PathType Container)) {
        Fail "目标路径已存在且不是目录：$Target"
    }
    $existing = @(Get-ChildItem -LiteralPath $Target -Force -ErrorAction SilentlyContinue)
    if ($existing.Count -gt 0) {
        Fail "目标目录已存在且非空：$Target`n请更换项目名，或先手动清理该目录。"
    }
}

# ---------- 准备目录 ----------
if (-not (Test-Path -LiteralPath $ParentPath)) {
    New-Item -ItemType Directory -Path $ParentPath -Force | Out-Null
}
if (-not (Test-Path -LiteralPath $Target)) {
    New-Item -ItemType Directory -Path $Target | Out-Null
}

# ---------- 复制模板（排除噪声） ----------
$excludeDirs = @(
    (Join-Path $TemplateRoot '.git'),
    (Join-Path $TemplateRoot '.openidea'),
    (Join-Path $TemplateRoot 'node_modules'),
    (Join-Path $TemplateRoot 'scripts'),
    (Join-Path (Join-Path $TemplateRoot 'openspec') 'specs'),
    (Join-Path (Join-Path $TemplateRoot 'openspec') 'changes')
) | Where-Object { Test-Path -LiteralPath $_ }

$excludeFiles = @(Join-Path $TemplateRoot 'new-project.bat') | Where-Object { Test-Path -LiteralPath $_ }

$roboArgs = @($TemplateRoot, $Target, '/E', '/R:1', '/W:1', '/NFL', '/NDL', '/NJH', '/NJS', '/NP', '/XD') + @($excludeDirs)
if ($excludeFiles.Count -gt 0) {
    $roboArgs += @('/XF') + @($excludeFiles)
}

$robo = Invoke-Native 'robocopy' $roboArgs
if ($robo.ExitCode -ge 8) {
    Fail "复制模板失败（robocopy 退出码 $($robo.ExitCode)）：$($robo.Output.Trim())"
}

# ---------- 重建空的规格库与变更目录 ----------
$openspecDir = Join-Path $Target 'openspec'
$specsDir = Join-Path $openspecDir 'specs'
$changesDir = Join-Path $openspecDir 'changes'
$archiveDir = Join-Path $changesDir 'archive'
New-Item -ItemType Directory -Path $specsDir -Force | Out-Null
New-Item -ItemType Directory -Path $archiveDir -Force | Out-Null
Write-Text (Join-Path $specsDir '.gitkeep') ''
Write-Text (Join-Path $archiveDir '.gitkeep') ''

# ---------- 改造成新项目 ----------
$today = Get-Date -Format 'yyyy-MM-dd'
if ($Description) { $nameWithDesc = "${Name}（${Description}）" } else { $nameWithDesc = $Name }

$configPath = Join-Path $openspecDir 'config.yaml'
$configOldLine = '  本项目是围绕 OpenSpec CLI 的规格驱动开发脚手架/启动模板，可作为工程模板、原型模板与自定义规格存放地。'
$configNewLine = "  本项目是 ${nameWithDesc}，使用 OpenSpec 与 default-sdd 工作流进行规格驱动开发。"
[void](Replace-Once $configPath $configOldLine $configNewLine 'openspec/config.yaml')

if ($TechStack) {
    $techOldLine = '  技术栈与部署约束：[在此填写团队真实约束——后端框架、前端框架、数据库、docker/线上配置等；生成产物须遵守]。'
    $techNewLine = "  技术栈与部署约束：${TechStack}。生成产物须遵守。"
    [void](Replace-Once $configPath $techOldLine $techNewLine 'openspec/config.yaml')
}

$agentsPath = Join-Path $Target 'AGENTS.md'
if (Test-Path -LiteralPath $agentsPath) {
    [void](Replace-Once $agentsPath '# AGENTS.md — spec-starter 工程总纲' "# AGENTS.md — ${Name} 工程总纲" 'AGENTS.md')
    [void](Replace-Once $agentsPath '本项目是**围绕 OpenSpec CLI 的规格驱动开发脚手架/启动模板**：以 OpenSpec 为规格状态与校验引擎，本仓库提供中文工作流技能、自定义 schema、宪法与可复用资产。' "本项目是 **${nameWithDesc}**：以 OpenSpec 为规格状态与校验引擎，采用 default-sdd 工作流的规格驱动开发项目。" 'AGENTS.md')
}
else {
    Warn "未找到 AGENTS.md，已跳过改写。"
}

$readmePath = Join-Path $Target 'README.md'
if (Test-Path -LiteralPath $readmePath) {
    [void](Replace-Once $readmePath '# spec-starter' "# ${Name}" 'README.md')
    [void](Replace-Once $readmePath '一套**围绕 OpenSpec CLI 的规格驱动开发启动模板**。以 OpenSpec 为规格状态与校验引擎，本仓库提供中文工作流技能、自定义 schema、项目宪法与可复用资产，可作为**工程模板、原型模板与自定义规格存放地**，用来快速建立后续基于规格开发的项目。' "${nameWithDesc} — 基于 spec-starter 模板创建于 ${today}，采用 OpenSpec + default-sdd 工作流。" 'README.md')
}
else {
    Warn "未找到 README.md，已跳过改写。"
}

$constitutionPath = Join-Path $openspecDir 'constitution.md'
if (Test-Path -LiteralPath $constitutionPath) {
    [void](Replace-Once $constitutionPath '# 项目宪法（Constitution）' "# 项目宪法（Constitution）— ${Name}" 'openspec/constitution.md')
    [void](Replace-Once $constitutionPath '**版本**: 0.1.0（草案） | **批准日期**: 待定 | **最近修订**: 2026-12-15' "**版本**: 0.1.0（草案） | **批准日期**: 待定 | **最近修订**: ${today}" 'openspec/constitution.md')
}
else {
    Warn "未找到 openspec/constitution.md，已跳过改写。"
}

# ---------- OpenSpec 校验 ----------
$openspecOk = $null
if (Get-Command openspec -ErrorAction SilentlyContinue) {
    Push-Location $Target
    try {
        $check = Invoke-Native 'openspec' @('schema', 'validate', 'default-sdd')
        $openspecOk = ($check.ExitCode -eq 0)
    }
    finally {
        Pop-Location
    }
}
else {
    Warn "未检测到 openspec 命令。请先安装：npm install -g @fission-ai/openspec（需 Node >= 22.20）。"
}

# ---------- git 初始化 ----------
$gitState = 'skipped'
if (-not $NoGit) {
    if (Get-Command git -ErrorAction SilentlyContinue) {
        $init = Invoke-Native 'git' @('-C', $Target, 'init', '-q', '-b', 'main')
        if ($init.ExitCode -ne 0) {
            $init = Invoke-Native 'git' @('-C', $Target, 'init', '-q')
        }
        if ($init.ExitCode -ne 0) {
            Warn "git init 失败：$($init.Output.Trim())"
            $gitState = 'failed'
        }
        else {
            $add = Invoke-Native 'git' @('-C', $Target, 'add', '-A')
            $commit = Invoke-Native 'git' @('-C', $Target, 'commit', '-q', '-m', "chore: initialize ${Name} from spec-starter")
            if ($commit.ExitCode -eq 0) {
                $gitState = 'done'
            }
            else {
                Warn "初始提交失败（可能未配置 git user.name / user.email）。文件已就位，可稍后手动提交：$($commit.Output.Trim())"
                $gitState = 'failed'
            }
        }
    }
    else {
        Warn "未找到 git，已跳过仓库初始化。"
        $gitState = 'no-git'
    }
}

# ---------- 总结 ----------
Info ""
Info "=============================================="
Info "  项目已创建：${Target}"
Info "=============================================="
Info "  [完成] 复制模板（已排除 .git / .openidea / scripts / 模板自身规格库）"
Info "  [完成] 改写 openspec/config.yaml、AGENTS.md、README.md、openspec/constitution.md"
Info "  [完成] 重建空的 openspec/specs 与 openspec/changes/archive"
if ($gitState -eq 'done') { Info "  [完成] git init（main）并提交初始版本" }
elseif ($gitState -eq 'skipped') { Info "  [跳过] git 初始化（-NoGit）" }
elseif ($gitState -eq 'no-git') { Info "  [跳过] 未安装 git" }
else { Info "  [未完成] git 初始化/提交失败，见上方警告" }
if ($openspecOk -eq $true) { Info "  [完成] openspec schema validate default-sdd 通过" }
elseif ($openspecOk -eq $false) { Info "  [警告] openspec schema validate default-sdd 未通过，请检查" }
else { Info "  [跳过] 未检测到 openspec 命令" }
Info ""
Info "下一步："
$step = 1
if (-not $TechStack) {
    Info "  ${step}. 编辑 openspec/config.yaml 的 context，填写真实的技术栈与部署约束"
    $step++
}
Info "  ${step}. 编辑 openspec/constitution.md，补充附加约束并把状态改为「已批准」"
$step++
Info "  ${step}. 往 assets/engineering、assets/prototype 放入团队模板"
$step++
Info "  ${step}. 在新项目对 agent 说「提案：init-${Name}-spec」开始建立首个系统规格"
Info ""
exit 0