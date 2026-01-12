---
name: repo-structure
description: When saving TTP files to a repository, discover the repo's directory
  structure by reading its README.md first. Activates when creating, automating,
  or converting TTPs that need to be saved to a repo. Determines correct paths for
  ttps/, chains/, and utils/ directories. Falls back to standard patterns if README
  doesn't specify structure.
---

# Repo Structure Discovery Skill

When saving TTP files to a repository, discover and follow the repo's directory structure.

## Discovery Process

### Step 1: Read README.md

First, read the repository's root `README.md` to find structure documentation:

```bash
# Read repo README
cat <repo_path>/README.md
```

Look for:
- "Repository Structure" or "Directory Structure" sections
- Path patterns like `ttps/<tactic>/<name>/`
- Mentions of `chains/`, `utils/`, or other special directories

### Step 2: Scan to Confirm

After reading README, scan the directory to confirm the structure exists:

```bash
# List top-level directories (ignore hidden dirs starting with .)
ls -d <repo_path>/*/ 2>/dev/null | grep -v '/\.'
```

Verify:
- The paths mentioned in README actually exist
- Identify which MITRE tactics have existing directories

### Step 3: Fallback (if README doesn't specify)

If README doesn't document structure, scan for common patterns:

```bash
# Look for ttps/ directory
ls -d <repo_path>/ttps/ 2>/dev/null

# Look for chains/ directory
ls -d <repo_path>/chains/ 2>/dev/null

# List tactic directories within ttps/
ls -d <repo_path>/ttps/*/ 2>/dev/null | grep -v '/\.'
```

## Canonical Structure (ForgeArmory Pattern)

The standard TTPForge repository structure:

```
<repo>/
├── ttpforge-repo-config.yaml    # Required: tells TTPForge where TTPs live
├── README.md                     # Documents structure and usage
├── ttps/                         # Main TTP directory
│   ├── <mitre-tactic>/          # Organized by MITRE ATT&CK tactic
│   │   └── <ttp-name>/          # Each TTP in its own directory
│   │       ├── ttp.yaml         # TTP definition (required)
│   │       ├── README.md        # TTP documentation
│   │       └── [helpers]        # Scripts, binaries, resources
│   ├── utils/                   # Utility sub-TTPs
│   │   └── <util-name>/
│   │       └── ttp.yaml
│   └── chains/                  # Multi-phase attack chains
│       └── <chain-name>/
│           └── ttp.yaml
└── .github/                     # CI/CD (ignore)
```

### MITRE Tactic Directories

Standard tactic directory names (lowercase, hyphenated):

| Tactic ID | Directory Name |
|-----------|----------------|
| TA0043 | `reconnaissance` |
| TA0042 | `resource-development` |
| TA0001 | `initial-access` |
| TA0002 | `execution` |
| TA0003 | `persistence` |
| TA0004 | `privilege-escalation` |
| TA0005 | `defense-evasion` |
| TA0006 | `credential-access` |
| TA0007 | `discovery` |
| TA0008 | `lateral-movement` |
| TA0009 | `collection` |
| TA0011 | `command-and-control` |
| TA0010 | `exfiltration` |
| TA0040 | `impact` |

## Saving TTPs

### Determine Save Path

1. **Identify tactic** from TTP's MITRE mapping
2. **Check if tactic directory exists** in repo
3. **Create directory** if needed: `ttps/<tactic>/<ttp-name>/`
4. **Save files**:
   - `ttp.yaml` - TTP definition
   - `README.md` - Documentation (if generated)

### Example: Saving a Persistence TTP

```bash
# TTP: cron-backdoor (maps to TA0003 Persistence)
# Repo: forgearmory at ~/.ttpforge/repos/forgearmory

# 1. Confirm structure from README (already read)
# 2. Check tactic dir exists
ls ~/.ttpforge/repos/forgearmory/ttps/persistence/

# 3. Create TTP directory
mkdir -p ~/.ttpforge/repos/forgearmory/ttps/persistence/cron-backdoor/

# 4. Save files
# -> ttp.yaml
# -> README.md
```

### Saving Chains

Multi-tactic TTPs go in `chains/`:

```bash
mkdir -p <repo>/ttps/chains/<chain-name>/
```

### Saving Utils

Utility sub-TTPs go in `utils/`:

```bash
mkdir -p <repo>/ttps/utils/<util-name>/
```

## Naming Conventions

From ForgeArmory README:

| Type | Prefix | Examples |
|------|--------|----------|
| AWS TTPs | `aws-<service>-` | `aws-iam-create-user`, `aws-s3-enum-buckets` |
| Kubernetes | `k8s-` | `k8s-extract-secrets`, `k8s-backdoor-nodes` |
| General | action-based | `create-local-account`, `dump-credentials` |

## Directory Ignore Rules

Always ignore directories starting with `.`:
- `.git/`
- `.github/`
- `.vscode/`
- etc.

```bash
# When scanning, filter out hidden directories
ls -d */ | grep -v '^\.'
```

## Integration with Commands

This skill is used by:
- `/ttp-automate` - When saving generated YAML
- `/ttp-create` - Full pipeline saves to repo
- `/ttp-chain` - Saves chain files
- `/ttp-convert` - Saves converted TTPs

When `--repo <name>` is specified, resolve the repo path from `ttpforge list repos` output, then apply this discovery process.
