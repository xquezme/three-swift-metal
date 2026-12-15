# Install the three-swift skill

The skill lives in this repository at `skills/three-swift/`. Copy or symlink the whole folder into a skills directory that your harness reads. Keep the folder name `three-swift` so the path ends with `three-swift/SKILL.md`.

Do not commit harness-local files. The repository `.gitignore` excludes the local directories listed below.

## Claude Code

Project-local:

```bash
mkdir -p .claude/skills
cp -R skills/three-swift .claude/skills/
```

User-wide:

```bash
mkdir -p ~/.claude/skills
cp -R skills/three-swift ~/.claude/skills/
```

## Codex

Project-local:

```bash
mkdir -p .codex/skills
cp -R skills/three-swift .codex/skills/
```

User-wide:

```bash
mkdir -p ~/.codex/skills
cp -R skills/three-swift ~/.codex/skills/
```

## Cursor

Project-local:

```bash
mkdir -p .cursor/skills
cp -R skills/three-swift .cursor/skills/
```

User-wide:

```bash
mkdir -p ~/.cursor/skills
cp -R skills/three-swift ~/.cursor/skills/
```

If your Cursor version does not load skills from `.cursor/skills/`, add a project rule at `.cursor/rules/three-swift.mdc`:

```markdown
---
description: ThreeSwift rules and Three.js migration guidance.
alwaysApply: true
---

Read `skills/three-swift/SKILL.md` before editing ThreeSwift code. Load files from `skills/three-swift/references/` when the task needs them.
```

## Hermes

```bash
mkdir -p ~/.hermes/skills
cp -R skills/three-swift ~/.hermes/skills/
```

## Other harnesses

Some harnesses read project instruction files instead of a skills directory. Add a small rule that points to the skill:

```markdown
Read `skills/three-swift/SKILL.md` before editing ThreeSwift code. Load files from `skills/three-swift/references/` when the task needs them.
```

Use the file or folder for your harness:

| Harness | Instruction file |
| --- | --- |
| Cursor | `.cursor/rules/three-swift.mdc` or `.cursor/skills/` |
| Windsurf | `.windsurf/rules/three-swift.md` |
| Cline | `.clinerules/three-swift.md` |
| Continue | `.continue/rules/three-swift.md` |
| GitHub Copilot | `.github/copilot-instructions.md` |
| Gemini CLI | `GEMINI.md` |
| Aider | Add `skills/three-swift/SKILL.md` and its references to `read:` in `.aider.conf.yml` |

For other Agent Skills-compatible harnesses, copy the folder into the skills directory so the path is `<agent-skills-directory>/three-swift/SKILL.md`:

```bash
cp -R skills/three-swift <agent-skills-directory>/
```

Keep these harness-local files out of commits. Only `skills/three-swift/` belongs in the repository.

## Verify

Start a new session in your harness and ask it to work in the ThreeSwift repository, or ask it to translate Three.js code:

```js
const mesh = new THREE.Mesh(
  new THREE.BoxGeometry(),
  new THREE.MeshNormalMaterial()
);
```

The harness should load this skill and produce `ThreeSwift` code using `Mesh(geometry: BoxGeometry(), material: MeshNormalMaterial())` inside `@MainActor` code.
