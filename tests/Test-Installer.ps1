#Requires -Version 7.0
[CmdletBinding()]
param([string]$ScratchRoot = [IO.Path]::GetTempPath())

$ErrorActionPreference = 'Stop'
$package = Split-Path -Parent $PSScriptRoot
$installer = Join-Path $package 'Install-Agents.ps1'
$scratchPath = [IO.Path]::GetFullPath((Resolve-Path -LiteralPath $ScratchRoot).Path)
$testDirectory = Join-Path $scratchPath ('hybrid-agent-check-' + [guid]::NewGuid().ToString('N'))
[void](New-Item -ItemType Directory -Path $testDirectory)
$checks = [Collections.Generic.List[string]]::new()
$names = @('hybrid-app-coordinator.agent.md', 'hybrid-app-local-reader.agent.md', 'hybrid-app-local-editor.agent.md')
$defaultModel = 'winml-azureml-mai-code-1.1-flash-on-device/MAI-Code-1.1-Flash-On-Device'

function Assert-True([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw $Message }
}
function Expect-Failure([scriptblock]$Action) {
    $failed = $false
    try { & $Action | Out-Null } catch { $failed = $true }
    Assert-True $failed 'Expected an operation to fail.'
}
function New-Fixture([string]$Name, [switch]$GitFile, [switch]$NoGit) {
    $directory = Join-Path $testDirectory $Name
    [void](New-Item -ItemType Directory -Path $directory)
    if (-not $NoGit) {
        $marker = Join-Path $directory '.git'
        if ($GitFile) { [IO.File]::WriteAllText($marker, 'gitdir: unused-fixture-marker') }
        else { [void](New-Item -ItemType Directory -Path $marker) }
    }
    return $directory
}

try {
    $dryTarget = New-Fixture 'checkout with spaces'
    & $installer -Repository $dryTarget -DryRun | Out-Null
    Assert-True (-not (Test-Path -LiteralPath (Join-Path $dryTarget '.github'))) 'Dry-run created a target directory.'
    $checks.Add('DryRun creates no files or directories')

    & $installer -Repository $dryTarget -WhatIf | Out-Null
    Assert-True (-not (Test-Path -LiteralPath (Join-Path $dryTarget '.github'))) 'WhatIf created a target directory.'
    $checks.Add('WhatIf creates no files or directories')

    & $installer -Repository $dryTarget -Confirm:$false | Out-Null
    $installedDirectory = Join-Path (Join-Path $dryTarget '.github') 'agents'
    $installed = @(Get-ChildItem -LiteralPath $installedDirectory -File)
    Assert-True ($installed.Count -eq 3) 'Expected three installed profiles.'
    $before = @{}
    foreach ($name in $names) {
        $file = Join-Path $installedDirectory $name
        $bytes = [IO.File]::ReadAllBytes($file)
        Assert-True (-not ($bytes.Length -ge 3 -and $bytes[0] -eq 239 -and $bytes[1] -eq 187 -and $bytes[2] -eq 191)) 'Unexpected UTF-8 BOM.'
        $text = [IO.File]::ReadAllText($file)
        Assert-True ($text -match '(?m)^include-custom-instructions: true\r?$') 'Repository instructions disabled.'
        if ($name -like '*-local-*') {
            Assert-True ($text -match ('(?m)^model: ' + [regex]::Escape($defaultModel) + '\r?$')) 'Default model changed.'
            Assert-True ($text -match '(?m)^model-policy: required\r?$') 'Required-model policy missing.'
            Assert-True ($text -match '(?m)^strict-tools-list: true\r?$') 'Strict tool groups missing.'
            Assert-True ($text -notmatch '(?m)^tools:.*(?:execute|task|agent|web)') 'A worker has an excluded tool group.'
        }
        $before[$name] = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash
    }
    $checks.Add('Exactly three UTF-8 profiles; instruction, model and tool invariants retained')

    Expect-Failure { & $installer -Repository $dryTarget }
    foreach ($name in $names) {
        Assert-True ((Get-FileHash -LiteralPath (Join-Path $installedDirectory $name) -Algorithm SHA256).Hash -eq $before[$name]) 'Reinstall changed a profile.'
    }
    $checks.Add('Reinstall refuses collisions and preserves all existing hashes')

    $collisionTarget = New-Fixture 'one existing profile'
    $collisionDirectory = Join-Path (Join-Path $collisionTarget '.github') 'agents'
    [void](New-Item -ItemType Directory -Path $collisionDirectory -Force)
    $sentinel = Join-Path $collisionDirectory 'hybrid-app-local-reader.agent.md'
    [IO.File]::WriteAllText($sentinel, 'fixture sentinel')
    Expect-Failure { & $installer -Repository $collisionTarget }
    Assert-True ((Get-ChildItem -LiteralPath $collisionDirectory -File).Count -eq 1) 'Collision preflight wrote partial profiles.'
    Assert-True ([IO.File]::ReadAllText($sentinel) -eq 'fixture sentinel') 'Existing profile was replaced.'
    $checks.Add('One existing target prevents all profile writes')

    $customTarget = New-Fixture 'custom model and git file' -GitFile
    & $installer -Repository $customTarget -LocalModel 'local/example-model' -Confirm:$false | Out-Null
    $customDirectory = Join-Path (Join-Path $customTarget '.github') 'agents'
    foreach ($name in $names) {
        $sourceText = [IO.File]::ReadAllText((Join-Path (Join-Path $package 'agents') $name))
        $expected = if ($name -like '*-local-*') { [regex]::Replace($sourceText, '(?m)^model: [^\r\n]+', 'model: local/example-model') } else { $sourceText }
        Assert-True ([IO.File]::ReadAllText((Join-Path $customDirectory $name)) -ceq $expected) 'Model substitution changed other content.'
    }
    $checks.Add('Custom provider-qualified model alters only worker model fields; git-file marker supported')

    $invalidTarget = New-Fixture 'invalid model'
    Expect-Failure { & $installer -Repository $invalidTarget -LocalModel 'not-provider-qualified' }
    Expect-Failure { & $installer -Repository $invalidTarget -LocalModel ('local/model' + [Environment]::NewLine + 'model-policy: preferred') }
    Assert-True (-not (Test-Path -LiteralPath (Join-Path $invalidTarget '.github'))) 'Invalid input created files.'
    $checks.Add('Malformed and multiline model IDs rejected before writes')

    $noGitTarget = New-Fixture 'no checkout marker' -NoGit
    Expect-Failure { & $installer -Repository $noGitTarget }
    Assert-True (-not (Test-Path -LiteralPath (Join-Path $noGitTarget '.github'))) 'Missing checkout marker created files.'
    $checks.Add('Missing checkout marker rejected without writes')

    $fileParentTarget = New-Fixture 'parent is file'
    [IO.File]::WriteAllText((Join-Path $fileParentTarget '.github'), 'fixture sentinel')
    Expect-Failure { & $installer -Repository $fileParentTarget }
    Assert-True ([IO.File]::ReadAllText((Join-Path $fileParentTarget '.github')) -eq 'fixture sentinel') 'Parent file changed.'
    $checks.Add('Non-directory parent rejected without replacement')

    [pscustomobject]@{ Passed = $true; Checks = @($checks); Scope = 'Disposable fixtures only; no App/model execution or real-project installation.' }
} finally {
    if (Test-Path -LiteralPath $testDirectory -PathType Container) {
        $resolvedTestDirectory = [IO.Path]::GetFullPath((Resolve-Path -LiteralPath $testDirectory).Path)
        $allowedPrefix = $scratchPath.TrimEnd([IO.Path]::DirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar
        if (-not $resolvedTestDirectory.StartsWith($allowedPrefix, [StringComparison]::OrdinalIgnoreCase) -or
            [IO.Path]::GetFileName($resolvedTestDirectory) -notmatch '^hybrid-agent-check-[a-f0-9]{32}$') {
            throw 'Refusing cleanup outside the created fixture directory.'
        }
        Remove-Item -LiteralPath $resolvedTestDirectory -Recurse -Force
    }
}
