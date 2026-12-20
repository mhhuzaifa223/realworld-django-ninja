# One command stops every agent.
#   .\scripts\kill-switch.ps1          -> stop all agents
#   .\scripts\kill-switch.ps1 -Resume  -> allow agents again
param([switch]$Resume, [string]$Repo = "mhhuzaifa223/realworld-django-ninja")
$sw = [Diagnostics.Stopwatch]::StartNew()
if ($Resume) {
  gh variable set AGENTS_ENABLED --body true --repo $Repo
  Write-Host "Agents enabled."; exit 0
}
# 1. no new agent run can start
gh variable set AGENTS_ENABLED --body false --repo $Repo
# 2. cancel the ones already running or waiting
foreach ($wf in "claude.yml","claude-code-review.yml","auto-fix.yml") {
  foreach ($st in "in_progress","queued") {
    $ids = gh run list --repo $Repo --workflow $wf --status $st --json databaseId --jq ".[].databaseId"
    foreach ($id in $ids) { if ($id) { gh run cancel $id --repo $Repo } }
  }
}
$sw.Stop()
Write-Host ("All agents stopped in {0:N1} seconds." -f $sw.Elapsed.TotalSeconds)
