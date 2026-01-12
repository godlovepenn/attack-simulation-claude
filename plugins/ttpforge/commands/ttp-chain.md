---
description: Design and create multi-phase attack campaigns
argument-hint: <campaign-description> [--bundle] [--modular]
allowed-tools: [Task, Bash, Read, Write, Edit, Glob, Grep]
---

# TTP Chain (Multi-Phase Campaigns)

Campaign: $ARGUMENTS

## Instructions

Use the chain agent to design and create multi-phase attack campaigns following kill chain methodology.

### Output Modes

- `--bundle`: Single chain.yaml with all steps inline
- `--modular`: Separate .yaml files per phase + chain.yaml linking them

### Workflow

1. **Design Phase**: Chain agent designs all attack phases
2. **User Approval**: Present design for approval
3. **Generation**: Create YAML file(s) based on chosen mode
4. **Location Prompt**: Ask user where to save (suggest ttps/chains/)

## Example Campaign Phases

- Reconnaissance
- Initial Access
- Execution
- Persistence
- Privilege Escalation
- Defense Evasion
- Credential Access
- Discovery
- Lateral Movement
- Collection
- Exfiltration

## Pre-flight Check

!`which ttpforge 2>/dev/null || echo "WARNING: ttpforge binary not found in PATH"`

## Available Repositories

!`ttpforge list repos 2>/dev/null || echo "Note: No TTP repositories configured. Run 'ttpforge init' first."`

## Path Resolution

When referencing TTPs in chain steps, all paths are resolved relative to the **repository root**, not the chain.yaml file location:

| Syntax | Meaning | Use Case |
|--------|---------|----------|
| `//repo/path/ttp.yaml` | Named repository path | TTPs from other installed repos |
| `path/to/ttp.yaml` | Repo-relative path | TTPs within current repo |

**Examples:**
- `//forgearmory/persistence/cron-job/ttp.yaml` - From ForgeArmory repo
- `chains/apt-sim/phase1-recon.yaml` - Repo-relative path to phase file
- `//examples/basic/hello-world/ttp.yaml` - From examples repo

**Important:** Paths like `./phase.yaml` do NOT resolve relative to chain.yaml - use full repo-relative paths instead (e.g., `chains/mychain/phase.yaml`).

## Chain YAML Example (Bundle)

```yaml
steps:
  - name: phase1_recon
    inline: |
      # Reconnaissance commands

  - name: phase2_initial_access
    inline: |
      # Initial access commands

  - name: phase3_persistence
    ttp: //persistence/cron-job.yaml
    args:
      script_path: "/tmp/backdoor.sh"
```

## Chain YAML Example (Modular)

```yaml
# chain.yaml (located at chains/apt-sim/chain.yaml)
steps:
  - name: phase1_recon
    ttp: chains/apt-sim/recon.yaml

  - name: phase2_access
    ttp: chains/apt-sim/initial-access.yaml
    args:
      target: "{{.Args.target}}"

  - name: phase3_persist
    ttp: chains/apt-sim/persistence.yaml
```
