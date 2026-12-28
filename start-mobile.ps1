param(
 [Parameter(Mandatory)][string]$PrivateIPv4,
 [Parameter(Mandatory)][string]$Certificate,
 [Parameter(Mandatory)][string]$PrivateKey,
 [switch]$Clean,
 [switch]$Demo
)
$ErrorActionPreference='Stop'
$certPath=(Resolve-Path -LiteralPath $Certificate).Path
$keyPath=(Resolve-Path -LiteralPath $PrivateKey).Path
try {
 $env:PHARMA_PHONE_IP=$PrivateIPv4
 $env:PHARMA_PHONE_CERT=$certPath
 $env:PHARMA_PHONE_KEY=$keyPath
 $env:VITE_API_BASE='/api/v1'
 if([Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners().Port | Where-Object {$_ -in 5173,3000,8443}){throw 'A demo port is busy. Preserve any existing session.'}
 if(-not (Test-Path "$PSScriptRoot/frontend/node_modules/@zxing/browser")){
 npm.cmd --prefix "$PSScriptRoot/frontend" ci --ignore-scripts --no-fund --no-audit
 if($LASTEXITCODE){throw 'Install failed'}
 }
 npm.cmd --prefix "$PSScriptRoot/frontend" run build
 if($LASTEXITCODE){throw 'Build failed'}
 & "$PSScriptRoot/start-local.ps1" -MobileHttps -Clean:$Clean -Demo:$Demo
} finally {
 Remove-Item Env:PHARMA_PHONE_IP,Env:PHARMA_PHONE_CERT,Env:PHARMA_PHONE_KEY,Env:VITE_API_BASE -ErrorAction SilentlyContinue
}
