<!-- engineering-workflow:managed v0.1.0 -->
# Project Instructions (Claude Code)

The rules for every agent working on this project, including the reading
order, risk gates and project conventions, live in `AGENTS.md`. They are
imported here so there is a single copy to maintain:

@AGENTS.md

## Claude Code specifics

If the `codex` plugin (codex-plugin-cc) is installed, `/codex:review` and
`/codex:adversarial-review` MAY be used as the independent-review step for
HIGH/CRITICAL work, since Codex starts without this conversation. Its
absence must never block work — fall back to a human reviewer or another
agent. Other skill packs (e.g. gstack) are optional tools inside these
gates, never a replacement for them; a review run in this same session is
self-review, whatever tool runs it.
