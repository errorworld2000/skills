#requires -Version 7.2
[CmdletBinding()]
param([switch]$Check)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$groups = @('matt', 'blender', 'custom') | ForEach-Object { Join-Path $root $_ }
$skills = @{}
foreach ($group in $groups) {
    foreach ($dir in Get-ChildItem -LiteralPath $group -Directory -Force) {
        if ($dir.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw "Unexpected link: $dir" }
        $name = $dir.Name
        $file = Join-Path $dir.FullName 'SKILL.md'
        if ($name -notmatch '^[a-z0-9][a-z0-9-]*$' -or $skills.ContainsKey($name)) {
            throw "Invalid or duplicate skill: $name"
        }
        $text = Get-Content -LiteralPath $file -Raw
        if ($text -notmatch '(?s)\A---\r?\n(.+?)\r?\n---(?:\r?\n|$)') { throw "Missing frontmatter: $file" }
        $header = $Matches[1]
        if ($header -cnotmatch "(?m)^name: +$name\s*$" -or $header -notmatch '(?m)^description: +\S') {
            throw "Check name and description: $file"
        }
        $skills[$name] = $dir.FullName
    }
}
if (!$skills.Count) { throw 'No skills found' }

$manifest = Join-Path $HOME '.gemini/config/skills.json'
$expected = @{ entries = @($groups | ForEach-Object { @{ path = $_.Replace('\', '/') } }) }
$create = !(Test-Path -LiteralPath $manifest)
if (!$create) {
    $config = Get-Content -LiteralPath $manifest -Raw | ConvertFrom-Json
    foreach ($entry in $expected.entries) {
        if (!($config.entries | Where-Object { $_.path -eq $entry.path -and !$_.include_only -and !$_.exclude })) {
            throw "Preserving existing $manifest. Add an entry for $($entry.path) manually."
        }
    }
    if ($config.exclude) { throw "Check exclusions in $manifest" }
} elseif ($Check) { throw "Missing $manifest" }

$pending = @{}
foreach ($app in '.agents', '.claude') {
    $base = Join-Path $HOME "$app/skills"
    foreach ($name in $skills.Keys) {
        $path = Join-Path $base $name
        $target = $skills[$name]
        $item = Get-Item -LiteralPath $path -Force -ErrorAction SilentlyContinue
        if (!$item) {
            if ($Check) { throw "Missing $path" }
            $pending[$path] = $target
        } elseif ($item.LinkType -notin 'Junction','SymbolicLink' -or $item.ResolveLinkTarget($true).FullName -ne $target) {
            throw "Refusing to overwrite $path"
        }
    }
}

foreach ($path in $pending.Keys) {
    [IO.Directory]::CreateDirectory((Split-Path -Parent $path)) | Out-Null
    New-Item -ItemType Junction -Path $path -Target $pending[$path] | Out-Null
}
if ($create) {
    [IO.Directory]::CreateDirectory((Split-Path -Parent $manifest)) | Out-Null
    $expected | ConvertTo-Json -Depth 4 | Out-File -LiteralPath $manifest -NoClobber -Encoding utf8
}
foreach ($name in $skills.Keys) {
    $source = Get-FileHash -LiteralPath (Join-Path $skills[$name] 'SKILL.md')
    foreach ($app in '.agents', '.claude') {
        $file = Join-Path $HOME "$app/skills/$name/SKILL.md"
        if ((Get-FileHash -LiteralPath $file).Hash -ne $source.Hash) { throw "Content mismatch: $file" }
    }
}
"Verified $($skills.Count) skills, $($pending.Count) new links. Antigravity: $manifest"
