# Creating Custom Utils Suggester Skills

This guide explains how to create organization-specific utils suggester skills for TTPForge.

## When to Create a Custom Skill

Create a custom skill when your organization has:

| Scenario | Example | Custom Skill Needed |
|----------|---------|---------------------|
| Internal infrastructure prereqs | VPN connection required | ✓ Yes |
| Corporate tooling validation | Internal CLI tools | ✓ Yes |
| Custom environment setup | Proprietary credentials | ✓ Yes |
| Standard cloud/k8s patterns | AWS, Azure, GCP, K8s | ✗ No (use base skill) |
| One-off utils | Single TTP needs a util | ✗ No (add util directly) |

### Good Candidates for Custom Skills

- **Corporate VPN**: TTPs accessing internal networks need VPN validation
- **Internal Certificate Authority**: TTPs using internal services need cert setup
- **Proprietary Tools**: Organization-specific CLI tools need installation validation
- **Lab Environments**: TTPs targeting specific lab infrastructure need env setup
- **Compliance Tooling**: Security scanning or audit tools need validation

### When NOT to Create a Custom Skill

- Pattern already covered by base `utils-suggester` (AWS, Azure, GCP, K8s, downloads, network)
- Single-use util that won't be reused across many TTPs
- Util that's specific to one TTP (just add it directly to that TTP)

## Architecture Overview

```
skills/
├── utils-suggester/           # Base skill (cloud, k8s, network, downloads)
│   └── SKILL.md
├── utils-suggester-template/  # Template for custom skills
│   └── SKILL.md
├── utils-suggester-acme/      # Example: ACME Corp custom skill
│   └── SKILL.md
└── CUSTOM_SKILLS_GUIDE.md     # This file
```

### How Skills Work Together

1. **All utils-suggester skills activate** when creating TTP YAML files
2. **Each skill checks its patterns** against the TTP steps
3. **Multiple skills can suggest utils** for the same TTP
4. **Utils are added as first steps** in order of detection
5. **`--no-utils` flag disables ALL** utils-suggester skills

```
TTP Creation
    │
    ▼
┌─────────────────────────────────────────────┐
│  utils-suggester (base)                     │
│  Checks: AWS, Azure, GCP, K8s, downloads    │
│  Suggests: //utils/aws-validate-*           │
└─────────────────────────────────────────────┘
    │
    ▼
┌─────────────────────────────────────────────┐
│  utils-suggester-acme (custom)              │
│  Checks: internal.acme.com, ACME_* vars     │
│  Suggests: //utils/acme-vpn-connect         │
└─────────────────────────────────────────────┘
    │
    ▼
Final TTP with all suggested utils as first steps
```

## Creating a Custom Skill

### Step 1: Copy the Template

```bash
cp -r skills/utils-suggester-template skills/utils-suggester-yourorg
```

### Step 2: Update Frontmatter

```yaml
---
name: utils-suggester-yourorg
description: |
  Suggest utility sub-TTPs for YourOrg infrastructure when creating TTPForge
  YAML files. Activates when TTP steps involve internal.yourorg.com, YOURORG_*
  environment variables, or yourorg-cli commands.
---
```

**Important**:
- `name:` must be unique across all skills
- `description:` determines when the skill activates - be specific about your patterns

### Step 3: Define Your Patterns

For each pattern category:

1. **Identify what to match on**:
   - Command prefixes (e.g., `yourorg-cli `)
   - Environment variables (e.g., `YOURORG_API_KEY`)
   - Hostnames (e.g., `internal.yourorg.com`)
   - Keywords (e.g., `yourorg`, `internal`)

2. **Specify the suggested util**:
   - Path in your TTP repo (e.g., `//utils/yourorg-validate-env/ttp.yaml`)
   - What args to pass

3. **Provide YES/NO examples**:
   - What should trigger the suggestion
   - What should NOT trigger (to avoid false positives)

### Step 4: Create the Util TTPs

In your TTP repository, create the actual utils:

```
your-ttp-repo/
└── utils/
    └── yourorg-validate-env/
        └── ttp.yaml
```

Example util structure:
```yaml
---
api_version: 2.0
uuid: <generated>
name: yourorg-validate-env
description: |
  Validates YourOrg environment is properly configured.
  Checks VPN connection and API credentials.

requirements:
  platforms:
    - os: linux
    - os: darwin

steps:
  - name: check_vpn
    inline: |
      if ! ping -c 1 internal.yourorg.com &>/dev/null; then
        echo "Error: Cannot reach internal.yourorg.com. Is VPN connected?"
        exit 1
      fi
      echo "VPN connection verified"

  - name: check_credentials
    inline: |
      if [[ -z "${YOURORG_API_KEY}" ]]; then
        echo "Error: YOURORG_API_KEY not set"
        exit 1
      fi
      echo "Credentials verified"
```

### Step 5: Test Your Skill

1. Create a TTP that should trigger your pattern
2. Verify the skill suggests the correct util
3. Verify false positives don't trigger (comments, descriptions)
4. Test with `--no-utils` to ensure it's respected

## Pattern Definition Reference

### Match Criteria Types

| Type | Syntax | Example |
|------|--------|---------|
| Command prefix | `cmd ` (with space) | `yourorg-cli ` |
| Environment variable | `VAR_NAME` | `YOURORG_API_KEY` |
| Hostname | `host.domain.com` | `internal.yourorg.com` |
| IP range | `10.x.x.x` | `10.0.` prefix |
| Keyword | Word boundary match | `yourorg` |

### Context Rules

Always apply these rules to avoid false positives:

```markdown
| Analyze                        | Skip                    |
|--------------------------------|-------------------------|
| `inline:` block content        | `description:` field    |
| Commands in scripts            | YAML comments (`# ...`) |
| Environment variable checks    | `name:` field           |
| Actual executable content      | Strings not executed    |
```

### Example Pattern Definition

```markdown
### Internal Network Patterns

**Match on**:
- Hostnames: `internal.yourorg.com`, `*.corp.yourorg.com`
- IP prefixes: `10.0.`, `192.168.100.`
- Environment: `YOURORG_VPN_CONNECTED`

**Suggest**: `//utils/yourorg-validate-vpn/ttp.yaml`

**Purpose**: Ensures VPN is connected before accessing internal resources

```yaml
# YES - internal hostname
inline: curl https://api.internal.yourorg.com/status

# YES - internal IP
inline: ssh admin@10.0.50.25

# YES - environment check
inline: |
  if [[ "${YOURORG_VPN_CONNECTED}" != "true" ]]; then
    echo "Connect to VPN first"
    exit 1
  fi

# NO - external resource
inline: curl https://api.github.com

# NO - in description
description: Accesses internal.yourorg.com API

# NO - in comment
inline: |
  # Connect to internal.yourorg.com
  echo "Starting"
```
```

## Naming Conventions

| Component | Convention | Example |
|-----------|------------|---------|
| Skill directory | `utils-suggester-<org>` | `utils-suggester-acme` |
| Skill name | `utils-suggester-<org>` | `utils-suggester-acme` |
| Util directory | `<org>-<purpose>` | `acme-validate-vpn` |
| Util TTP path | `//utils/<org>-<purpose>/ttp.yaml` | `//utils/acme-validate-vpn/ttp.yaml` |

## Troubleshooting

### Skill Not Activating

1. Check `description:` contains your trigger keywords
2. Verify skill directory is in `skills/` folder
3. Ensure SKILL.md filename is exact (case-sensitive)

### False Positives

1. Add more specific match criteria (command prefix vs keyword)
2. Verify you're checking `inline:` blocks, not descriptions
3. Add explicit NO examples for edge cases

### Utils Not Found

1. Verify util exists in your TTP repo's `utils/` directory
2. Check util path spelling matches suggestion
3. Ensure repo is configured in ttpforge (`ttpforge list repos`)

## Examples

See `utils-suggester-template/SKILL.md` for a complete template with placeholders.

For the base skill patterns, see `utils-suggester/SKILL.md` which covers:
- AWS, Azure, GCP cloud patterns
- Kubernetes patterns
- File download patterns
- Network/firewall patterns
