# OpenClaw ↔ Claude Code Proxy (Enhanced): no longer maintained

> [!CAUTION]
> **This project is no longer maintained, and we don't recommend using it.** Claude subscription usage can't be used to run traffic from third-party tools such as this proxy. If you want agents or scripts to call Claude, call the Anthropic API with an API key from the [Claude Console](https://platform.claude.com/) and pay per use. You don't need this proxy for that.
>
> Sources: Anthropic's [Consumer Terms](https://www.anthropic.com/legal/consumer-terms) bar automated access to the Services "except when you are accessing our Services via an Anthropic API Key or where we otherwise explicitly permit it", and the [Claude help center](https://support.claude.com/en/articles/13189465-log-in-to-your-claude-account) says subscription usage "is designed to support ordinary use of native Anthropic applications", names API key authentication as the preferred route for third-party tools, including open-source projects, and prohibits tools that "attempt to route third-party traffic against subscription limits". We stopped running this proxy ourselves on 2026-09-22.

> [!CAUTION]
> **中文說明：這個專案已停止維護，不建議使用。** Claude 訂閱額度不能拿來跑第三方工具（例如這支代理）的流量。要讓 Agent 或程式呼叫 Claude，請用 [Claude Console](https://platform.claude.com/) 的 API 金鑰直接呼叫 Anthropic API，依用量付費，不需要這支代理。依據：Anthropic [消費者條款](https://www.anthropic.com/legal/consumer-terms)與[官方說明](https://support.claude.com/en/articles/13189465-log-in-to-your-claude-account)。我們自己在 2026-09-22 已停用。

## Historical record

Everything below describes how the proxy worked while we ran it (March to September 2026). It is kept only as a record. Install steps, the subscription prerequisite, the OpenClaw provider config and the cost comparison have been removed. Don't use this code to route traffic through a Claude subscription.

### What we added to the original

| Feature | Original | Enhanced |
|---------|----------|----------|
| Usage stats | None | `GET /stats`: requests, tokens, estimated cost figures |
| Multi-model | Opus only | Opus / Sonnet / Haiku via `model` param |
| Retry | None | Auto-retry on CLI failures (`MAX_RETRIES`) |
| Plugin system | None | Pre/post processing hooks (`plugins/` dir) |
| Content filter | None | Blocks API keys, tokens, IPs from responses |
| Cost tracker | None | Daily cost estimate report vs API pricing |
| Language enforcer | None | Auto-detects zh-TW and reinforces language |

### Configuration (as it was)

```env
PORT=3456                    # Proxy port
API_KEY=sk-your-secret       # Auth key for incoming requests
CLAUDE_CLI_PATH=claude       # Path to claude binary
MAX_CONCURRENT=3             # Max parallel CLI processes
REQUEST_TIMEOUT=300000       # 5 min timeout per request
MAX_RETRIES=1                # Retry failed CLI calls
MAX_TOOL_TURNS=10            # Max tool execution turns
PLUGINS_DIR=./plugins        # Plugin directory
```

### API shape (as it was)

The proxy exposed an OpenAI-compatible `POST /v1/chat/completions` endpoint and a `GET /stats` endpoint on `localhost:3456`. The `model` parameter picked the Claude model (`claude-opus-4-6`, `claude-sonnet-4-6`, `claude-haiku-4-5`), and `"stream": true` returned simulated SSE.

### Plugin system

Drop `.js` files in the `plugins/` directory. Each plugin exports:

```javascript
module.exports = {
  name: 'my-plugin',
  description: 'What it does',

  // Modify messages/model before sending to Claude
  preProcess(messages, model) {
    return { messages, model };
  },

  // Modify response text after receiving from Claude
  postProcess(text, model) {
    return text;
  }
};
```

| Plugin | Type | Description |
|--------|------|-------------|
| `content-filter.js` | post | Redacts API keys, tokens, IPs from responses |
| `cost-tracker.js` | post | Writes a daily cost estimate to `proxy-cost-savings.json` |
| `language-enforcer.js` | pre | Auto-detects Chinese and reinforces zh-TW language |

### Architecture (as it was)

```
┌───────────────────────────────────────────────────────┐
│  Agent Fleet (OpenClaw / LangChain / custom)          │
│                                                        │
│  Agent 1 ──┐                                          │
│  Agent 2 ──┼── POST /v1/chat/completions ──┐          │
│  Agent 3 ──┘                               │          │
│                                             ▼          │
│  ┌───────────────────────────────────────────────┐    │
│  │  Claude Code Proxy (this project)              │    │
│  │                                                 │    │
│  │  Plugins:  [pre]  → language-enforcer           │    │
│  │            [post] → content-filter              │    │
│  │            [post] → cost-tracker                │    │
│  │                                                 │    │
│  │  Queue: MAX_CONCURRENT=3, auto-retry            │    │
│  │  Stats: GET /stats, GET /health                 │    │
│  └──────────────┬────────────────────────────────┘    │
│                  │                                     │
│                  ▼                                     │
│  ┌───────────────────────────────────────────────┐    │
│  │  claude --print [--model sonnet|haiku]          │    │
│  │  (Claude Code CLI)                              │    │
│  └───────────────────────────────────────────────┘    │
└───────────────────────────────────────────────────────┘
```

## Credits

- Original: [51AutoPilot/openclaw-claude-proxy](https://github.com/51AutoPilot/openclaw-claude-proxy)
- Enhanced by: [Ultra Lab](https://ultralab.tw), AI product company, Taiwan
- Built with: [OpenClaw](https://github.com/openclaw) + [Claude Code](https://code.claude.com/docs/en/overview)

## License

MIT
