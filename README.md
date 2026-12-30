# Spots Appointments plugin

Run a place that works by appointment from your AI agent (beauty, wellness, clinics, therapy, fitness, tattoo studios, pet care): see the day, find a free time and book it, book several people together, run classes, move or cancel an appointment, answer a customer's request, cover a sick day, offer a freed time to whoever waits, look up a customer, see which forms they signed, sell a membership or a session pack and see what is left of it, answer WhatsApp messages, mark visits done and read the numbers. For an owner, the agent also sets up services, memberships and packs, rooms and equipment, staff, opening hours, booking rules and forms to sign, and brings in a list of customers or services from a file. Payments are recorded, and paying online is simulated; no card is charged.

The plugin bundles:

- **The Spots Appointments MCP server** (hosted): `https://appointments-production-9c289168.up.railway.app/mcp`
- **The `appointments-front-desk` skill**: the rules the backend enforces and which tool fits which job, so the agent gets it right the first time.
- **`/appointments-test`** (Claude Code): walks through every tool and reports what worked.

Access is invite only. The first time a tool is used, the agent opens the Appointments app in your browser: sign in, read what it asks for and choose **Connect**. The agent then works as you, with your role, in every place you work in. "Connected agents" in the app's user menu shows it and disconnects it.

## Claude Code

```
/plugin marketplace add ontopo-playground/ontopo-appointments-plugin
/plugin install ontopo-appointments@ontopo-playground
```

Then run `/mcp`, choose `ontopo-appointments` and authenticate. Start a new session if the tools don't appear.

## Codex

Needs a Codex version with plugins (`codex plugin --help`).

```bash
codex plugin marketplace add ontopo-playground/ontopo-appointments-plugin
```

```bash
codex plugin add ontopo-appointments@ontopo-playground
```

Sign in when Codex asks, or run `codex mcp login ontopo-appointments`.

## Claude (web and desktop) and ChatGPT

These clients take the server, not the plugin. Add a custom connector with the URL `https://appointments-production-9c289168.up.railway.app/mcp` and choose **Connect**. The skill isn't loaded there; the tools' own descriptions carry the rules.

## Layout

```
.claude-plugin/plugin.json          Claude Code manifest
.claude-plugin/marketplace.json     marketplace (read by Claude Code and Codex)
.codex-plugin/plugin.json           Codex manifest
.mcp.json                           the hosted server (read by both)
skills/appointments-front-desk/     the skill (Agent Skills format)
commands/appointments-test.md       Claude Code command
```

The server's code lives in the private `ontopo-playground/ontopo-appointments` repo (`mcp/`).

## Releasing

Tools come live from the hosted server: a tool deployed there reaches every agent on its next session, with no plugin release. Everything in this repo (the skill, the command, the manifests, the server address) reaches users only through a new version, because Claude Code and Codex cache installs by version.

1. Deploy the server first, compatible with the current skill: add a tool before the skill mentions it; remove one only after the skill stops using it.
2. Change the plugin and bump `version` in both `.claude-plugin/plugin.json` and `.codex-plugin/plugin.json` (same value).
3. Push. The **Release check** workflow fails if the two versions differ, or if `skills/`, `commands/`, `.mcp.json` or a manifest changed without a bump. Run it locally with `bash scripts/check-release.sh origin/main`.

Users then update:

- Claude Code: `claude plugin marketplace update ontopo-playground`, then `claude plugin update ontopo-appointments@ontopo-playground`, and restart. Or switch on auto-update for the marketplace in `/plugin` → Marketplaces.
- Codex: `codex plugin marketplace upgrade ontopo-playground`, then `codex plugin add ontopo-appointments@ontopo-playground`.
