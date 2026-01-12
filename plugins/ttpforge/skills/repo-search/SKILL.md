---
name: repo-search
description: When users ask about finding existing TTPs, searching for implementations,
  or looking for examples, search configured TTP repositories using ttpforge commands.
  Activates on requests to find, search, discover, locate, or browse existing TTPs.
  Also activates when users ask if a TTP already exists before creating a new one.
---

# TTP Repository Search Skill

Search TTPForge repositories for existing TTPs when users want to find implementations.

## Activation Triggers

- "find existing TTPs for..."
- "search for TTPs that..."
- "is there already a TTP for..."
- "look for examples of..."
- "discover TTPs related to..."
- "what TTPs exist for..."
- "browse available TTPs"

## Search Commands

### List All TTPs
```bash
ttpforge list ttps
```

### Filter by Repository
```bash
ttpforge list ttps --repo forgearmory
ttpforge list ttps --repo examples
```

### Advanced Search with Filters
```bash
# By MITRE technique
ttpforge enum ttps --technique T1055

# By MITRE tactic
ttpforge enum ttps --tactic TA0003

# By platform
ttpforge enum ttps --platform linux
ttpforge enum ttps --platform windows
ttpforge enum ttps --platform darwin

# By sub-technique
ttpforge enum ttps --sub-tech T1053.005

# By author
ttpforge enum ttps --author meta

# Combined filters
ttpforge enum ttps --repo forgearmory --platform linux --tactic TA0003
```

### Show TTP Details
```bash
ttpforge show ttp forgearmory//ttps/persistence/cron/crontab-entry.yaml
```

## Search Workflow

1. **List repositories**: `ttpforge list repos`
2. **Search with filters**: Based on user's query
3. **Present results**: Show matching TTPs with brief descriptions
4. **Offer details**: Option to show full TTP content

## Keyword-to-Filter Mapping

### Tactic Keywords (all 14 tactics)

| User Keywords | ttpforge Filter | Tactic |
|---------------|-----------------|--------|
| "recon", "scanning", "OSINT", "enumeration", "information gathering" | `--tactic TA0043` | Reconnaissance |
| "infrastructure", "payload", "staging", "tooling", "capability" | `--tactic TA0042` | Resource Development |
| "initial access", "phishing", "exploit", "foothold", "entry" | `--tactic TA0001` | Initial Access |
| "execution", "run", "execute", "script", "command" | `--tactic TA0002` | Execution |
| "persistence", "backdoor", "implant", "maintain access" | `--tactic TA0003` | Persistence |
| "privesc", "privilege escalation", "elevation", "sudo", "root" | `--tactic TA0004` | Privilege Escalation |
| "evasion", "defense evasion", "bypass", "disable", "hide" | `--tactic TA0005` | Defense Evasion |
| "credential", "password", "dump", "keylog", "hash" | `--tactic TA0006` | Credential Access |
| "discovery", "enumerate", "survey", "recon internal" | `--tactic TA0007` | Discovery |
| "lateral", "lateral movement", "pivot", "spread", "move" | `--tactic TA0008` | Lateral Movement |
| "collection", "collect", "gather", "stage", "archive" | `--tactic TA0009` | Collection |
| "c2", "command and control", "beacon", "callback", "tunnel" | `--tactic TA0011` | Command and Control |
| "exfil", "exfiltration", "steal", "extract", "upload" | `--tactic TA0010` | Exfiltration |
| "impact", "destroy", "ransomware", "wipe", "encrypt", "disrupt" | `--tactic TA0040` | Impact |

### Platform Keywords

| User Keywords | ttpforge Filter |
|---------------|-----------------|
| "Windows", "win", "powershell", "cmd" | `--platform windows` |
| "Linux", "ubuntu", "centos", "bash" | `--platform linux` |
| "macOS", "mac", "darwin", "apple" | `--platform darwin` |
| "cloud", "AWS", "Azure", "GCP" | (grep for cloud provider) |
| "kubernetes", "k8s", "container" | (grep for k8s) |

### Common Technique Keywords

| User Keywords | ttpforge Filter |
|---------------|-----------------|
| "cron", "scheduled task", "at job" | `--technique T1053` |
| "process injection", "inject" | `--technique T1055` |
| "credential dump", "LSASS", "mimikatz" | `--technique T1003` |
| "SSH", "remote service" | `--technique T1021` |
| "registry", "run key" | `--technique T1547` |

## Result Presentation

When search returns results:

```
Found X TTPs matching your query:

1. forgearmory//ttps/persistence/cron/crontab-entry.yaml
   - Persistence via crontab entry

2. forgearmory//ttps/persistence/systemd/service-create.yaml
   - Persistence via systemd service

Would you like to:
(1) View details of a specific TTP
(2) Run one of these TTPs
(3) Create a new TTP based on one of these
```

## No Results Handling

When no results found:

```
No existing TTPs found matching "[query]".

Would you like to:
(1) Broaden the search criteria
(2) Create a new TTP for this technique
```

## Integration with Creation Workflow

When `search_before_create` setting is enabled:
1. Automatically search for existing TTPs before creating new ones
2. Present similar TTPs as options
3. Allow user to reuse, modify, or create new

## Example Searches

### Find persistence TTPs for Linux
```bash
ttpforge enum ttps --tactic TA0003 --platform linux
```

### Find all credential dumping TTPs
```bash
ttpforge enum ttps --tactic TA0006
```

### Find AWS-related TTPs
```bash
ttpforge list ttps | grep -i aws
```

### Find TTPs with specific technique
```bash
ttpforge enum ttps --technique T1003  # Credential Dumping
```
