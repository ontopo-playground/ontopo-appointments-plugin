# Agents

This repo is a plugin for Claude Code and Codex. It holds no server code.

- The skill is `skills/appointments-front-desk/SKILL.md`; read it before using the Ontopo Appointments tools.
- `.mcp.json` points at the hosted server. Keep one server entry, named `ontopo-appointments`.
- `.claude-plugin/plugin.json` and `.codex-plugin/plugin.json` carry the same `name` and `version`; bump both together.
- Never put secrets here. Sign-in is OAuth in the browser; the repo is public.
