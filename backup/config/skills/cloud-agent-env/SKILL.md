---
name: Cloud Agent Environment
description: Set up, verify and deploy an AI coding environment (Ubuntu + Node.js + Claude Code + OpenCode + Bun) on a server or in a container, and keep its config repo ready to push.
---

# Cloud Agent Environment

Use this skill when the task is to provision a machine (server, VM, container)
as an AI coding environment, install missing tooling, or deploy the
`ai-sol-opencode` environment.

## Workflow

1. **Inspect the target first**
   - OS and arch: `cat /etc/os-release`, `uname -m`
   - Existing tools: loop over `node npm git docker kubectl aws gcloud az terraform ansible claude bun` with `command -v`
   - Network: `curl -sI https://registry.npmjs.org`
   - Never assume; ARM64 needs different binaries than x86_64.

2. **Install only what is missing** (see `references/install-commands.md`)
   - apt packages, Node.js 22 LTS, then npm globals:
     `@anthropic-ai/claude-code`, `opencode-ai`, `bun`
   - Cloud CLIs from official installers, not guessed package names.
   - Docker daemon only works on kernels that allow it; on sandboxed
     containers (e.g. Android-kernel containers) install nothing and say so.

3. **Verify each install** with its version command and report exact versions.

4. **Scaffold the environment** if it does not exist yet: `Dockerfile`,
   `docker-compose.yml`, `setup-server.sh`, `.env.example`, `.gitignore`,
   `README.md`. Pin CLI versions in the Dockerfile for reproducible builds.

5. **Secrets**: API keys only through environment variables or the secret
   card. `.env` is always gitignored, `*.env.example` holds empty keys.

6. **Commit and push** the scaffold: `git init -b main`, commit, then
   `git remote add origin <url>` and push only after the user confirms the
   destination and provides credentials.

## Rules

- Do not invent package names: verify with `apt-cache policy <pkg>` or
  `npm view <pkg> version` before writing them into scripts.
- Report what could not be installed and why, instead of silently skipping.
- Empty or 0-byte uploaded archives are not extractable: ask for a re-upload.
- Keep unrelated system config untouched; no global npm upgrade unless asked.

## Verify the skill works

After deploying, run inside the target:

```bash
claude --version && opencode --version && bun --version
```
