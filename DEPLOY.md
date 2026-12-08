# Free Claude Code — hosted deployment

Fork of upstream `Alishahryar1/free-claude-code` with only a Docker/Railway
deployment layer added (`Dockerfile`, `.dockerignore`, `railway.json`, this file).
No keys or tokens are in this repo. Ever.

## What runs hosted

`fcc-server` only: the FastAPI proxy (`/v1/messages`, `/v1/chat/completions`,
`/v1/responses`, `/v1/models`, `/health`). No coding agents are installed on
the server — Claude Code / Codex run on your own machine and point at this proxy.

## Important upstream behaviour

- **Admin UI is loopback-only** (`/admin` returns 403 from any non-localhost
  host/origin). Hosted config is done **only through env vars**, not the Admin UI.
- Config + session DB live in `~/.fcc/` inside the container. Attach a Railway
  volume at `/root/.fcc` so they survive redeploys.
- `PORT` is set by Railway automatically; the server reads it.

## Env vars to set in Railway (names only — values never go in git)

| Var | Value |
|---|---|
| `HOST` | `0.0.0.0` |
| `FCC_OPEN_BROWSER` | `false` |
| `MESSAGING_PLATFORM` | `none` |
| `PROXY_AUTH_ENABLED` | `true` |
| `ANTHROPIC_AUTH_TOKEN` | a long random token you generate (this is the Bearer token clients send) |
| `MODEL` | e.g. `gemini/models/gemini-3.8-flash` |
| `MODEL_FALLBACKS` | e.g. `groq/openai/gpt-oss-20b, open_router/openrouter/free` — format is upstream's, verify in Admin locally if unsure |
| `GEMINI_API_KEY` | your Gemini / AI Studio key |
| `GROQ_API_KEY` | your Groq key |
| `OPENROUTER_API_KEY` | your OpenRouter key |

Add more providers from upstream's provider catalog the same way
(`NVIDIA_NIM_API_KEY`, `DEEPSEEK_API_KEY`, …). Custom OpenAI-compatible
providers go in `FCC_CUSTOM_PROVIDERS` per upstream docs.

## Use it from Claude Code (local machine)

Point Claude Code at the Railway public URL as an Anthropic-compatible base
URL, with `ANTHROPIC_AUTH_TOKEN` set to the same token as above, model set to
the FCC model id. Verify first with:

```
curl -s https://<your-railway-domain>/health
curl -s -H "Authorization: Bearer <token>" https://<your-railway-domain>/v1/models
```

## Railway notes

- Railway's API token for this account was dead (`Not Authorized`, verified
  2026-12-08), so deploy from the Railway dashboard: New Project → Deploy
  from GitHub repo → pick this fork → add the env vars above → add a volume
  at `/root/.fcc` → Generate Domain.
- Railway is not free forever: check the project's plan/credits in the
  dashboard before assuming $0. If it asks for payment, the fallback is a
  free VM with wake-on-demand (Instabox) or a sleep-on-idle host — neither is
  true 24/7 on the free tier.
