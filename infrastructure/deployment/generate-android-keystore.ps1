<#
.SYNOPSIS
  Generates a persistent 4096-bit Android release upload keystore locally (gitignored)
  and exports its Base64 payload for GitHub Actions Secrets.

.DESCRIPTION
  Uses JDK `keytool` when available, or falls back to Windows .NET 4.8+ PKCS#12
  certificate generation (supported natively by JDK 17/21 and Android Gradle Plugin).

.NOTES
  NEVER commit upload-keystore.jks or key.properties to Git.
  Back up upload-keystore.jks and key.properties in a password manager; losing them
  prevents future in-place APK and Play Store updates.
#>

param(
  [string]$OutDir = "$PSScriptRoot\..\..\apps\mobile\android",
  [string]$Alias = "mywardrobe",
  [switch]$NonInteractive
)

$ErrorActionPreference = "Stop"
$resolvedOutDir = (Resolve-Path $OutDir).Path
$keystorePath = Join-Path $resolvedOutDir "upload-keystore.jks"
$propsPath = Join-Path $resolvedOutDir "key.properties"

if (Test-Path $keystorePath) {
  Write-Error "Keystore already exists at $keystorePath. Refusing to overwrite an existing signing key."
  exit 1
}

if ($NonInteractive) {
  $chars = "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789"
  $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
  $buf = New-Object byte[] 24
  $rng.GetBytes($buf)
  $rng.Dispose()
  $password = -join ($buf | ForEach-Object { $chars[$_ % $chars.Length] })
} else {
  $pwSecure = Read-Host -Prompt "Enter a strong keystore & key password (min 12 chars)" -AsSecureString
  $bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($pwSecure)
  try {
    $password = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)
  } finally {
    [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
  }
}

if ($password.Length -lt 12) {
  Write-Error "Password must be at least 12 characters."
  exit 1
}

$keytool = Get-Command keytool -ErrorAction SilentlyContinue
if ($keytool) {
  & keytool -genkeypair -v `
    -keystore $keystorePath `
    -storetype PKCS12 `
    -keyalg RSA `
    -keysize 4096 `
    -validity 10000 `
    -alias $Alias `
    -storepass $password `
    -keypass $password `
    -dname "CN=My Wardrobe, OU=Mobile, O=My Wardrobe, L=Jakarta, S=DKI Jakarta, C=ID"
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
} else {
  $rsa = [System.Security.Cryptography.RSA]::Create(4096)
  try {
    $req = New-Object System.Security.Cryptography.X509Certificates.CertificateRequest(
      "CN=My Wardrobe, OU=Mobile, O=My Wardrobe, L=Jakarta, S=DKI Jakarta, C=ID",
      $rsa,
      [System.Security.Cryptography.HashAlgorithmName]::SHA256,
      [System.Security.Cryptography.RSASignaturePadding]::Pkcs1
    )
    $now = [DateTimeOffset]::UtcNow
    $cert = $req.CreateSelfSigned($now.AddDays(-1), $now.AddYears(25))
    try {
      $cert.FriendlyName = $Alias
      $pkcs12Bytes = $cert.Export(
        [System.Security.Cryptography.X509Certificates.X509ContentType]::Pkcs12,
        $password
      )
      [System.IO.File]::WriteAllBytes($keystorePath, $pkcs12Bytes)
    } finally {
      $cert.Dispose()
    }
  } finally {
    $rsa.Dispose()
  }
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$propsContent = @(
  "storeFile=upload-keystore.jks"
  "storePassword=$password"
  "keyAlias=$Alias"
  "keyPassword=$password"
) -join "`n"
[System.IO.File]::WriteAllText($propsPath, $propsContent + "`n", $utf8NoBom)

$base64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes($keystorePath))
$b64Out = Join-Path $env:TEMP "my-wardrobe-keystore.base64.txt"
[System.IO.File]::WriteAllText($b64Out, $base64, $utf8NoBom)

Write-Host ""
Write-Host "Keystore created (gitignored): $keystorePath" -ForegroundColor Green
Write-Host "Local Gradle config created (gitignored): $propsPath" -ForegroundColor Green
Write-Host "Base64 saved to temporary file: $b64Out" -ForegroundColor Cyan
Write-Host ""
Write-Host "Add these 4 Repository Secrets in GitHub -> Settings -> Secrets and variables -> Actions:"
Write-Host "  1. ANDROID_KEYSTORE_BASE64   = contents of $b64Out"
Write-Host "  2. ANDROID_KEYSTORE_PASSWORD = storePassword from $propsPath"
Write-Host "  3. ANDROID_KEY_ALIAS         = $Alias"
Write-Host "  4. ANDROID_KEY_PASSWORD      = keyPassword from $propsPath"
Write-Host ""
Write-Host "Remember to back up upload-keystore.jks & key.properties safely and delete $b64Out after saving to GitHub Secrets."
