---
name: mitre-mapping
description: When creating TTPs, suggest appropriate MITRE ATT&CK mappings based on
  the attack technique being implemented. Activates when discussing tactics, techniques,
  persistence, discovery, credential access, lateral movement, exfiltration, privilege
  escalation, defense evasion, reconnaissance, initial access, execution, collection,
  command and control, impact, or other attack phases. Helps ensure accurate MITRE
  coverage in TTP metadata.
---

# MITRE ATT&CK Mapping Skill

> **ATT&CK Version:** v15.1 (October 2024)
> **Future Enhancement:** MCP integration for real-time data (see .improvements/MITRE_MCP_INTEGRATION.md)

Suggest appropriate MITRE ATT&CK mappings when creating or reviewing TTPs.

## Mapping Format

```yaml
mitre:
  tactics:
    - "TA00XX TacticName"
  techniques:
    - "T#### TechniqueName"
  subtechniques:
    - "T####.### SubtechniqueName"
```

## All 14 MITRE ATT&CK Tactics

| ID | Tactic | Description |
|----|--------|-------------|
| TA0043 | Reconnaissance | Gathering information to plan future operations |
| TA0042 | Resource Development | Establishing resources to support operations |
| TA0001 | Initial Access | Gaining initial foothold in the environment |
| TA0002 | Execution | Running malicious code |
| TA0003 | Persistence | Maintaining presence across restarts |
| TA0004 | Privilege Escalation | Gaining higher-level permissions |
| TA0005 | Defense Evasion | Avoiding detection |
| TA0006 | Credential Access | Stealing credentials |
| TA0007 | Discovery | Learning about the environment |
| TA0008 | Lateral Movement | Moving through the environment |
| TA0009 | Collection | Gathering data of interest |
| TA0011 | Command and Control | Communicating with compromised systems |
| TA0010 | Exfiltration | Stealing data |
| TA0040 | Impact | Manipulating, interrupting, or destroying systems |

---

## Mappings by Tactic

### TA0043 Reconnaissance

| Pattern | Technique |
|---------|-----------|
| Active scanning | T1595 Active Scanning |
| Port scanning | T1595.001 Scanning IP Blocks |
| Vulnerability scanning | T1595.002 Vulnerability Scanning |
| Search open websites | T1593 Search Open Websites/Domains |
| Gather victim org info | T1591 Gather Victim Org Information |
| Gather victim identity info | T1589 Gather Victim Identity Information |
| Phishing for information | T1598 Phishing for Information |

### TA0042 Resource Development

| Pattern | Technique |
|---------|-----------|
| Acquire infrastructure | T1583 Acquire Infrastructure |
| Compromise infrastructure | T1584 Compromise Infrastructure |
| Develop capabilities | T1587 Develop Capabilities |
| Obtain capabilities | T1588 Obtain Capabilities |
| Stage capabilities | T1608 Stage Capabilities |

### TA0001 Initial Access

| Pattern | Technique |
|---------|-----------|
| Phishing attachment | T1566.001 Spearphishing Attachment |
| Phishing link | T1566.002 Spearphishing Link |
| Drive-by compromise | T1189 Drive-by Compromise |
| Exploit public-facing app | T1190 Exploit Public-Facing Application |
| External remote services | T1133 External Remote Services |
| Valid accounts | T1078 Valid Accounts |
| Supply chain compromise | T1195 Supply Chain Compromise |

### TA0002 Execution

| Pattern | Technique |
|---------|-----------|
| PowerShell | T1059.001 PowerShell |
| Windows Command Shell (cmd) | T1059.003 Windows Command Shell |
| Unix Shell (bash/sh) | T1059.004 Unix Shell |
| Python | T1059.006 Python |
| JavaScript | T1059.007 JavaScript |
| Scheduled Task/Job | T1053 Scheduled Task/Job |
| Windows Management Instrumentation | T1047 Windows Management Instrumentation |
| User Execution | T1204 User Execution |

**T1053 Sub-techniques:**
- T1053.002 At
- T1053.003 Cron
- T1053.005 Scheduled Task
- T1053.006 Systemd Timers
- T1053.007 Container Orchestration Job

### TA0003 Persistence

| Pattern | Technique |
|---------|-----------|
| Registry Run keys | T1547.001 Registry Run Keys / Startup Folder |
| Scheduled tasks | T1053.005 Scheduled Task |
| Cron jobs | T1053.003 Cron |
| Systemd services | T1543.002 Systemd Service |
| Windows services | T1543.003 Windows Service |
| SSH authorized_keys | T1098.004 SSH Authorized Keys |
| LaunchAgent (macOS) | T1543.001 Launch Agent |
| LaunchDaemon (macOS) | T1543.004 Launch Daemon |
| Login hooks | T1037 Boot or Logon Initialization Scripts |
| Account creation | T1136 Create Account |
| Web shell | T1505.003 Web Shell |
| Implant container image | T1525 Implant Internal Image |

**T1543 Sub-techniques (Create/Modify System Process):**
- T1543.001 Launch Agent
- T1543.002 Systemd Service
- T1543.003 Windows Service
- T1543.004 Launch Daemon

### TA0004 Privilege Escalation

| Pattern | Technique |
|---------|-----------|
| Sudo abuse | T1548.003 Sudo and Sudo Caching |
| SUID/SGID | T1548.001 Setuid and Setgid |
| Token manipulation | T1134 Access Token Manipulation |
| DLL hijacking | T1574.001 DLL Search Order Hijacking |
| DLL side-loading | T1574.002 DLL Side-Loading |
| Path interception | T1574.007 Path Interception by PATH Environment Variable |
| Exploitation | T1068 Exploitation for Privilege Escalation |
| Valid accounts | T1078 Valid Accounts |
| Scheduled task | T1053.005 Scheduled Task |

### TA0005 Defense Evasion

| Pattern | Technique |
|---------|-----------|
| Clear Windows Event Logs | T1070.001 Clear Windows Event Logs |
| Clear Linux logs | T1070.002 Clear Linux or Mac System Logs |
| File deletion | T1070.004 File Deletion |
| Timestomping | T1070.006 Timestomp |
| Indicator removal | T1070 Indicator Removal |
| Disable/modify tools | T1562.001 Disable or Modify Tools |
| Disable Windows Defender | T1562.001 Disable or Modify Tools |
| Masquerading | T1036 Masquerading |
| Obfuscation | T1027 Obfuscated Files or Information |
| Process injection | T1055 Process Injection |
| Rootkit | T1014 Rootkit |
| Virtualization/Sandbox evasion | T1497 Virtualization/Sandbox Evasion |

**T1055 Sub-techniques (Process Injection):**
- T1055.001 Dynamic-link Library Injection
- T1055.002 Portable Executable Injection
- T1055.003 Thread Execution Hijacking
- T1055.004 Asynchronous Procedure Call
- T1055.012 Process Hollowing

### TA0006 Credential Access

| Pattern | Technique |
|---------|-----------|
| LSASS memory | T1003.001 LSASS Memory |
| SAM database | T1003.002 Security Account Manager |
| NTDS.dit | T1003.003 NTDS |
| LSA Secrets | T1003.004 LSA Secrets |
| DCSync | T1003.006 DCSync |
| /etc/shadow | T1003.008 /etc/passwd and /etc/shadow |
| Keychain (macOS) | T1555.001 Keychain |
| Browser credentials | T1555.003 Credentials from Web Browsers |
| Windows Credential Manager | T1555.004 Windows Credential Manager |
| Keylogging | T1056.001 Keylogging |
| Brute force | T1110 Brute Force |
| Kerberoasting | T1558.003 Kerberoasting |

**T1003 Sub-techniques (OS Credential Dumping):**
- T1003.001 LSASS Memory
- T1003.002 Security Account Manager
- T1003.003 NTDS
- T1003.004 LSA Secrets
- T1003.005 Cached Domain Credentials
- T1003.006 DCSync
- T1003.007 Proc Filesystem
- T1003.008 /etc/passwd and /etc/shadow

### TA0007 Discovery

| Pattern | Technique |
|---------|-----------|
| System info (hostname, OS) | T1082 System Information Discovery |
| Network config | T1016 System Network Configuration Discovery |
| Process listing | T1057 Process Discovery |
| File/directory listing | T1083 File and Directory Discovery |
| Current user | T1033 System Owner/User Discovery |
| Permission groups | T1069 Permission Groups Discovery |
| Network connections | T1049 System Network Connections Discovery |
| Remote system discovery | T1018 Remote System Discovery |
| Network share discovery | T1135 Network Share Discovery |
| Password policy | T1201 Password Policy Discovery |
| Software discovery | T1518 Software Discovery |
| Cloud service discovery | T1526 Cloud Service Discovery |

### TA0008 Lateral Movement

| Pattern | Technique |
|---------|-----------|
| SSH | T1021.004 SSH |
| RDP | T1021.001 Remote Desktop Protocol |
| SMB/Windows Admin Shares | T1021.002 SMB/Windows Admin Shares |
| WinRM | T1021.006 Windows Remote Management |
| VNC | T1021.005 VNC |
| Pass the hash | T1550.002 Pass the Hash |
| Pass the ticket | T1550.003 Pass the Ticket |
| Internal spearphishing | T1534 Internal Spearphishing |
| Taint shared content | T1080 Taint Shared Content |

**T1021 Sub-techniques (Remote Services):**
- T1021.001 Remote Desktop Protocol
- T1021.002 SMB/Windows Admin Shares
- T1021.003 Distributed Component Object Model
- T1021.004 SSH
- T1021.005 VNC
- T1021.006 Windows Remote Management

### TA0009 Collection

| Pattern | Technique |
|---------|-----------|
| Archive data | T1560 Archive Collected Data |
| Archive via utility | T1560.001 Archive via Utility |
| Audio capture | T1123 Audio Capture |
| Clipboard data | T1115 Clipboard Data |
| Data from local system | T1005 Data from Local System |
| Data from network shared drive | T1039 Data from Network Shared Drive |
| Data from cloud storage | T1530 Data from Cloud Storage |
| Email collection | T1114 Email Collection |
| Screen capture | T1113 Screen Capture |
| Video capture | T1125 Video Capture |

### TA0011 Command and Control

| Pattern | Technique |
|---------|-----------|
| Web protocols (HTTP/HTTPS) | T1071.001 Web Protocols |
| DNS | T1071.004 DNS |
| Ingress tool transfer | T1105 Ingress Tool Transfer |
| Remote access tools | T1219 Remote Access Software |
| Proxy | T1090 Proxy |
| Multi-hop proxy | T1090.003 Multi-hop Proxy |
| Encrypted channel | T1573 Encrypted Channel |
| Non-standard port | T1571 Non-Standard Port |
| Protocol tunneling | T1572 Protocol Tunneling |

### TA0010 Exfiltration

| Pattern | Technique |
|---------|-----------|
| Exfil over C2 channel | T1041 Exfiltration Over C2 Channel |
| Exfil over web service | T1567 Exfiltration Over Web Service |
| Exfil to cloud storage | T1567.002 Exfiltration to Cloud Storage |
| Exfil over alternative protocol | T1048 Exfiltration Over Alternative Protocol |
| HTTP/HTTPS exfil | T1048.002 Exfiltration Over Asymmetric Encrypted Non-C2 Protocol |
| DNS exfil | T1048.003 Exfiltration Over Unencrypted Non-C2 Protocol |
| Automated exfiltration | T1020 Automated Exfiltration |
| Scheduled transfer | T1029 Scheduled Transfer |
| Data transfer size limits | T1030 Data Transfer Size Limits |

### TA0040 Impact

| Pattern | Technique |
|---------|-----------|
| Data destruction | T1485 Data Destruction |
| Data encrypted for impact | T1486 Data Encrypted for Impact |
| Defacement | T1491 Defacement |
| Disk wipe | T1561 Disk Wipe |
| Endpoint denial of service | T1499 Endpoint Denial of Service |
| Firmware corruption | T1495 Firmware Corruption |
| Inhibit system recovery | T1490 Inhibit System Recovery |
| Resource hijacking | T1496 Resource Hijacking |
| Service stop | T1489 Service Stop |
| System shutdown/reboot | T1529 System Shutdown/Reboot |

---

## Suggestion Format

When suggesting MITRE mappings (ATT&CK v15.1):

```
Based on the attack, I recommend:

Tactic: TA0003 Persistence
Technique: T1053 Scheduled Task/Job
Sub-technique: T1053.003 Cron

Related sub-techniques in T1053:
- T1053.002 At
- T1053.005 Scheduled Task (Windows)
- T1053.006 Systemd Timers
- T1053.007 Container Orchestration Job
```

## Multiple Mappings

Many TTPs span multiple tactics. Include all relevant mappings:

```yaml
mitre:
  tactics:
    - "TA0003 Persistence"
    - "TA0004 Privilege Escalation"
  techniques:
    - "T1053.005 Scheduled Task"
```

## Cross-Platform Considerations

| Technique | Windows | Linux | macOS |
|-----------|---------|-------|-------|
| T1053 Scheduled Task/Job | T1053.005 | T1053.003, T1053.006 | T1053.003 |
| T1543 System Process | T1543.003 | T1543.002 | T1543.001, T1543.004 |
| T1003 Credential Dumping | T1003.001-006 | T1003.007-008 | T1555.001 |

## References

- [MITRE ATT&CK](https://attack.mitre.org/)
- [ATT&CK Navigator](https://mitre-attack.github.io/attack-navigator/)
- [ATT&CK Techniques](https://attack.mitre.org/techniques/enterprise/)
