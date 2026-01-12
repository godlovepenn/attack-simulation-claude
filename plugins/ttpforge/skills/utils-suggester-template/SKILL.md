---
name: utils-suggester-CHANGEME
description: |
  [CUSTOMIZE] Suggest utility sub-TTPs for [YOUR DOMAIN] when creating TTPForge
  YAML files. Activates when TTP steps involve [YOUR KEYWORDS]. Works alongside
  the base utils-suggester skill.
---

# Custom Utils Suggester: [YOUR DOMAIN NAME]

> **Template Instructions**: Copy this directory, rename it, and customize the
> sections below. Delete this instruction block when done.

This skill suggests utility sub-TTPs for [describe your domain] based on
detected patterns in TTP steps.

## When This Skill Activates

This skill activates when creating TTPs that involve:
- [List your activation triggers]
- [e.g., "internal network access", "corporate VPN", "custom tooling"]

## Utils Discovery

### Custom Utils Location

Your utils should be located in your TTP repository:
```
your-repo/
└── utils/
    └── your-util-name/
        └── ttp.yaml
```

### Discovery Command
```bash
# Find your custom utils directory
find <repo_root> -type d -name "utils" 2>/dev/null

# List available utils
ls <utils_dir>/*/ttp.yaml 2>/dev/null
```

## Pattern Detection Rules

### [Pattern Category 1]

**Match on**:
- Command prefix: `your-command `
- Environment variables: `YOUR_ENV_VAR`
- Keywords: `keyword1`, `keyword2`

**Suggest**: `//utils/your-util-name/ttp.yaml`

**Purpose**: [What this util validates/sets up]

```yaml
# YES - should trigger suggestion
inline: your-command --flag value

# YES - environment check
inline: |
  if [[ -z "${YOUR_ENV_VAR}" ]]; then
    echo "Not configured"
    exit 1
  fi

# NO - just mentioned in description
description: Uses your-command to do something

# NO - in a comment
inline: |
  # your-command example
  echo "actual command"

# NO - substring match
inline: echo "not-your-command"
```

### [Pattern Category 2]

**Match on**:
- [Your match criteria]

**Suggest**: `//utils/another-util/ttp.yaml`

**Purpose**: [What this util does]

```yaml
# YES - trigger examples

# NO - skip examples
```

## Context-Aware Matching

Follow these rules to avoid false positives:

| Analyze | Skip |
|---------|------|
| `inline:` block content | `description:` field |
| Commands in scripts | YAML comments (`# ...`) |
| Environment variable checks | `name:` field |
| Actual executable content | Text not executed |

### Matching Best Practices

1. **Use command prefixes**: Match `cmd ` (with space) not `cmd` substring
2. **Check word boundaries**: Avoid matching partial words
3. **Skip comments**: Lines starting with `#` in inline blocks
4. **Consider context**: Is this actually executed or just documentation?

## Suggestion Format

When suggesting utils, present consistently:

```
Detected: [pattern type] in step "[step_name]"
Available util: //utils/[util-name]/ttp.yaml ✓
Purpose: [what the utility does]

Suggested addition:
```yaml
- name: [descriptive_step_name]
  ttp: //utils/[util-name]/ttp.yaml
  args:
    [arg_name]: "{{.Args.[param]}}"
```

Add as prerequisite step? (Will be inserted before main steps)
```

If util doesn't exist:
```
Detected: [pattern type] in step "[step_name]"
Note: No matching util found in repository utils/
Consider creating: //utils/[suggested-util-name]/ttp.yaml
```

## Integration with Base Skill

This custom skill works alongside the base `utils-suggester` skill:

- **Base skill**: Covers AWS, Azure, GCP, Kubernetes, downloads, network
- **This skill**: Covers [your domain]

Both skills can suggest utils for the same TTP if patterns from both domains
are detected. Utils are added as first steps in order of detection.

## Respecting --no-utils Flag

When `--no-utils` is specified:
- Skip all pattern detection
- Do NOT suggest any utility sub-TTPs
- This applies to ALL utils-suggester skills (base and custom)

## Utils Reference

| Pattern | Util Name | Purpose |
|---------|-----------|---------|
| [Pattern 1] | `your-util-1` | [Purpose] |
| [Pattern 2] | `your-util-2` | [Purpose] |

---

## Template Checklist

Before using this skill, ensure you have:

- [ ] Renamed the skill directory from `utils-suggester-template`
- [ ] Updated `name:` in frontmatter (must be unique)
- [ ] Updated `description:` with your activation triggers
- [ ] Defined at least one pattern category
- [ ] Created the corresponding util TTPs in your repo
- [ ] Added YES/NO examples for each pattern
- [ ] Removed this checklist and instruction blocks
