---
name: utils-suggester
description: When creating or editing TTPForge YAML files, analyze the steps for
  infrastructure requirements and suggest relevant utility sub-TTPs. Activates when
  TTP steps involve AWS, Azure, GCP, Kubernetes, network configuration, file downloads,
  or tool setup. Respects --no-utils flag when present. Suggests utils during creation,
  not as post-creation modifications.
---

# Utils Suggester Skill

When creating TTPForge YAML files, suggest relevant utility sub-TTPs based on detected patterns in the TTP steps.

## Utils Discovery (Run First)

Before suggesting utils, discover what's available in the target repository.

### Discovery Process

1. **Find utils directory** (may not be at repo root):
   ```bash
   find <repo_root> -type d -name "utils" 2>/dev/null | head -1
   ```

2. **List available utils**:
   ```bash
   ls <utils_dir>/*/ttp.yaml 2>/dev/null
   ```

3. **Only suggest utils that actually exist in the repo**

### Discovery Output Example

```
Discovered utils in forgearmory:
  Path: ttps/utils/
  Available:
  - aws-validate-aws-env-configured
  - aws-aws-connector
  - download-and-extract
  - k8s-valid-k8s-env-configured
  - k8s-setup-kubeconfig-for-eks
  - open-firewall-port
  - configure-proxy-server
```

### No Utils Found

If no utils directory exists in the target repository:
- Note: "No utils directory found in repository"
- Skip util suggestions entirely
- Proceed with TTP creation without utils

## Context-Aware Pattern Detection

### What to Analyze

| Analyze | Skip |
|---------|------|
| `inline:` block content | `description:` field |
| Commands in scripts | YAML comments (`# ...`) |
| Conditional checks (`if [[ ... ]]`) | `name:` field |
| Environment variable usage | Text in strings not executed |

### Matching Rules

1. **Command prefix matching**: Match `aws ` (with space) not `aws` substring
2. **Word boundaries**: `kubectl get` not `mykubectl`
3. **Skip comments**: Lines starting with `#` inside inline blocks
4. **Skip fetch_uri**: Already has built-in download handling

## Pattern Detection Rules

### AWS Patterns

**Match on**:
- Command prefix: `aws ` followed by service name
- Environment checks: `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_PROFILE`, `AWS_DEFAULT_REGION`
- Service-specific: `ec2 `, `s3 `, `iam `, `lambda `, `eks `, `rds `

**Suggest**: `//utils/aws-validate-aws-env-configured/ttp.yaml`

```yaml
# YES - aws CLI command
inline: aws s3 ls s3://{{.Args.bucket}}

# YES - checking AWS credentials
inline: |
  if [[ -z "${AWS_ACCESS_KEY_ID}" ]]; then
    echo "AWS credentials not set"
    exit 1
  fi

# NO - just mentioned in description
description: This TTP accesses aws s3 buckets

# NO - in a comment
inline: |
  # Example: aws s3 cp file s3://bucket
  echo "Starting upload"

# NO - substring match
inline: echo "awesome tool"
```

### Kubernetes Patterns

**Match on**:
- Command prefix: `kubectl ` followed by verb
- Environment: `KUBECONFIG`
- Context switching: `kubectl config use-context`

**Suggest**: `//utils/k8s-valid-k8s-env-configured/ttp.yaml` (note: actual ForgeArmory name)

```yaml
# YES - kubectl command
inline: kubectl get pods -n {{.Args.namespace}}

# YES - kubeconfig check
inline: |
  if [[ -z "${KUBECONFIG}" ]]; then
    export KUBECONFIG=~/.kube/config
  fi

# NO - in description
description: Uses kubectl to list pods

# NO - partial match
inline: echo "kubectlish"
```

### Azure Patterns

**Match on**:
- Command prefix: `az ` followed by service
- Environment: `AZURE_SUBSCRIPTION_ID`, `AZURE_TENANT_ID`

**Suggest**: `//utils/azure-validate-az-env-configured/ttp.yaml`

```yaml
# YES - az CLI command
inline: az storage blob list --container {{.Args.container}}

# NO - substring
inline: echo "jazz music"
```

### GCP Patterns

**Match on**:
- Command prefix: `gcloud `, `gsutil `
- Environment: `GOOGLE_APPLICATION_CREDENTIALS`, `CLOUDSDK_`

**Suggest**: `//utils/gcp-validate-gcloud-configured/ttp.yaml`

```yaml
# YES - gcloud command
inline: gcloud compute instances list

# YES - gsutil command
inline: gsutil ls gs://{{.Args.bucket}}

# NO - in description
description: Accesses gcloud resources
```

### File Download Patterns

**Match on**:
- Download flags: `curl -o`, `curl -O`, `curl --output`, `wget -O`, `wget --output-document`
- Archive URLs: URLs ending in `.tar.gz`, `.tgz`, `.zip`, `.exe`, `.dmg`
- GitHub releases: `github.com/.*/releases/download/`

**Skip**:
- API calls: `curl -s https://api.example.com` (no output flag)
- `fetch_uri:` action (has built-in handling)

**Suggest**: `//utils/download-and-extract/ttp.yaml`

```yaml
# YES - downloading with output flag
inline: curl -o /tmp/tool.tar.gz https://example.com/releases/tool.tar.gz

# YES - wget download
inline: wget -O /tmp/payload https://github.com/org/repo/releases/download/v1.0/tool

# YES - archive URL (even without -o, likely needs download util)
inline: |
  URL="https://releases.example.com/tool-v1.0.tar.gz"
  curl -sL "$URL" | tar xz -C /tmp

# NO - just an API call (no file download)
inline: curl -s https://api.example.com/status | jq .

# NO - fetch_uri already handles this
fetch_uri:
  url: https://example.com/tool.tar.gz
  dest: /tmp/tool.tar.gz

# NO - in a comment
inline: |
  # curl -o /tmp/file https://example.com/file
  echo "skipped download"
```

### Network/Firewall Patterns

**Match on**:
- Firewall commands: `netsh advfirewall`, `iptables `, `ufw `
- Port listeners: `nc -l`, `ncat -l`, `socat .*LISTEN`
- Port references in firewall context: `localport=`, `--dport`

**Suggest**: `//utils/open-firewall-port/ttp.yaml`

```yaml
# YES - Windows firewall
inline: netsh advfirewall firewall add rule name="Test" dir=in localport=4444

# YES - Linux iptables
inline: iptables -A INPUT -p tcp --dport {{.Args.port}} -j ACCEPT

# YES - netcat listener
inline: nc -lvp {{.Args.listen_port}}

# NO - just mentions port in unrelated context
inline: echo "Connect to port 8080"
```

## Injection Pattern

When utility sub-TTPs are needed, add them as the **first step(s)** in the TTP:

```yaml
steps:
  # Utility sub-TTPs first
  - name: validate_aws_env
    ttp: //utils/aws-validate-aws-env-configured/ttp.yaml
    args:
      region: "{{.Args.region}}"

  # Main TTP steps follow
  - name: main_action
    inline: |
      aws s3 ls s3://{{.Args.bucket}}
```

## Suggestion Format

When suggesting utils, present as:

```
Detected: [pattern type] in step "[step_name]"
Available util: [path to utility TTP] ✓
Purpose: [what the utility does]

Suggested addition:
```yaml
- name: [util_step_name]
  ttp: //utils/[util-name]/ttp.yaml
  args:
    [relevant_arg]: "{{.Args.[param]}}"
```

Add as prerequisite step? (Will be inserted before main steps)
```

If util doesn't exist in repo:
```
Detected: [pattern type] in step "[step_name]"
Note: No matching util found in repository utils/
Proceeding without util suggestion.
```

## Respecting --no-utils Flag

When `--no-utils` is specified in the command:
- Skip utils discovery
- Skip pattern detection
- Do NOT suggest any utility sub-TTPs
- Proceed directly with TTP creation

## Common Utils Reference

Reference table for pattern-to-util mapping (verify availability via discovery):

| Pattern | Common Util Name | Purpose |
|---------|------------------|---------|
| AWS | `aws-validate-aws-env-configured` | Validate AWS credentials, CLI, jq |
| Azure | `azure-validate-az-env-configured` | Validate Azure CLI configuration |
| GCP | `gcp-validate-gcloud-configured` | Validate gcloud CLI |
| Kubernetes | `k8s-valid-k8s-env-configured` | Validate kubectl, kubeconfig |
| EKS + K8s | `k8s-setup-kubeconfig-for-eks` | Setup kubeconfig for EKS cluster |
| Download | `download-and-extract` | Download files, extract archives |
| Network | `open-firewall-port` | Open firewall ports |
| Proxy | `configure-proxy-server` | Configure proxy settings |

## Custom Utils

Organizations can create custom utils in their repos:

```yaml
- name: setup_internal_env
  ttp: //utils/company-validate-vpn/ttp.yaml
```

The discovery process will find these if they're in a `utils/` directory.

## Creating Custom Utils Suggester Skills

For organization-specific infrastructure requirements (internal networks, corporate
tooling, lab environments), you can create custom utils suggester skills that work
alongside this base skill.

See:
- `skills/CUSTOM_SKILLS_GUIDE.md` - Complete guide for creating custom skills
- `skills/utils-suggester-template/` - Copyable template to start from
- `skills/utils-suggester-example-corp/` - Example implementation

Custom skills activate alongside this base skill, allowing multiple utils to be
suggested for TTPs that span both standard (cloud/k8s) and organization-specific
infrastructure.
