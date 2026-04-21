# Dataverse Hackathon Brno 2026

## Project Structure

```
├── mcp-server/   # MCP Server (Python, port 5001) — data source tools
├── agent/        # Agent (Python, port 5002) — LangGraph + Gemini reasoning
└── ui/           # UI (Node.js, port 5003) — React chat interface
```

## Quick Start

### 1. MCP Server
```bash
cd mcp-server
make install
make local        # runs on localhost:5001
```

### 2. Agent
```bash
cd agent
uv venv --python 3.12 && source .venv/bin/activate
uv pip install -e ".[dev]"
cp .env.example .env  # configure Gemini credentials
uv run python -m template_agent.src.main
```

### 3. UI
```bash
cd ui
npm install
cp env.template .env
npm run dev       # runs on localhost:5003
```

## Team

Built at the Dataverse Hackathon, Brno, April 21-22, 2026.
