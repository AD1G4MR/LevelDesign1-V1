$ErrorActionPreference = 'Stop'
$parts = @(Get-ChildItem -LiteralPath $PSScriptRoot -Filter 'project.zip.part*' -File | Sort-Object Name)
if ($parts.Count -ne 4) { throw 'Expected 4 parts; download every part from the release.' }
$archive = Join-Path $PSScriptRoot 'project.zip'
$destination = Join-Path $PSScriptRoot 'project'
if (Test-Path -LiteralPath $archive) { throw 'project.zip already exists.' }
if (Test-Path -LiteralPath $destination) { throw 'The project folder already exists.' }
$output = [System.IO.File]::Open($archive, [System.IO.FileMode]::CreateNew)
try {
    foreach ($part in $parts) {
        $inputStream = $part.OpenRead()
        try { $inputStream.CopyTo($output) } finally { $inputStream.Dispose() }
    }
} finally { $output.Dispose() }
if ((Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash -ne 'ED814FD85B1B4165D9BC374086A2E5B06B561D7E17401F4108F3CDCF2AE655E0') {
    throw 'Archive checksum does not match; check your downloads.'
}
Add-Type -AssemblyName System.IO.Compression.FileSystem
[System.IO.Compression.ZipFile]::ExtractToDirectory($archive, $destination)
Write-Output "Project extracted to $destination"
