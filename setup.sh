#!/bin/bash
# OpenClaw + Claude Code Proxy setup script: retired on 2026-12-12.
# This project is no longer maintained. The old installer is kept in git history only.

cat <<'NOTICE'

This project (openclaw-claude-proxy) is no longer maintained and is not recommended.
Nothing will be installed.

Claude subscription usage can't be used to run traffic from third-party tools such
as this proxy. To have agents or scripts call Claude, call the Anthropic API with an
API key from the Claude Console (https://platform.claude.com/) and pay per use.

  Consumer Terms: https://www.anthropic.com/legal/consumer-terms
  Help center:    https://support.claude.com/en/articles/13189465-log-in-to-your-claude-account

這個專案已停止維護，不建議使用，這支腳本不會安裝任何東西。
Claude 訂閱額度不能拿來跑第三方工具（例如這支代理）的流量。
要讓 Agent 或程式呼叫 Claude，請用 Claude Console 的 API 金鑰直接呼叫 Anthropic API，依用量付費。

NOTICE

exit 1
