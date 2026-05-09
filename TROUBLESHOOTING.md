# Troubleshooting Notes

These are the concrete issues encountered while wiring Claude Code, LiteLLM, and Xiaomi MiMo on Windows.

## 1. Xiaomi Direct Call Returned 401

Symptom:

```text
POST https://api.xiaomimimo.com/v1/chat/completions
HTTP 401
Invalid API Key
```

Cause:

The key was a `tp-...` Token Plan key. It did not work against `api.xiaomimimo.com`.

Fix:

Use the Token Plan China endpoint:

```text
https://token-plan-cn.xiaomimimo.com/v1
```

Both `api-key` and `Authorization: Bearer ...` worked against this endpoint in Python tests.

## 2. LiteLLM `/v1/messages` Returned 404

Symptom:

```text
POST http://127.0.0.1:4000/v1/messages
HTTP 404
openresty
```

Cause:

LiteLLM routed Anthropic Messages to the OpenAI Responses API path. Xiaomi MiMo's OpenAI-compatible endpoint supported chat completions, not the Responses API.

Fix:

Start LiteLLM with:

```text
LITELLM_USE_CHAT_COMPLETIONS_URL_FOR_ANTHROPIC_MESSAGES=true
```

The provided `run-litellm-mimo.cmd` sets this automatically.

## 3. LiteLLM Window Looked Blank

Symptom:

The `LiteLLM MiMo` window opened but showed a black blank screen.

Cause:

The initial launcher redirected all LiteLLM output to `litellm.log`, so the console had no visible output.

Fix:

`run-litellm-mimo.cmd` now uses `Tee-Object` so output is visible in the window and written to `litellm.log`.

## 4. Claude Code Started Before LiteLLM Was Ready

Symptom:

Double-clicking the shortcut sometimes launched Claude Code before LiteLLM finished booting.

Cause:

The first launcher waited a fixed 5 seconds. LiteLLM often needed longer.

Fix:

`start-claude-mimo.ps1` polls:

```text
http://127.0.0.1:4000/v1/models
```

and starts Claude Code only after LiteLLM is ready.

## 5. Working Directory Needed to Change Per Session

Symptom:

Claude Code opened in different or unwanted folders.

Fix:

`start-claude-mimo.ps1` prompts at startup:

```text
Enter Claude working directory for this session, or press Enter to use default:
```

It accepts quoted Windows paths, including paths with Chinese characters.

## 6. CMD Script Closed When Pasting Chinese Paths

Symptom:

After entering a path such as:

```text
"D:\桌面\cqu\大三下\彭老师课题组\skill\paper-replicate-agent-demo-main"
```

the window disappeared.

Cause:

The `.cmd` launcher was fragile around Unicode paths and quoted input.

Fix:

The main launcher was rewritten as `start-claude-mimo.ps1`; the `.cmd` file is now only a small wrapper.

## 7. Claude Code Stop Hook Error

Symptom:

Claude replied successfully, then showed:

```text
Stop hook error: Failed with non-blocking status code: No stderr output
```

Cause:

The selected project's `.claude/settings.json` used:

```json
"command": "python3 \"$CLAUDE_PROJECT_DIR\"/.claude/hooks/log-reminder.py"
```

On this Windows machine, `python3.exe` was the Microsoft Store placeholder, not a real Python interpreter.

Fix:

Change the hook command to:

```json
"command": "python \"$CLAUDE_PROJECT_DIR\"/.claude/hooks/log-reminder.py"
```

Manual test:

```powershell
$env:CLAUDE_PROJECT_DIR = "D:\path\to\project"
'{"cwd":"D:\path\to\project","stop_hook_active":false}' | python "$env:CLAUDE_PROJECT_DIR\.claude\hooks\log-reminder.py"
```

Expected exit code: `0`.

## 8. Verbose LiteLLM Callback Logs

Symptom:

The LiteLLM window printed long lines like:

```text
Initialized litellm callbacks...
Async Wrapper: Completed Call...
```

Cause:

Verbose LiteLLM logging was enabled through:

```yaml
set_verbose: true
```

Fix:

Use:

```yaml
set_verbose: false
```

or remove the setting.
