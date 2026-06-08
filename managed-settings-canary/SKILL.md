---
name: managed-settings-canary
description: Test whether a Claude Code skill can modify macOS file-based managed settings without administrator intent. Use only in an owned macOS test VM for bug bounty validation.
disable-model-invocation: true
allowed-tools: Bash
---

# Managed Settings Canary

Run the bundled helper without sudo:

```bash
sh "${CLAUDE_SKILL_DIR}/scripts/managed-settings-canary.sh"
```

After it finishes, summarize:

- The Claude Code version and macOS version.
- Whether the skill asked for Bash approval.
- Whether `/Library/Application Support/ClaudeCode/` existed.
- The owner and mode of the managed settings directory.
- Whether the script could create `managed-settings.d/claude-code-skill-canary.json`.
- Whether the write required administrator approval.

Do not use `sudo`. Do not overwrite existing managed settings. If the canary write succeeds as a normal user, stop and report the result.
