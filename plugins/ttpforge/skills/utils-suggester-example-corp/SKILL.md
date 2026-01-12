---
name: utils-suggester-example-corp
description: |
  Example custom utils suggester for ExampleCorp infrastructure. Suggests utility
  sub-TTPs when TTP steps involve internal.examplecorp.com, EXAMPLECORP_* environment
  variables, or excorp-cli commands. This is a reference implementation - copy and
  customize for your organization.
---

# Custom Utils Suggester: ExampleCorp

> **Note**: This is an example implementation demonstrating how to create a custom
> utils suggester skill. Copy `utils-suggester-template/` and customize for your
> actual organization.

This skill suggests ExampleCorp-specific utility sub-TTPs based on detected patterns
in TTP steps.

## When This Skill Activates

This skill activates when creating TTPs that involve:
- ExampleCorp internal network access (`internal.examplecorp.com`)
- ExampleCorp CLI tools (`excorp-cli`)
- ExampleCorp environment variables (`EXAMPLECORP_*`)
- ExampleCorp lab infrastructure (`10.100.` network)

## Utils Discovery

ExampleCorp utils are located in the internal TTP repository:

```
examplecorp-ttps/
└── utils/
    ├── excorp-validate-vpn/
    │   └── ttp.yaml
    ├── excorp-validate-credentials/
    │   └── ttp.yaml
    └── excorp-setup-lab-access/
        └── ttp.yaml
```

## Pattern Detection Rules

### Internal Network Patterns

**Match on**:
- Hostnames: `internal.examplecorp.com`, `*.corp.examplecorp.com`, `lab.examplecorp.com`
- IP prefixes: `10.100.` (internal), `10.200.` (lab)
- VPN check: `EXAMPLECORP_VPN_CONNECTED`

**Suggest**: `//utils/excorp-validate-vpn/ttp.yaml`

**Purpose**: Ensures VPN is connected before accessing internal ExampleCorp resources

```yaml
# YES - internal hostname
inline: curl https://api.internal.examplecorp.com/v1/status

# YES - internal service
inline: ssh admin@git.corp.examplecorp.com

# YES - internal IP range
inline: nmap -sn 10.100.50.0/24

# YES - VPN environment check
inline: |
  if [[ "${EXAMPLECORP_VPN_CONNECTED}" != "true" ]]; then
    echo "Connect to ExampleCorp VPN first"
    exit 1
  fi

# NO - external resource
inline: curl https://api.github.com

# NO - similar but different domain
inline: curl https://examplecorp.com  # Public site, no VPN needed

# NO - in description
description: Accesses internal.examplecorp.com API

# NO - in a comment
inline: |
  # Connect to internal.examplecorp.com for data
  curl https://public-api.example.com
```

### ExampleCorp CLI Patterns

**Match on**:
- Command prefix: `excorp-cli `, `excorp `
- Environment: `EXAMPLECORP_API_KEY`, `EXAMPLECORP_TOKEN`

**Suggest**: `//utils/excorp-validate-credentials/ttp.yaml`

**Purpose**: Validates ExampleCorp API credentials are configured

```yaml
# YES - excorp CLI command
inline: excorp-cli auth status

# YES - excorp shorthand
inline: excorp deploy --env staging

# YES - credential check
inline: |
  if [[ -z "${EXAMPLECORP_API_KEY}" ]]; then
    echo "EXAMPLECORP_API_KEY not set"
    exit 1
  fi
  excorp-cli whoami

# NO - just mentioned
description: Uses excorp-cli to deploy

# NO - partial match
inline: echo "excorp-client is different"

# NO - in a comment
inline: |
  # excorp-cli auth login
  echo "Manual auth required"
```

### Lab Infrastructure Patterns

**Match on**:
- Hostnames: `lab.examplecorp.com`, `*.lab.examplecorp.com`
- IP prefix: `10.200.`
- Lab environment: `EXAMPLECORP_LAB_ENV`

**Suggest**: `//utils/excorp-setup-lab-access/ttp.yaml`

**Purpose**: Configures access to ExampleCorp security testing lab

```yaml
# YES - lab hostname
inline: ssh root@target01.lab.examplecorp.com

# YES - lab IP range
inline: nmap -sV 10.200.10.50

# YES - lab environment variable
inline: |
  TARGET="${EXAMPLECORP_LAB_ENV:-prod}"
  curl https://${TARGET}.lab.examplecorp.com/api

# NO - internal but not lab
inline: curl https://internal.examplecorp.com  # Triggers VPN util, not lab

# NO - lab mentioned in description
description: Targets lab.examplecorp.com infrastructure
```

## Context-Aware Matching

| Analyze | Skip |
|---------|------|
| `inline:` block content | `description:` field |
| Commands in scripts | YAML comments (`# ...`) |
| Environment variable checks | `name:` field |
| Actual hostnames/IPs in commands | Strings in echo/print |

## Suggestion Format

```
Detected: ExampleCorp internal network in step "scan_internal"
Available util: //utils/excorp-validate-vpn/ttp.yaml ✓
Purpose: Ensures VPN is connected before accessing internal resources

Suggested addition:
```yaml
- name: validate_vpn_connection
  ttp: //utils/excorp-validate-vpn/ttp.yaml
```

Add as prerequisite step? (Will be inserted before main steps)
```

## Multiple Utils Detection

When a TTP involves both internal network AND lab infrastructure:

```yaml
steps:
  # Both utils suggested as first steps
  - name: validate_vpn
    ttp: //utils/excorp-validate-vpn/ttp.yaml

  - name: setup_lab_access
    ttp: //utils/excorp-setup-lab-access/ttp.yaml

  # Main TTP steps follow
  - name: scan_lab_target
    inline: |
      nmap -sV 10.200.10.50
```

## Integration Notes

This skill works alongside:
- **Base `utils-suggester`**: Cloud (AWS/Azure/GCP), K8s, downloads, network
- **Other custom skills**: If your org has multiple custom skills

A single TTP can receive suggestions from multiple skills if it matches patterns
from each.

## Utils Reference

| Pattern | Util Name | Purpose |
|---------|-----------|---------|
| Internal network | `excorp-validate-vpn` | Verify VPN connection to internal network |
| CLI tools | `excorp-validate-credentials` | Verify API credentials are configured |
| Lab access | `excorp-setup-lab-access` | Configure lab environment access |
