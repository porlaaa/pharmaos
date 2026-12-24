$ErrorActionPreference = 'Stop'
function Invoke-PharmaNpm {
    npm.cmd @args
    if ($LASTEXITCODE) { throw "npm failed: $args" }
}
Push-Location $PSScriptRoot
try {
    foreach ($part in 'database','backend','frontend') {
        if (!(Test-Path "$part/package-lock.json")) { throw 'Run git submodule update --init --recursive first' }
        Invoke-PharmaNpm --prefix $part ci --ignore-scripts --no-audit --no-fund
    }
    Invoke-PharmaNpm --prefix database test
    foreach ($task in 'lint','typecheck','test','spec') { Invoke-PharmaNpm --prefix backend run $task }
    foreach ($task in 'lint','typecheck','test','build','e2e') { Invoke-PharmaNpm --prefix frontend run $task }
} finally { Pop-Location }
