# TTPForge Plugin for Claude Code

A Claude Code marketplace plugin that automates TTPForge TTP creation, validation, and management for adversary simulation.

## Installation

```bash
# Add marketplace
/plugin marketplace add godlovepenn/attack-simulation-claude

# Install plugin
/plugin install ttpforge@attack-simulation-claude
```

## Prerequisites

- [TTPForge](https://github.com/facebookincubator/TTPForge) binary installed and in PATH
- At least one TTP repository configured (`ttpforge init`)

## Quick Start

```bash
# Initialize TTPForge (one-time)
ttpforge init

# Open plugin menu
/ttpforge

# Design an attack procedure
/ttp-ideate "persistence on Linux via cron"

# Convert commands to TTP
/ttp-automate "echo '*/15 * * * * /tmp/beacon.sh' | crontab -"

# Full pipeline: ideate -> automate -> document
/ttp-create "AWS S3 bucket enumeration"

# Search existing TTPs
/ttp-search --tactic TA0003 --platform linux
```

## Commands

| Command | Description |
|---------|-------------|
| `/ttpforge` | Interactive menu for all plugin features |
| `/ttp-ideate <goal>` | Design attack scenarios (outputs .md) |
| `/ttp-automate <commands>` | Convert to TTPForge YAML (outputs .yaml) |
| `/ttp-create <goal>` | Full pipeline: ideate → automate → doc |
| `/ttp-chain <campaign>` | Multi-phase attack campaigns |
| `/ttp-convert <@file>` | Convert Atomic Red Team to TTPForge |
| `/ttp-search <query>` | Search TTP repositories |
| `/ttp-repos` | Manage TTP repositories |

## Command Flags

### `/ttp-automate` and `/ttp-create`
- `--no-utils`: Skip utility sub-TTP suggestions
- `--no-readme`: Skip README generation
- `--repo <name>`: Save to specific repository

### `/ttp-create`
- `--interactive`: Pause for approval after each phase (default)
- `--auto`: Run end-to-end without pauses

### `/ttp-chain`
- `--bundle`: Single chain.yaml with all steps inline
- `--modular`: Separate .yaml files per phase + chain.yaml

### `/ttp-search`
- `--repo <name>`: Filter by repository
- `--tactic TA####`: Filter by MITRE tactic
- `--technique T####`: Filter by MITRE technique
- `--platform <os>`: Filter by platform (linux, windows, darwin)

## Workflow Examples

### Design and Create a TTP

```bash
# 1. Design the attack (outputs markdown)
/ttp-ideate "credential dumping on Windows via LSASS"

# 2. Review the design, then convert to YAML
/ttp-automate @ttp-ideate-windows-lsass-dump-2026-01-11.md

# Or do it all in one step
/ttp-create "credential dumping on Windows via LSASS" --auto
```

### Create Multi-Phase Campaign

```bash
# Design an APT-style campaign
/ttp-chain "recon -> initial access -> persistence -> exfil" --modular
```

### Convert Atomic Red Team Tests

```bash
# Convert existing Atomic Red Team YAML
/ttp-convert @atomic-tests/T1053.005/T1053.005.yaml
```

### Search and Reuse Existing TTPs

```bash
# Find persistence TTPs for Linux
/ttp-search --tactic TA0003 --platform linux

# Show TTP details
ttpforge show ttp forgearmory//ttps/persistence/cron/ttp.yaml
```

## Agents

| Agent | Model | Purpose |
|-------|-------|---------|
| ideation | opus | Creative attack scenario design |
| automation | sonnet | Command-to-YAML conversion |
| chain | opus | Multi-phase campaign orchestration |
| framework-converter | sonnet | Atomic Red Team conversion |
| doc-generator | haiku | README generation |

## Skills

| Skill | Purpose |
|-------|---------|
| utils-suggester | Suggest utility sub-TTPs (AWS, K8s, network) |
| mitre-mapping | Suggest MITRE ATT&CK mappings |
| repo-search | Search existing TTP repositories |
| repo-structure | Discover TTP repository directory layout |

### Custom Utils Suggester Skills

Organizations can create custom utils suggester skills for internal infrastructure:

```bash
# Copy the template
cp -r skills/utils-suggester-template skills/utils-suggester-myorg

# Customize for your patterns (internal networks, corporate tools, etc.)
```

See `skills/CUSTOM_SKILLS_GUIDE.md` for complete documentation.

## Hooks

### PostToolUse: Auto-Validation
Automatically validates TTPForge YAML files after Write/Edit operations.

### PreToolUse: Execution Safety
Prompts for confirmation before local `ttpforge run` execution (not dry-run).

## Configuration

Plugin settings (configurable via Claude Code settings):

| Setting | Default | Description |
|---------|---------|-------------|
| `default_repo` | `""` | Default repository for new TTPs |
| `search_before_create` | `true` | Search repos before creating new TTPs |
| `gitignore_strategy` | `auto_gitignore` | How to handle ideation .md files |
| `validation_strictness` | `warnings` | What validation issues to auto-fix |

## Output Formats

### Ideation Output (.md)
```markdown
# Attack Design: [Title]

## Objective
[Goal description]

## Platform
[OS] (Primary Executor: bash/powershell)

## Attack Chain

### Phase 1: [Tactic]
**MITRE**: TA00XX / T####
```[executor]
# Commands
```

## Cleanup Recommendations
[Cleanup commands]
```

### Automation Output (.yaml)
```yaml
---
api_version: 2.0
uuid: xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
name: ttp_name
description: |
  TTP description

mitre:
  tactics:
    - "TA00XX TacticName"
  techniques:
    - "T#### TechniqueName"

requirements:
  platforms:
    - os: linux
  superuser: false

args:
  - name: parameter
    type: string
    default: "value"

steps:
  - name: step_name
    inline: |
      command here
    cleanup: default
```

## Directory Structure

```
ttpforge/
├── .claude-plugin/
│   └── plugin.json
├── agents/
│   ├── ideation.md
│   ├── automation.md
│   ├── chain.md
│   ├── framework-converter.md
│   └── doc-generator.md
├── commands/
│   ├── ttpforge.md
│   ├── ttp-ideate.md
│   ├── ttp-automate.md
│   ├── ttp-create.md
│   ├── ttp-chain.md
│   ├── ttp-convert.md
│   ├── ttp-search.md
│   └── ttp-repos.md
├── skills/
│   ├── utils-suggester/SKILL.md
│   ├── utils-suggester-template/SKILL.md  # Template for custom skills
│   ├── utils-suggester-example-corp/SKILL.md  # Example custom skill
│   ├── mitre-mapping/SKILL.md
│   ├── repo-search/SKILL.md
│   ├── repo-structure/SKILL.md
│   └── CUSTOM_SKILLS_GUIDE.md
├── hooks/
│   ├── validate-ttp.sh
│   └── execution-guard.sh
└── README.md
```

## Troubleshooting

### TTPForge not found
```bash
# Verify installation
which ttpforge

# Initialize if needed
ttpforge init
```

### No repositories configured
```bash
# List repos
ttpforge list repos

# Initialize default repos
ttpforge init

# Add custom repo
ttpforge install repo --name myrepo https://github.com/org/ttps
```

### Validation failures
Check the validation output for specific errors. Common issues:
- `steps:` not as last top-level key
- Invalid UUID format
- Spaces in TTP name
- Missing required fields

## Upcoming Features

### MITRE ATT&CK MCP Integration

Live MITRE ATT&CK data via local MCP server, replacing static mapping tables.

- **Accurate mappings**: Always-current technique data
- **Sub-technique depth**: Complete coverage of all sub-techniques
- **Threat group data**: Techniques used by specific APT groups
- **30-day cache**: Auto-refresh with manual update option
- **Prerequisite**: Node.js

### Enhanced Ideation with Threat Intelligence

New flags for grounding attack designs in real-world threat intelligence:

```bash
# Ground ideation in MITRE procedure examples
/ttp-ideate "cron persistence" --from-examples

# Full depth: procedures + threat group correlation
/ttp-ideate "persistence like APT28" --threat-intel
```

- **--from-examples**: Include documented procedure examples from MITRE
- **--threat-intel**: Full depth with threat group correlation
- **Realistic attacks**: Based on what APT groups actually do
- **Depends on**: MITRE MCP integration

## License

MIT

## Feedback & Issues

Found a bug? Have a feature request? Please [open an issue](https://github.com/godlovepenn/attack-simulation-claude/issues) - feedback helps improve the plugin.

## Contributing

Contributions welcome! Pull requests for bug fixes, new features, and documentation improvements are appreciated.
