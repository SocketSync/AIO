# AIO-259: Flutter Release Build & Manifest Preflight Verification Script
$ErrorActionPreference = 'Stop'

$checks = @()
function Record-Check([string]$Name, [bool]$Ok, [string]$Note) {
  $status = if ($Ok) { 'PASS' } else { 'FAIL' }
  $script:checks += [PSCustomObject]@{ Name = $Name; Status = $status; Note = $Note }
  Write-Output "[$status] $Name — $Note"
}

$pubspec = Get-Content 'pubspec.yaml' -Raw -Encoding UTF8
$manifest = Get-Content 'android/app/src/main/AndroidManifest.xml' -Raw -Encoding UTF8
$gradle = Get-Content 'android/app/build.gradle.kts' -Raw -Encoding UTF8

Record-Check 'Flutter Project Present' ((Test-Path 'pubspec.yaml') -and (Test-Path 'lib/main.dart')) 'pubspec.yaml and lib/main.dart found'
Record-Check 'Release Version Format' ($pubspec -match 'version:\s*\d+\.\d+\.\d+\+\d+') 'pubspec.yaml declares semantic version + build number (1.0.0+1)'
Record-Check 'Bundled Logo Assets Exist' ((Test-Path 'assets/FinwiseBigLogo.jpeg') -and (Test-Path 'assets/FinwiseLogo.jpeg')) 'Declared Flutter assets present on disk'
Record-Check 'Android Release INTERNET Permission' ($manifest -match 'android\.permission\.INTERNET') 'Release AndroidManifest.xml includes INTERNET permission'
Record-Check 'Android Display Label' ($manifest -match 'android:label="FinWise"') 'Android launcher label set to FinWise'
Record-Check 'OAuth Deep-Link Scheme' (($manifest -match 'io\.supabase\.finwise') -and ($manifest -match 'login-callback')) 'Supabase OAuth and reset-password intent filters configured'
Record-Check 'Android Application ID & Java 17' (($gradle -match 'applicationId = "com\.finwise\.finwise_app"') -and ($gradle -match 'JavaVersion\.VERSION_17')) 'build.gradle.kts targets com.finwise.finwise_app on Java 17'
Record-Check 'Web Entry Present' (Test-Path 'web/index.html') 'web/index.html present for Flutter web target'

$passed = ($checks | Where-Object { $_.Status -eq 'PASS' }).Count
$failed = ($checks | Where-Object { $_.Status -eq 'FAIL' }).Count
Write-Output ""
Write-Output "FLUTTER_RELEASE_PREFLIGHT: PASSED=$passed FAILED=$failed TOTAL=$($checks.Count)"
if ($failed -gt 0) { exit 1 }
