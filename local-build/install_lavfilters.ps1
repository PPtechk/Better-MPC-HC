# Copies the official x64 release of LAV Filters to the given folder.
# The zip is downloaded once to local-build\cache, its checksum is verified every time.
param([Parameter(Mandatory = $true)][string]$Destination)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$version = '0.83'
$sha256  = '0126982f47157bb86a6dbb43c4f332f7f98beba9ad552c19b65f9db2e7d4f186'
$url     = "https://github.com/Nevcairiel/LAVFilters/releases/download/$version/LAVFilters-$version-x64.zip"

$cache = Join-Path $PSScriptRoot 'cache'
$zip   = Join-Path $cache "LAVFilters-$version-x64.zip"
$files = Join-Path $cache "LAVFilters-$version-x64"

New-Item -ItemType Directory -Force $cache | Out-Null
if (-not (Test-Path $zip)) {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $zip
}
if ((Get-FileHash $zip -Algorithm SHA256).Hash -ne $sha256) {
    Remove-Item $zip
    throw "Wrong checksum: $zip"
}

Expand-Archive -Path $zip -DestinationPath $files -Force
foreach ($pattern in '*.ax', '*.dll', '*.manifest') {
    Copy-Item (Join-Path $files $pattern) $Destination -Force
}
Write-Output "LAV Filters $version copied to $Destination"
