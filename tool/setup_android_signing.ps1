# One-time setup of the Android upload key (docs: 02-KeHoachPhatHanhStore.md, appendix A).
# Run it yourself in PowerShell from the repo root:
#   powershell -ExecutionPolicy Bypass -File tool\setup_android_signing.ps1
# It creates the keystore with a random password, writes android/key.properties,
# saves the password and path to .env, and stores the 3 GitHub secrets.
# The password never appears on screen or in a chat. Both files are git-ignored.
param(
    [string]$KeystorePath = "$env:USERPROFILE\keys\terp-upload.jks",
    [string]$Alias = 'upload'
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot

if (Test-Path $KeystorePath) {
    throw "$KeystorePath already exists. Never replace an upload key that is in use; pass -KeystorePath to make a new one."
}
$keytool = if ($env:JAVA_HOME -and (Test-Path "$env:JAVA_HOME\bin\keytool.exe")) { "$env:JAVA_HOME\bin\keytool.exe" }
           else { 'C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe' }
$google = Join-Path $root 'android\app\google-services.json'
if (-not (Test-Path $google)) { throw "Missing $google (Firebase Android config)." }

# 1. Keystore with a random 32-character password (store and key use the same one).
$chars = [char[]]'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789'
$bytes = New-Object byte[] 32
[Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
$password = -join ($bytes | ForEach-Object { $chars[$_ % $chars.Length] })

New-Item -ItemType Directory -Force (Split-Path $KeystorePath) | Out-Null
& $keytool -genkeypair -keystore $KeystorePath -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 `
    -alias $Alias -storepass $password -keypass $password -noprompt `
    -dname 'CN=T-ERP, OU=Mobile, O=Specom, L=Ho Chi Minh, C=VN' | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'keytool failed' }

# 2. android/key.properties for local release builds.
$storeFile = $KeystorePath -replace '\\', '/'
@"
storeFile=$storeFile
storePassword=$password
keyAlias=$Alias
keyPassword=$password
"@ | Set-Content -Encoding ascii (Join-Path $root 'android\key.properties')

# 3. .env (git-ignored): where the key is and its password.
$envFile = Join-Path $root '.env'
@"

# Android upload key (tool/setup_android_signing.ps1, $(Get-Date -Format yyyy-MM-dd))
ANDROID_KEYSTORE_PATH=$storeFile
ANDROID_KEY_ALIAS=$Alias
ANDROID_KEY_PASSWORD=$password
"@ | Add-Content -Encoding utf8 $envFile

# 4. GitHub secrets for .github/workflows/release.yml.
$ks64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes($KeystorePath))
$gs64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes($google))
if (Get-Command gh -ErrorAction SilentlyContinue) {
    Push-Location $root
    try {
        $ks64 | gh secret set ANDROID_KEYSTORE_BASE64
        $password | gh secret set ANDROID_KEY_PASSWORD
        $gs64 | gh secret set GOOGLE_SERVICES_JSON_BASE64
    } finally { Pop-Location }
} else {
    Write-Warning 'gh not found: set ANDROID_KEYSTORE_BASE64, ANDROID_KEY_PASSWORD, GOOGLE_SERVICES_JSON_BASE64 by hand.'
}

# 5. Public fingerprints (Play Console / Firebase may ask for them).
Write-Host "`nKeystore: $KeystorePath"
& $keytool -list -v -keystore $KeystorePath -alias $Alias -storepass $password |
    Select-String 'SHA1:|SHA256:' | ForEach-Object { Write-Host $_.Line.Trim() }
Write-Host @"

Done. Now:
 - Back up $KeystorePath and the ANDROID_KEY_PASSWORD line of .env to the company password manager.
 - Turn on Play App Signing when you create the app in Play Console.
"@
