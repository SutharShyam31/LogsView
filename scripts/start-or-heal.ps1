# Idempotent launcher for LogsView.
# - If port 5050 is already listening, exits 0 (does nothing).
# - Otherwise, launches the Flask app via waitress in the background.
# Designed to be triggered by Windows Task Scheduler on logon AND periodically.

$ErrorActionPreference = "Stop"
$PROJECT_DIR = "C:\Users\shyam.sutahr\Documents\Project\logsview"
$PYTHON      = Join-Path $PROJECT_DIR ".venv\Scripts\python.exe"
$APP         = "app.py"
$OUT_LOG     = Join-Path $PROJECT_DIR "logsview.out.log"
$ERR_LOG     = Join-Path $PROJECT_DIR "logsview.err.log"
$PORT        = 5050

if (Get-NetTCPConnection -LocalPort $PORT -State Listen -ErrorAction SilentlyContinue) {
  exit 0  # already up
}

if (-not (Test-Path $PYTHON)) {
  Write-Error "Python not found at $PYTHON"
  exit 1
}

Start-Process -FilePath $PYTHON `
  -ArgumentList $APP `
  -WorkingDirectory $PROJECT_DIR `
  -RedirectStandardOutput $OUT_LOG `
  -RedirectStandardError $ERR_LOG `
  -WindowStyle Hidden | Out-Null

for ($i = 0; $i -lt 20; $i++) {
  Start-Sleep -Milliseconds 500
  if (Get-NetTCPConnection -LocalPort $PORT -State Listen -ErrorAction SilentlyContinue) {
    exit 0
  }
}

Write-Error "LogsView failed to bind $PORT within 10s. See $ERR_LOG"
exit 1
