# llama.cpp Dev Container

A ready-to-use dev container for running local LLMs with [llama.cpp](https://github.com/ggerganov/llama.cpp).

## Prerequisites

- [Docker](https://docs.docker.com/get-docker/)
- [VS Code](https://code.visualstudio.com/) + [Dev Containers extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)

## Getting Started

1. Clone this repo and open it in VS Code
2. When prompted, click **Reopen in Container** (or run `Dev Containers: Reopen in Container` from the command palette)
3. Wait for the container to build — this installs llama.cpp, and the `hf` CLI automatically

## Adding Models

Models go in the `workspace/` folder, which is bind-mounted into the container at `/workspace`. Files placed there are immediately visible inside the container and persist across rebuilds.

**Download a model with `hf`:**

```bash
mkdir -p /workspace/models

hf download bartowski/Llama-3.2-1B-Instruct-GGUF \
  --include "Llama-3.2-1B-Instruct-Q4_K_M.gguf" \
  --local-dir /workspace/models
```

Or copy a `.gguf` file into `workspace/models/` on your host — it shows up instantly inside the container.

## Running Models

All llama.cpp binaries are pre-built in `/app/` inside the container.

### Interactive chat

```bash
/app/llama-cli \
  -m /workspace/models/Llama-3.2-1B-Instruct-Q4_K_M.gguf \
  --chat-template llama3 \
  -cnv
```

- `-cnv` enables conversation mode (multi-turn chat)
- `--chat-template` sets the prompt format — use `llama3` for Llama 3.x models

### OpenAI-compatible server

```bash
/app/llama-server \
  -m /workspace/models/Llama-3.2-1B-Instruct-Q4_K_M.gguf \
  --host 0.0.0.0 \
  --port 8080
```

The server exposes a `/v1/chat/completions` endpoint compatible with the OpenAI API. Once running, test it from your host:

```bash
curl http://localhost:8080/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "local",
    "messages": [{"role": "user", "content": "Hello!"}]
  }'
```

### Web UI

`llama-server` ships with a built-in SvelteKit web interface — no separate install required. It launches automatically alongside the server; just open your browser at the server's address.

```bash
/app/llama-server \
  -m /workspace/models/Llama-3.2-1B-Instruct-Q4_K_M.gguf \
  --host 0.0.0.0 \
  --port 8080 \
  --jinja
```

Then open **http://localhost:8080** in your browser.

> `--jinja` enables the Jinja2 templating engine, which is required for some of the web UI's advanced features (structured output, tool use, etc.).

**Useful flags:**

| Flag | Effect |
|------|--------|
| `--parallel N` | Allow N simultaneous conversations against the same loaded model |
| `--kv-unified` | Share KV cache across parallel sessions (recommended for single-user multi-tab use) |
| `-c 0` | Unlimited context (bounded only by available RAM/VRAM) |

**What the web UI includes:**

- Multi-turn chat with conversation branching (edit any past message and regenerate from that point)
- File drag-and-drop — images, PDFs, and text files go straight into the chat input (model permitting)
- Session import/export for persistence without a database
- Constrained JSON output — paste a JSON Schema in the developer settings to enforce structured responses
- Model switching when running in router mode

#### Router mode (multiple models)

Start the server without specifying a model to enter router mode. It auto-discovers GGUF files from a directory and loads/unloads them on demand:

```bash
/app/llama-server \
  --models-dir /workspace/models \
  --host 0.0.0.0 \
  --port 8080 \
  --jinja
```

The web UI will show a model selector dropdown. Each model runs in its own process — if one crashes, the others are unaffected.

## What's Included

| Tool | Location |
|------|----------|
| llama.cpp binaries | `/app/` (pre-built in the base image) |
| `hf` CLI | installed via `uv` |
| Claude Code | `npm install` |
| OpenCode | `~/.opencode/bin/opencode` |