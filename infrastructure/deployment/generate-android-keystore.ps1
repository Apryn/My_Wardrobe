<#
.SYNOPSIS
  Generates a persistent 4096-bit Android release upload keystore locally (gitignored)
  and prints the Base64 string to store in GitHub Actions Secrets.

.NOTES
  NEVER commit upload-keystore.jks or key.properties to Git.
  Back up upload-keystore.jks in a password manager; losing it prevents in-place APK
  and Play Store updates.
#>

param(
  [string]$OutDir = "$PSScriptRoot\..\..\apps\mobile\android",
  [string]$Alias = "mywardrobe"
)

$ErrorActionPreference = "Stop"
$keystorePath = Join-Path (Resolve-Path $OutDir) "upload-keystore.jks"
$propsPath = Join-Path (Resolve-Path $OutDir) "key.properties"

if (Test-Path $keystorePath) {
  Write-Error "Keystore already exists at $keystorePath. Refusing to overwrite an existing signing key."
  exit 1
}

$keytool = Get-Command keytool -ErrorAction SilentlyContinue
if (-not $keytool) {
  Write-Error "keytool not found in PATH. Install JDK 17/21 or run from a terminal with JAVA_HOME/bin in PATH."
  exit 1
}

$pwSecure = Read-Host -Prompt "Enter a strong keystore & key password (min 12 chars)" -AsSecureString
$bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($pwSecure)
try {
  $password = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)
} finally {
  [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
}

if ($password.Length -lt 12) {
  Write-Error "Password must be at least 12 characters."
  exit 1
}

& keytool -genkeypair -v `
  -keystore $keystorePath `
  -storetype JKS `
  -keyalg RSA `
  -keysize 4096 `
  -validity 10000 `
  -alias $Alias `
  -storepass $password `
  -keypass $password `
  -dname "CN=My Wardrobe, OU=Mobile, O=My Wardrobe, L=Jakarta, S=DKI Jakarta, C=ID"

if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

@(
  "storeFile=$keystorePath"
  "storePassword=$password"
  "keyAlias=$Alias"
  "keyPassword=$password"
) | Set-Content -Path $propsPath -Encoding UTF8

$base64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes($keystorePath))
$b64Out = Join-Path $env:TEMP "my-wardrobe-keystore.base64.txt"
Set-Content -Path $b64Out -Value $base64 -NoNewline -Encoding ASCII

Write-Host ""
Write-Host "Keystore created (gitignored): $keystorePath" -ForegroundColor Green
Write-Host "Local Gradle config created (gitignored): $propsPath" -ForegroundColor Green
Write-Host "Base64 saved to temporary file: $b64Out" -ForegroundColor Cyan
Write-Host ""
Write-Host "Add these 4 Repository Secrets in GitHub -> Settings -> Secrets and variables -> Actions:"
Write-Host "  1. ANDROID_KEYSTORE_BASE64   = contents of $b64Out"
Write-Host "  2. ANDROID_KEYSTORE_PASSWORD = <your password>"
Write-Host "  3. ANDROID_KEY_ALIAS         = $Alias"
Write-Host "  4. ANDROID_KEY_PASSWORD      = <your password>"
Write-Host ""
Write-Host "Remember to delete $b64Out after pasting into GitHub Secrets."
