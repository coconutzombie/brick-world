# Stop hook: reminds Claude when changes aren't committed and pushed to the Pi (brick.lan) yet.
# Exit 0 = fine to stop. Exit 2 = message on stderr goes back to Claude.
$msg = "Changes aren't on brick.lan yet. If they work, commit and push to pi (and origin). If they're not ready, tell the user why."

# 1. Never loop: if this stop already came from this hook, let it stop.
$raw = [Console]::In.ReadToEnd()
$data = $null
try { if ($raw) { $data = $raw | ConvertFrom-Json } } catch {}
if ($data -and $data.stop_hook_active -eq $true) { exit 0 }

# 2. Run git in this project (the folder above .claude).
Set-Location (Split-Path (Split-Path $PSScriptRoot))
$git = (Get-Command git -ErrorAction SilentlyContinue).Source
if (-not $git) { $git = Join-Path $env:LOCALAPPDATA 'Programs\Git\cmd\git.exe' }
if (-not (Test-Path $git)) { exit 0 }   # no git: nothing we can check

function Test-Ref($ref) { & $git rev-parse --verify --quiet $ref *> $null; return $LASTEXITCODE -eq 0 }
function Get-Ahead($ref) { return [int](& $git rev-list --count "$ref..main" 2> $null) }

# 3. Uncommitted changes?
if (& $git status --porcelain) { [Console]::Error.WriteLine($msg); exit 2 }

# 4. If the Pi was never pushed to, that's all we can check.
if (-not (Test-Ref 'refs/remotes/pi/main')) { exit 0 }

# 5. Commits on main that the Pi (or GitHub) doesn't have yet?
if ((Get-Ahead 'pi/main') -gt 0) { [Console]::Error.WriteLine($msg); exit 2 }
& $git remote get-url origin *> $null
if ($LASTEXITCODE -eq 0) {
  if (-not (Test-Ref 'refs/remotes/origin/main') -or (Get-Ahead 'origin/main') -gt 0) { [Console]::Error.WriteLine($msg); exit 2 }
}
exit 0
