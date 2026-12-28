# Run in your own PowerShell terminal, not in the restricted agent sandbox.
[CmdletBinding()]
param([switch]$CheckOnly)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$root = $PSScriptRoot

function Invoke-Git {
    param([string]$Repo, [string[]]$Arguments)
    & git -C $Repo @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "Git failed in $Repo (exit $LASTEXITCODE). Stop and inspect before retrying."
    }
}

# Explicitly reviewed source, documentation and synthetic test fixtures only.
# Infrastructure, secrets, local databases, generated private reports and dumps are excluded.
$repositories = @(
    @{
        Name = 'database'; Url = 'https://github.com/porlaaa/pharmaos-database.git'
        Message = 'Add company distribution and receipt-layer inventory schema'
        Paths = @('docs/database-dictionary.md', 'docs/database-erd.md', 'docs/database-gap-analysis.md', 'docs/erd/05-inventory.mmd', 'docs/erd/06-sales.mmd', 'functions/post.sql', 'migrations/local/001_tables.sql', 'migrations/local/002_relationships.sql', 'migrations/local/003_posting_and_policies.sql', 'schema.sql', 'scripts/build.py', 'scripts/model.txt', 'scripts/tables.json', 'tests/run.cjs', 'triggers/guards.sql', 'migrations/lot-pricing-candidate.sql', 'seeds/clean.sql', 'tests/lot-migration.cjs')
    },
    @{
        Name = 'backend'; Url = 'https://github.com/porlaaa/pharmaos-backend.git'
        Message = 'Implement company workflows, document receiving and lot pricing API'
        Paths = @('docs/api-reference.md', 'local.sql', 'openapi.json', 'pharmaos.postman_collection.json', 'scripts/local.cjs', 'scripts/setup.cjs', 'src/app.ts', 'src/catalog.ts', 'src/purchase.ts', 'src/sales.ts', 'src/stock.ts', 'src/vision.ts', 'src/workspace.ts', 'src/company.ts', 'test/clean.test.js', 'test/lot-pricing.test.js', 'test/receiving.test.js')
    },
    @{
        Name = 'frontend'; Url = 'https://github.com/porlaaa/pharmaos-frontend.git'
        Message = 'Improve role-aware workspaces, document receiving and POS pricing'
        Paths = @('e2e/flow.spec.ts', 'src/api.ts', 'src/dashboard.tsx', 'src/forms.tsx', 'src/main.tsx', 'src/navigation.ts', 'src/pos.tsx', 'src/registry.ts', 'src/style.css', 'src/utils.test.ts', 'src/utils.ts', 'src/work.tsx', 'vite.config.ts', 'e2e/clean.spec.ts', 'e2e/fixtures/supplier-document.xlsx', 'src/BatchReceiving.tsx', 'src/navigation.test.ts')
    },
    @{
        Name = 'mobile'; Url = 'https://github.com/porlaaa/pharmaos-mobile.git'
        Message = 'Align mobile management, scanner and receiving workflows with web'
        Paths = @('App.tsx', 'Management.tsx', 'README.md', 'SmartScanner.tsx', 'api.ts', 'build.mjs', 'routes.json', 'test/shared.cjs')
    },
    @{
        Name = '.'; Url = 'https://github.com/porlaaa/pharmaos.git'
        Message = 'Update PharmaOS submodules and developer handoff'
        Paths = @('README.md', 'dev.cjs', 'docs/MOBILE-PARITY-TH.md', 'docs/MOBILE-TABS-TH.md', 'docs/README.md', 'docs/HANDOFF-TH.md', 'start-local.ps1', 'start-mobile.ps1', 'docs/DOCUMENT-FIRST-LOT-PRICING-TH.md', 'docs/FRIEND-HANDOFF-PROMPT-TH.md', 'docs/MULTI-COMPANY-DISTRIBUTION-TH.md', 'docs/WORKSPACE-UX-TH.md', 'publish-handoff.ps1', 'database', 'backend', 'frontend', 'mobile')
    }
)

foreach ($repo in $repositories) {
    $dir = Join-Path $root $repo.Name
    Write-Host "`nChecking $($repo.Name)"
    if ((Invoke-Git $dir @('branch', '--show-current')) -ne 'main') { throw "Expected main in $dir" }
    if ((Invoke-Git $dir @('remote', 'get-url', 'origin')) -ne $repo.Url) { throw "Unexpected origin in $dir" }
    if ((Invoke-Git $dir @('remote', 'get-url', '--push', 'origin')) -ne $repo.Url) { throw "Unexpected push origin in $dir" }
    if (@(Invoke-Git $dir @('diff', '--cached', '--name-only')).Count -gt 0) { throw "Existing staged work in $dir. Review it separately before retrying." }
    $changed = @(
        Invoke-Git $dir @('diff', '--name-only', '--ignore-submodules=none', 'HEAD')
        Invoke-Git $dir @('ls-files', '--others', '--exclude-standard')
    ) | Sort-Object -Unique
    foreach ($path in $changed) {
        if ($path -cnotin $repo.Paths) { throw "Unexpected changed path in $dir : $path" }
        Write-Host "  $path"
    }
    Invoke-Git $dir @('diff', '--check')
    # No pull, rebase, force-push or automatic overwrite of remote work.
    Invoke-Git $dir @('fetch', 'origin', 'main')
    & git -C $dir merge-base --is-ancestor FETCH_HEAD HEAD
    if ($LASTEXITCODE -ne 0) { throw "Remote main is not an ancestor of local main in $dir. Review remote changes manually." }
    Write-Host 'Existing local commits not yet on origin/main (review before publishing):'
    Invoke-Git $dir @('log', '--oneline', 'FETCH_HEAD..HEAD')
}

if ($CheckOnly) { Write-Host 'Preflight passed; no commits or pushes made.'; return }
Write-Host "`nReview all listed changes and ensure they contain no credentials or real customer data."
if ((Read-Host 'Type PUBLISH to commit and push these five repositories') -cne 'PUBLISH') { Write-Host 'Cancelled.'; return }

foreach ($repo in $repositories) {
    $dir = Join-Path $root $repo.Name
    Write-Host "`nPublishing $($repo.Name)"
    Invoke-Git $dir (@('add', '--') + $repo.Paths)
    $staged = @(Invoke-Git $dir @('diff', '--cached', '--name-only'))
    foreach ($path in $staged) {
        if ($path -cnotin $repo.Paths) { throw "Unexpected staged path in $dir : $path" }
    }
    Invoke-Git $dir @('diff', '--cached', '--check')
    if ($staged.Count -gt 0) {
        Invoke-Git $dir @('diff', '--cached', '--stat')
        Invoke-Git $dir @('commit', '-m', $repo.Message)
    }
    Invoke-Git $dir @('push', 'origin', 'main')
    $sha = Invoke-Git $dir @('rev-parse', 'HEAD')
    $remoteLine = Invoke-Git $dir @('ls-remote', '--exit-code', 'origin', 'refs/heads/main')
    if (($remoteLine -split '\s+')[0] -ne $sha) { throw "Remote SHA mismatch in $dir" }
    Write-Host "Verified remote SHA: $sha"
}

Write-Host "`nAll repositories published and verified: https://github.com/porlaaa/pharmaos"
