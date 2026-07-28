$ErrorActionPreference = "Stop"

$RootDir = Split-Path -Parent $PSScriptRoot
$KeyDir = Join-Path $RootDir ".lab-keys"
$KeyFile = Join-Path $KeyDir "ansible"

New-Item -ItemType Directory -Force -Path $KeyDir | Out-Null

if ((Test-Path $KeyFile) -or (Test-Path "$KeyFile.pub")) {
    Write-Host "Lab key already exists: $KeyFile"
    exit 0
}

$sshKeygen = Get-Command ssh-keygen -ErrorAction Stop
& $sshKeygen.Source -t ed25519 -a 64 -N '""' -C "linux-vm-ansible-lab" -f $KeyFile

if ($LASTEXITCODE -ne 0) {
    throw "ssh-keygen failed with exit code $LASTEXITCODE"
}

Write-Host "Created lab-only SSH key at $KeyFile"
