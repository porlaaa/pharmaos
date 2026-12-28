param([switch]$MobileHttps,[switch]$Clean,[switch]$Demo)
$ErrorActionPreference='Stop'
if ($Clean -and $Demo) { throw 'Choose either Clean or Demo, not both.' }
$useClean=-not $Demo
Push-Location $PSScriptRoot
try {
  # Check before building or asking for a new password. Never stop an existing demo.
  $listeners = [Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners()
  $busy = @($listeners | Where-Object {
    $_.Port -in 5173,3000 -and $_.Address.ToString() -in '127.0.0.1','0.0.0.0','::'
  } | Select-Object -ExpandProperty Port -Unique)
  if ($busy.Count) {
    if ($useClean) { throw 'An existing session is running. Open it or stop it before creating a new clean onboarding session. No data was changed.' }
    $url = 'http://127.0.0.1:5173'
    if ($busy.Count -eq 2) {
      try {
        $page = Invoke-WebRequest -UseBasicParsing -Uri $url -TimeoutSec 3 -MaximumRedirection 0
        $health = Invoke-RestMethod -Uri "$url/api/v1/health/ready" -TimeoutSec 3 -MaximumRedirection 0
        if ($page.Content -match '<title>PharmaOS' -and $health.status -eq 'ready') {
          Write-Host "PharmaOS is already running: $url"
          Write-Host 'Sign in with your existing demo password. No new database was started.'
          return
        }
      } catch {
        # A port may belong to another service or the demo may still be starting.
      }
    }
    throw "Local port(s) in use: $($busy -join ', '). Check the running services and retry."
  }
  foreach($folder in 'backend','frontend'){
    if(-not (Test-Path "$folder/node_modules")) {
      npm.cmd ci --prefix $folder --no-fund --no-audit --ignore-scripts
      if($LASTEXITCODE){throw "Dependency installation failed in $folder"}
    }
  }
  npm.cmd --prefix backend run build
  if($LASTEXITCODE){throw 'Backend build failed'}
  $secret=Read-Host 'New local administrator password (12 or more characters, max 72 UTF-8 bytes)' -AsSecureString
  $env:DEMO_PASSWORD=[System.Net.NetworkCredential]::new('', $secret).Password
  $launchArgs=@()
  if ($MobileHttps) { $launchArgs += '--mobile-https' }
  if ($useClean) { $launchArgs += '--clean' }
  node dev.cjs @launchArgs
  if ($LASTEXITCODE) { throw 'PharmaOS demo exited with an error.' }
} finally {
  Remove-Item Env:DEMO_PASSWORD -ErrorAction SilentlyContinue
  Pop-Location
}
