#Requires -Version 7.0
[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Low')]
param(
    [Parameter(Mandatory = $true)]
    [string]$Repository,

    [ValidatePattern('^[A-Za-z0-9][A-Za-z0-9._-]*/[A-Za-z0-9][A-Za-z0-9._:@/+~-]*$')]
    [string]$LocalModel = 'winml-azureml-mai-code-1.1-flash-on-device/MAI-Code-1.1-Flash-On-Device',

    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
$targetRepository = (Resolve-Path -LiteralPath $Repository).Path
if (-not (Test-Path -LiteralPath $targetRepository -PathType Container) -or
    -not (Test-Path -LiteralPath (Join-Path $targetRepository '.git'))) {
    throw 'Repository must be a Git checkout with a .git file or directory.'
}

$githubDirectory = Join-Path $targetRepository '.github'
$targetAgents = Join-Path $githubDirectory 'agents'
foreach ($directory in @($githubDirectory, $targetAgents)) {
    if (Test-Path -LiteralPath $directory) {
        $item = Get-Item -LiteralPath $directory -Force
        if (-not $item.PSIsContainer) { throw 'An agent parent path exists as a file.' }
        if (($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) {
            throw 'Agent parent directories must not be symbolic links or junctions.'
        }
    }
}

$names = @(
    'hybrid-app-coordinator.agent.md',
    'hybrid-app-local-reader.agent.md',
    'hybrid-app-local-editor.agent.md'
)
$sourceDirectory = Join-Path $PSScriptRoot 'agents'
$available = @(Get-ChildItem -LiteralPath $sourceDirectory -Filter '*.agent.md' -File)
if ($available.Count -ne 3) { throw 'Expected exactly three authored agent profiles.' }

# Read and validate every source/target before creating directories or files.
$plan = foreach ($name in $names) {
    $source = Join-Path $sourceDirectory $name
    if (-not (Test-Path -LiteralPath $source -PathType Leaf)) { throw "Missing profile: $name" }
    $destination = Join-Path $targetAgents $name
    if (Test-Path -LiteralPath $destination) { throw "Refusing to overwrite: $name" }
    $text = [IO.File]::ReadAllText($source)
    if ($name -like '*-local-*') {
        if ([regex]::Matches($text, '(?m)^model: [^\r\n]+').Count -ne 1) {
            throw "Expected one model field: $name"
        }
        $text = [regex]::Replace($text, '(?m)^model: [^\r\n]+', "model: $LocalModel")
        if ($text -notmatch '(?m)^model-policy: required\r?$') { throw "Missing required model policy: $name" }
    }
    [pscustomobject]@{ Name = $name; Destination = $destination; Text = $text }
}

if ($DryRun -or -not $PSCmdlet.ShouldProcess($targetRepository, 'Create three repository-scoped App agent profiles')) {
    $plan | ForEach-Object { [pscustomobject]@{ Action = 'WouldCreate'; File = $_.Name; LocalModel = $LocalModel } }
    return
}

[void](New-Item -ItemType Directory -Path $targetAgents -Force)
$utf8 = [Text.UTF8Encoding]::new($false)
foreach ($entry in $plan) {
    # CreateNew also refuses a collision that appears after preflight.
    $stream = [IO.File]::Open($entry.Destination, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write)
    try {
        $bytes = $utf8.GetBytes($entry.Text)
        $stream.Write($bytes, 0, $bytes.Length)
    } finally {
        $stream.Dispose()
    }
    [pscustomobject]@{ Action = 'Created'; File = $entry.Name }
}
Write-Output 'Start a fresh App session and verify registration, model availability and actual worker routing.'
Write-Output 'No app settings, model packages, global instructions or Git commits were changed.'
