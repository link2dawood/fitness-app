param(
    [string]$Bundle = "$PSScriptRoot/../build/app/outputs/bundle/release/app-release.aab",
    # Public fingerprint of the existing local upload key. Compare with Play Console.
    [string]$UploadSha256 = '42FA5985D1A832882DEC9D06D0D16CBE80DE621535AB3B9F5A040F96F5B2D638'
)

$ErrorActionPreference = 'Stop'
$artifact = Get-Item -LiteralPath $Bundle
$expected = $UploadSha256 -replace '[:\s]', ''
if ($expected -notmatch '^[a-fA-F0-9]{64}$') {
    throw 'Expected a SHA-256 upload certificate fingerprint.'
}

$verification = & jarsigner '-J-Duser.language=en' -verify $artifact.FullName
if ($LASTEXITCODE -ne 0 -or -not ($verification -match '^jar verified\.') -or
    ($verification -match 'unsigned entries|treated as unsigned|has expired')) {
    throw 'Bundle signature verification failed. Inspect jarsigner -verify output.'
}
if ($verification -match 'internal inconsistencies') {
    Write-Warning 'JarFile and JarInputStream differ. Review jarsigner -verify output before submission.'
}
$certificates = & keytool '-J-Duser.language=en' -printcert -jarfile $artifact.FullName
if ($LASTEXITCODE -ne 0) { throw 'Could not read the bundle certificate.' }
$signers = @($certificates | Select-String 'SHA256:\s*([A-Fa-f0-9:]+)')
if ($signers.Count -ne 1 -or
    ($signers[0].Matches[0].Groups[1].Value -replace ':', '') -ne $expected) {
    throw 'Unexpected upload certificate. Check the Play Console upload key before proceeding.'
}
Write-Output "Verified bundle signature and upload certificate $expected"
Get-FileHash -LiteralPath $artifact.FullName -Algorithm SHA256 | Select-Object -ExpandProperty Hash
