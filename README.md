# Skills

A collection of agent skills in the open [Agent Skills](https://agentskills.io) format
(`skills/<name>/SKILL.md` + optional resources). The repo is also a plugin for Claude Code
and Codex, and can be installed with `npx skills add`. The same skill folders work with
any agent that supports the format, including agents run from Orca.

## Layout

```
.
├── README.md
├── plugin.json                  # Codex / portable plugin manifest
├── .claude-plugin/
│   ├── plugin.json              # Claude Code plugin manifest
│   └── marketplace.json         # makes this repo a Claude Code marketplace
├── skills/                      # one folder per skill
│   └── <skill-name>/
│       ├── SKILL.md             # required: frontmatter + instructions
│       ├── references/          # optional: docs loaded on demand
│       └── scripts/             # optional: helper scripts the skill runs
├── _template/                   # copy this to start a new skill (not a skill itself)
└── scripts/
    ├── install.sh               # symlink skills into local agent skill dirs
    └── validate.sh              # check skills and plugin manifests
```

Each skill is self-contained: its documentation lives inside its own folder, not in a
shared `docs/` directory. Agents only see a skill's folder, so anything outside it is
invisible to them.

The plugin name `my-skills` appears in `plugin.json`, `.claude-plugin/plugin.json` and
`.claude-plugin/marketplace.json`. To rename it, change all three (`validate.sh` checks
they match). In Claude Code, plugin skills are invoked with that prefix, e.g.
`/my-skills:<skill-name>`.

## Creating a skill

1. Copy the template:
   ```sh
   cp -r _template skills/my-new-skill
   ```
2. Edit `skills/my-new-skill/SKILL.md` frontmatter:
   - `name` — must equal the folder name; lowercase letters, digits, hyphens; max 64 chars.
   - `description` — what the skill does **and when to use it**, max 1024 chars. This is
     the only text an agent sees before deciding to load the skill, so include the words
     a user would actually say.
3. Write the body: the steps and rules the agent should follow. Keep it short
   (aim for under ~500 lines) and move detail into `references/`.
4. Delete `references/` or `scripts/` if unused, and remove the template comment.
5. Validate:
   ```sh
   ./scripts/validate.sh
   ```
6. Bump `version` in both `plugin.json` files when publishing changes, so plugin
   users get the update.

### How skills load (progressive disclosure)

| Layer | Loaded when | Put here |
|---|---|---|
| `name` + `description` | Always, at startup | Trigger conditions |
| `SKILL.md` body | When the skill is selected | Workflow, rules, short examples |
| `references/*`, `scripts/*` | Only when SKILL.md tells the agent to | Long docs, schemas, deterministic helpers |

Reference resources with relative paths (`references/api.md`, `scripts/run.sh`).

### Portability tips

- Stick to `name` and `description` in frontmatter. Agent-specific fields (e.g.
  Claude Code's `allowed-tools`) are ignored by other agents, so don't rely on them.
- Don't name a specific agent's tools in instructions ("use the Read tool"); describe
  the action ("read the file").
- Make scripts executable and runnable from the skill directory.

## Skills

| Skill | What it does |
|---|---|
| [`pr-review`](skills/pr-review/SKILL.md) | Explains a PR's design and changes, then lists required and nice-to-have changes. |

## Installing

### As a plugin (for anyone using the repo)

Once the repo is pushed somewhere (e.g. `github.com/<you>/<repo>`):

- **Claude Code:**
  ```
  /plugin marketplace add <you>/<repo>
  /plugin install my-skills@my-skills
  ```
- **Codex:** add the repo as a plugin marketplace or install it as a plugin, following
  the [Codex plugin docs](https://developers.openai.com/codex/plugins). Codex reads the
  root `plugin.json` and finds skills in `skills/`.
- **Any Agent Skills tool (including Orca):**
  ```sh
  npx skills add https://github.com/<you>/<repo>
  ```

### As symlinks (for local development)

Symlink every skill into your agents' skill directories (edits take effect immediately):

```sh
./scripts/install.sh                         # ~/.claude/skills and ~/.agents/skills
./scripts/install.sh ~/.claude/skills        # a specific target
SKILL_TARGETS="$HOME/.claude/skills" ./scripts/install.sh
```

For project-scoped use, point the script at the project's skill dir instead, e.g.
`./scripts/install.sh /path/to/project/.claude/skills`. Re-run it after adding a skill.

Don't use both methods for the same agent, or each skill will load twice.

Default skill locations (check your agent's docs if these change):

| Agent | User-level | Project-level |
|---|---|---|
| Claude Code | `~/.claude/skills/` | `.claude/skills/` |
| Codex CLI | `~/.agents/skills/` | `.agents/skills/` (any dir from cwd up to repo root) |

Orca has no skill folder of its own. It runs these agents and lists the skills in their
folders, so skills installed either way show up there.
