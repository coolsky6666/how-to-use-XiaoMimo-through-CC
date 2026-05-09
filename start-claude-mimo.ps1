$ErrorActionPreference = "Stop"

$Root = "E:\ai\litellm"
$DefaultWorkdir = "E:\ai"
$DefaultWorkdirFile = Join-Path $Root "claude-workdir.txt"
$LiteLLMCommand = Join-Path $Root "run-litellm-mimo.cmd"
$ClaudeExe = "C:\Users\23177\.local\bin\claude.exe"
$MasterKey = "sk-litellm-local"
$BaseUrl = "http://127.0.0.1:4000"
$Model = "claude-3-5-sonnet-20241022"

if (Test-Path -LiteralPath $DefaultWorkdirFile) {
    $fileValue = (Get-Content -LiteralPath $DefaultWorkdirFile -Raw).Trim()
    if ($fileValue) {
        $DefaultWorkdir = $fileValue
    }
}

function Test-LiteLLMReady {
    try {
        Invoke-RestMethod `
            -Uri "$BaseUrl/v1/models" `
            -Headers @{ Authorization = "Bearer $MasterKey" } `
            -Method Get `
            -TimeoutSec 3 `
            -ErrorAction Stop | Out-Null
        return $true
    } catch {
        return $false
    }
}

Write-Host ""
Write-Host "Default Claude working directory:"
Write-Host "  $DefaultWorkdir"
Write-Host ""
$inputWorkdir = Read-Host "Enter Claude working directory for this session, or press Enter to use default"

if ([string]::IsNullOrWhiteSpace($inputWorkdir)) {
    $ClaudeWorkdir = $DefaultWorkdir
} else {
    $ClaudeWorkdir = $inputWorkdir.Trim().Trim('"')
}

try {
    $ClaudeWorkdir = [System.IO.Path]::GetFullPath($ClaudeWorkdir)
} catch {
    Write-Host ""
    Write-Host "Invalid directory path:"
    Write-Host "  $ClaudeWorkdir"
    Write-Host $_.Exception.Message
    Read-Host "Press Enter to exit"
    exit 1
}

if (-not (Test-Path -LiteralPath $ClaudeWorkdir -PathType Container)) {
    Write-Host ""
    Write-Host "Directory does not exist:"
    Write-Host "  $ClaudeWorkdir"
    $create = Read-Host "Create it now? Type y to create, or press Enter to cancel"
    if ($create -eq "y") {
        New-Item -ItemType Directory -Force -LiteralPath $ClaudeWorkdir | Out-Null
    }
}

if (-not (Test-Path -LiteralPath $ClaudeWorkdir -PathType Container)) {
    Write-Host ""
    Write-Host "Claude working directory is not available. Cancelled."
    Read-Host "Press Enter to exit"
    exit 1
}

if (-not (Test-LiteLLMReady)) {
    Start-Process -FilePath "cmd.exe" -ArgumentList "/k `"$LiteLLMCommand`"" -WorkingDirectory $Root
}

Write-Host ""
Write-Host "Waiting for LiteLLM on $BaseUrl ..."
$ready = $false
for ($i = 1; $i -le 45; $i++) {
    if (Test-LiteLLMReady) {
        $ready = $true
        break
    }
    Start-Sleep -Seconds 2
}

if (-not $ready) {
    Write-Host ""
    Write-Host "LiteLLM did not become ready."
    Write-Host ""
    Write-Host "Recent LiteLLM log:"
    $logPath = Join-Path $Root "litellm.log"
    if (Test-Path -LiteralPath $logPath) {
        Get-Content -LiteralPath $logPath -Tail 80
    } else {
        Write-Host "litellm.log missing"
    }
    Read-Host "Press Enter to exit"
    exit 1
}

$env:ANTHROPIC_BASE_URL = $BaseUrl
$env:ANTHROPIC_AUTH_TOKEN = $MasterKey
$env:ANTHROPIC_MODEL = $Model
$env:CLAUDE_CODE_ENABLE_GATEWAY_MODEL_DISCOVERY = "1"
Remove-Item Env:ANTHROPIC_API_KEY -ErrorAction SilentlyContinue

Write-Host "LiteLLM is ready."
Write-Host "Claude working directory: $ClaudeWorkdir"
Set-Location -LiteralPath $ClaudeWorkdir

& $ClaudeExe --model $Model

Write-Host ""
Write-Host "Claude Code exited with code $LASTEXITCODE."
Read-Host "Press Enter to close"
exit $LASTEXITCODE
