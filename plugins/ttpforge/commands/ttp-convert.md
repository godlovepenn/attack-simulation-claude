---
description: Convert Atomic Red Team tests to TTPForge format
argument-hint: <@atomic-test.yaml>
allowed-tools: [Task, Bash, Read, Write, Edit, Glob, Grep]
---

# TTP Convert (Framework Conversion)

Input: $ARGUMENTS

## Instructions

Use the framework-converter agent to convert Atomic Red Team YAML tests to TTPForge format.

### Supported Frameworks

- Atomic Red Team (primary)
- Other YAML-based attack frameworks (best effort)

### Conversion Mappings

| Atomic Red Team | TTPForge |
|-----------------|----------|
| `attack_technique` | `mitre.techniques` |
| `display_name` | `name` |
| `description` | `description` |
| `executor` | `executor` in steps |
| `command` | `inline` |
| `cleanup_command` | `cleanup` |
| `input_arguments` | `args` |
| `#{variable}` | `{{.Args.variable}}` |

### Workflow

1. Read input Atomic Red Team YAML
2. Create TTPForge scaffold with `ttpforge create ttp`
3. Map schema elements
4. Convert variable syntax
5. Validate output

## Pre-flight Check

!`which ttpforge 2>/dev/null || echo "WARNING: ttpforge binary not found in PATH"`

## Available Repositories

!`ttpforge list repos 2>/dev/null || echo "Note: No TTP repositories configured. Run 'ttpforge init' first."`
