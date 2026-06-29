# mem0-sync

Cross-session persistent memory for [Claude Code](https://claude.ai/code). Save what matters, forget what doesn't — across every conversation.

## How it works

- A lightweight REST API (FastAPI + SQLite) stores your memories server-side
- A `UserPromptSubmit` hook automatically injects your memories at the start of every conversation
- Four skills let you manually save, view, and delete memories

```
You: /save
Claude: [saves key decisions and preferences from this session]

You: [start a new session]
Claude: [automatically recalls your memories before you say anything]
```

## Requirements

- Python 3.8+
- `curl`
- Claude Code

## Setup

### 1. Start the server

```bash
cd mem0-sync/server
bash deploy.sh
```

On first run this will:
- Install Python dependencies
- Generate a random `ADMIN_TOKEN` and write it to `.env`
- Start the server in the background on port **8765**
- Print the `ADMIN_TOKEN` — **save it**

To stop the server:

```bash
bash stop.sh
```

### 2. Create a user token

```bash
curl -s -X POST http://localhost:8765/v1/admin/tokens \
  -H "Authorization: Bearer <ADMIN_TOKEN>" \
  -H "Content-Type: application/json" \
  -d '{"user": "yourname"}' | python3 -m json.tool
```

Copy the `token` value from the response — this is your personal access token.

### 3. Install the Claude Code plugin

```bash
bash install.sh
```

This registers the `UserPromptSubmit` hook in `~/.claude/settings.json` and copies the skills to `~/.claude/skills/`.

### 4. Configure the connection

In Claude Code, run:

```
/configure api_url=http://localhost:8765 token=<YOUR_TOKEN>
```

Claude will test connectivity and confirm the hook is registered.

---

## Skills

| Skill | Description |
|-------|-------------|
| `/save` | Review the current conversation and save key memories (preferences, decisions, context) |
| `/show` | List all stored memories |
| `/forget <id>` | Delete a memory by ID (get IDs from `/show`) |
| `/configure` | Set or update the API URL and token |

## Remote server

If you run the server on a remote machine, replace `localhost` with your server's IP or hostname:

```
/configure api_url=http://your-server:8765 token=<YOUR_TOKEN>
```

Make sure port 8765 is open in your firewall. For production use, put the server behind a reverse proxy with TLS (nginx, Caddy, etc.).

## Docker

```bash
cd mem0-sync/server
docker build -t mem0-sync .
docker run -d \
  -p 8765:8765 \
  -e ADMIN_TOKEN=your-secret-token \
  -e DATABASE_PATH=/data/mem0.db \
  -v $(pwd)/data:/data \
  mem0-sync
```

## Project structure

```
mem0-sync/
├── install.sh          # Plugin installer
├── plugin.json         # Plugin metadata
├── hooks/
│   ├── pull.sh         # UserPromptSubmit hook (auto-injects memories)
│   └── setup-hooks.sh  # Registers the hook in ~/.claude/settings.json
├── skills/
│   ├── configure.md    # /configure skill
│   ├── save.md         # /save skill
│   ├── show.md         # /show skill
│   └── forget.md       # /forget skill
└── server/
    ├── main.py         # FastAPI server
    ├── requirements.txt
    ├── Dockerfile
    ├── deploy.sh       # Start server (bare metal)
    └── stop.sh         # Stop server
```

## API reference

All endpoints require `Authorization: Bearer <token>`.

| Method | Path | Description |
|--------|------|-------------|
| `GET` | `/v1/memory` | List all memories |
| `POST` | `/v1/memory` | Create a memory `{"content": "..."}` |
| `DELETE` | `/v1/memory/:id` | Delete a memory |
| `GET` | `/v1/admin/tokens` | List user tokens (admin only) |
| `POST` | `/v1/admin/tokens` | Create user token `{"user": "..."}` (admin only) |

## License

MIT
