# Springfield Max v7.0

Simpsons-themed autonomous workflow orchestrator for Claude Code. 17 specialized character agents with up to 50 iterations each.

## What's New in v7.0

- **Agent Teams** - Characters spin up parallel subagents for concurrent work
- **1M Token Context** - Full codebase awareness (~30K lines in single session)
- **Adaptive Thinking** - Auto-calibrates reasoning depth per subtask
- **Effort Levels** - Orchestrator assigns low/medium/high/max per phase
- **Context Compaction** - Long sessions auto-compact to prevent state loss

## Characters

| Character | Role |
|-----------|------|
| **Marge** | Prompt structuring |
| **Lisa** | Research & codebase exploration |
| **Quimby** | Decision routing (simple/complex) |
| **Frink** | Detailed planning |
| **Selma** | Design review |
| **Ned** | UX review |
| **Ralph** | Implementation (50 iterations) |
| **Wiggum** | Security analysis (OWASP) |
| **Smithers** | Code review |
| **Apu** | Performance analysis |
| **Barney** | Usability testing |
| **CBG** | QA verification |
| **Troy** | Documentation |
| **Burns** | Deployment |
| **Homer** | Skill architecture |
| **Bob** | Root cause analysis |
| **Coyote** | Peripheral vision scanning |

## Installation

### Claude Code

```bash
# Copy main skill
cp -r skills/springfield ~/.claude/skills/

# Copy character commands
cp commands/springfield*.md ~/.claude/commands/
```

### Clawdbot

```bash
cp -r . ~/.clawdbot/skills/springfield/
```

## Usage

In Claude Code:
```
/springfield "Build a user authentication system"
```

Or invoke specific characters:
```
/springfield-lisa "Research the auth patterns in this codebase"
/springfield-ralph "Implement the login form"
/springfield-wiggum "Security review the auth flow"
```

## License

MIT
