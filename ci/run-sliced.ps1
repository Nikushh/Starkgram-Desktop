# Run a build command for at most -Minutes, then kill its process tree and
# report complete=false (exit 0) so the workflow can checkpoint the cache
# and resume in the next slice / next run instead of losing hours of work
# to the 6h job limit. A command that finishes on its own reports
# complete=true and its real exit code is propagated.
param(
  [Parameter(Mandatory = $true)][int]$Minutes,
  [Parameter(Mandatory = $true)][string]$WorkingDirectory,
  [Parameter(Mandatory = $true)][string]$Command
)
# A pwsh (PS7) parent leaks its PSModulePath into the powershell 5.1 calls
# made by prepare.py, which then cannot load Get-FileHash / Expand-Archive.
# Unset it so 5.1 rebuilds its own default.
Remove-Item Env:PSModulePath -ErrorAction SilentlyContinue
# prepare.py stage lines must reach the log live, not sit in a pipe buffer.
$env:PYTHONUNBUFFERED = '1'
$proc = Start-Process cmd.exe -ArgumentList '/c', $Command `
  -WorkingDirectory $WorkingDirectory -NoNewWindow -PassThru
if ($proc.WaitForExit($Minutes * 60 * 1000)) {
  # complete=true only on real success: a code error must not look like a
  # finished slice to the chained resume job (it would skip the retry and
  # build on incomplete libraries).
  $state = if ($proc.ExitCode -eq 0) { 'true' } else { 'error' }
  "complete=$state" | Out-File -FilePath $env:GITHUB_OUTPUT -Append -Encoding utf8
  Write-Host "Slice finished on its own, exit code $($proc.ExitCode)"
  exit $proc.ExitCode
}
Write-Host "Slice budget of $Minutes minutes reached; killing process tree for checkpoint."
taskkill /PID $proc.Id /T /F | Out-Null
"complete=false" | Out-File -FilePath $env:GITHUB_OUTPUT -Append -Encoding utf8
exit 0
