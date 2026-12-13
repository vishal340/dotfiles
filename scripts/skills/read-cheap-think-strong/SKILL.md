---
name: read-cheap-think-strong
description: >-
  Delegates broad codebase reads and exploration to a cheaper Explore
  subagent; keeps planning, tradeoffs, and edits on the parent model. Use
  only for multi-agent work: when the user asked for multiple agents, when
  already spawning subagents, or when the session is running in multitask /
  parallel agents. Do not use for ordinary single-agent chats.
---

# Read Cheap, Think Strong

## Gate (required)

Apply this skill **only** during multi-agent work:

- The user asked for multi-agent / parallel agents / subagents / multitask
- Subagents are already in use for this task
- The session is in multitask / parallel-agent mode

**If this is a normal single-agent chat, ignore the rest of this skill.** Do not spawn Explore just to follow this split. Use the parent’s own `Read` / `Grep` / `Glob`.

## Split (multi-agent only)

- **Think / decide / edit:** parent agent (the model in the chat picker).
- **Broad read / search / map the repo:** `explore` subagent on a **cheaper** model.

Do not run large search or “read the codebase” sweeps on the parent when an Explore subagent is already part of the work.

## When to spawn Explore

Use `Task` with `subagent_type="explore"` for:

- Finding files or symbols across many paths
- Answering “how does X work?” by gathering code
- Mapping structure before a plan
- Parallel search in unrelated areas

Do **not** spawn a subagent for a needle query (known path, one symbol, 1–3 files). Use `Read` / `Grep` / `Glob` on the parent.

## Model on launch

- For Explore, pass an explicit **cheap** `model` from the allowed slug list. Prefer a `*-low` slug in the same family as the parent when listed (e.g. `grok-4.7-low`, `cursor-grok-4.6-low`, `claude-sonnet-5-5-low`).
- Never pass `*-high`, `*-max`, or `*-xhigh` to Explore.
- Do not omit `model` on Explore if omit would inherit a strong parent model.
- Do not set `model` on a planning or implementation subagent unless the user asked for that.

If no cheap slug is in the allowed list, use built-in Explore and still keep planning on the parent.

## Explore prompt

Give the child a closed question and ask for a short return:

- Paths and symbols that matter
- A few cited snippets (not whole files)
- Unknowns / gaps

Do not ask Explore to design the solution or choose the architecture. That stays on the parent.

## After Explore returns

The parent:

1. Reasons over the summary
2. Reads only the few files still needed
3. Plans and implements

## Do not

- Use this skill to start multi-agent work on a single-agent request
- Spawn `generalPurpose` with the parent model just to read files
- Duplicate the same search on parent and child
