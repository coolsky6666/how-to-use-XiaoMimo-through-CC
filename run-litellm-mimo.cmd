@echo off
title LiteLLM MiMo

cd /d E:\ai\litellm
set "LITELLM_USE_CHAT_COMPLETIONS_URL_FOR_ANTHROPIC_MESSAGES=true"

echo Starting LiteLLM MiMo on http://127.0.0.1:4000
echo Config: E:\ai\litellm\config.yaml
echo Log: E:\ai\litellm\litellm.log
echo.

powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "& 'E:\anaconda\Scripts\litellm.exe' --config 'E:\ai\litellm\config.yaml' --port 4000 2>&1 | Tee-Object -FilePath 'E:\ai\litellm\litellm.log'"

echo.
echo LiteLLM exited. Check E:\ai\litellm\litellm.log for details.
pause
