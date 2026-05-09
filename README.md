# Claude Code + LiteLLM + Xiaomi MiMo on Windows

This repository records a working Windows setup for running Claude Code through LiteLLM with Xiaomi MiMo `mimo-v2.5-pro`.

The final path is:

```text
Claude Code -> LiteLLM http://127.0.0.1:4000 -> Xiaomi MiMo token-plan-cn OpenAI-compatible endpoint
```

## What Finally Worked

For `tp-...` Xiaomi MiMo Token Plan keys, the working upstream endpoint was:

```text
https://token-plan-cn.xiaomimimo.com/v1
```

The endpoint below returned `401 Invalid API Key` for the same key:

```text
https://api.xiaomimimo.com/v1/chat/completions
```

LiteLLM also needs this environment variable so Claude Code's Anthropic Messages requests are translated to OpenAI chat completions instead of OpenAI Responses API:

```text
LITELLM_USE_CHAT_COMPLETIONS_URL_FOR_ANTHROPIC_MESSAGES=true
```

Without it, LiteLLM may call an upstream `/responses` endpoint that Xiaomi MiMo does not support, causing an upstream `404 Not Found`.

## Files

- `config.example.yaml`: safe template for LiteLLM config. Copy it to `config.yaml` and paste your MiMo key locally.
- `run-litellm-mimo.cmd`: starts LiteLLM and writes logs to `litellm.log`.
- `start-claude-mimo.ps1`: starts Claude Code, waits for LiteLLM, and asks which working directory to open.
- `start-claude-mimo.cmd`: small wrapper for the PowerShell launcher.
- `claude-workdir.example.txt`: example default Claude Code working directory.
- `TROUBLESHOOTING.md`: issues encountered and fixes.

`config.yaml`, `litellm.log`, and `claude-workdir.txt` are intentionally ignored because they are local or secret-bearing files.

## Setup

1. Copy the example config:

```powershell
Copy-Item E:\ai\litellm\config.example.yaml E:\ai\litellm\config.yaml
```

2. Edit `config.yaml` and replace:

```text
PASTE_YOUR_MIMO_TOKEN_PLAN_KEY_HERE
```

with your Xiaomi MiMo `tp-...` key.

3. Optional: set the default Claude Code working directory:

```powershell
Copy-Item E:\ai\litellm\claude-workdir.example.txt E:\ai\litellm\claude-workdir.txt
notepad E:\ai\litellm\claude-workdir.txt
```

4. Create or update a desktop shortcut pointing to:

```text
powershell.exe
```

with arguments:

```text
-NoProfile -NoExit -ExecutionPolicy Bypass -File "E:\ai\litellm\start-claude-mimo.ps1"
```

5. Double-click the shortcut.

The launcher asks for the Claude Code working directory. Press Enter to use the default, or paste a directory path for this session.

## Verification

Check LiteLLM models:

```powershell
Invoke-RestMethod `
  -Uri "http://127.0.0.1:4000/v1/models" `
  -Headers @{ Authorization = "Bearer sk-litellm-local" } `
  -Method Get
```

Expected model ids:

```text
mimo-v2.5-pro
claude-3-5-sonnet-20241022
```

Check Claude Code through LiteLLM:

```powershell
$env:ANTHROPIC_BASE_URL = "http://127.0.0.1:4000"
$env:ANTHROPIC_AUTH_TOKEN = "sk-litellm-local"
$env:ANTHROPIC_MODEL = "claude-3-5-sonnet-20241022"
$env:CLAUDE_CODE_ENABLE_GATEWAY_MODEL_DISCOVERY = "1"
Remove-Item Env:ANTHROPIC_API_KEY -ErrorAction SilentlyContinue
claude --model claude-3-5-sonnet-20241022 --print "hi"
```

Expected result: Claude Code prints a normal reply.

## Security Note

Do not commit `config.yaml` with a real API key. This repo keeps only `config.example.yaml`.
