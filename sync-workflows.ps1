param(
  [string]$Message = ""
)

$ErrorActionPreference = 'Stop'
$src = 'C:\Users\mlyon\OneDrive - Entertainment Retail Enterprises\Work Flows'
$repo = 'C:\Users\mlyon\git\alteryx_workflows'

if (-not (Test-Path -LiteralPath $src)) {
  throw "Source folder not found: $src"
}

$srcFiles = Get-ChildItem -LiteralPath $src -File | Where-Object { $_.Extension -in '.yxmd','.yxmc','.yxwz','.yxwg' }
$srcNames = @($srcFiles | ForEach-Object { $_.Name })

foreach ($f in $srcFiles) {
  Copy-Item -LiteralPath $f.FullName -Destination (Join-Path $repo $f.Name) -Force
}

$repoWorkflows = Get-ChildItem -LiteralPath $repo -File | Where-Object { $_.Extension -in '.yxmd','.yxmc','.yxwz','.yxwg' }
foreach ($rf in $repoWorkflows) {
  if ($srcNames -notcontains $rf.Name) {
    Remove-Item -LiteralPath $rf.FullName -Force
  }
}

Set-Location -LiteralPath $repo
git add -A

$status = git status --porcelain
if (-not $status) {
  Write-Output "No workflow changes to commit."
  exit 0
}

if (-not $Message) {
  $Message = "Sync Alteryx workflows ($(Get-Date -Format 'yyyy-MM-dd HH:mm'))"
}

git commit -m $Message
git push origin main
