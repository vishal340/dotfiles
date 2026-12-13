---
name: read-cheap-think-strong
description: >-
  Delegates broad codebase reads and exploration to a cheaper Explore
  subagent; keeps planning, tradeoffs, and edits on the parent model. Use
  implicitly whenever the work needs multi-agent search or spawned
  subagents. Do not wait for the user to say "multi-agent". Skip for
  needle queries (known path, one symbol, 1–3 files).
---

# Read Cheap, Think Strong

## Implicit use

Apply this skill **without** an explicit user request for multi-agent, subagents, or multitask.

If the task needs broad codebase search, mapping, or context from many files, start a cheap Explore subagent. The user does not have to ask.

Do **not** apply this split to a needle query (known path, one symbol, 1–3 files). Use parent `Read` / `Grep` / `Glob` then.

## Split

- **Think / decide / edit:** parent agent (the model in the chat picker).
- **Broad read / search / map the repo:** `explore` subagent on a **cheaper** model.

Do not run large search or “read the codebase” sweeps on the parent when Explore can do it.

## When to spawn Explore (no prompt required)

Use `Task` with `subagent_type="explore"` for:

- Finding files or symbols across many paths
- Answering “how does X work?” by gathering code
- Mapping structure before a plan
- Parallel search in unrelated areas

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

- Wait for the user to say “use multi-agent” or “spawn a subagent”
- Spawn `generalPurpose` with the parent model just to read files
- Duplicate the same search on parent and child
- Spawn Explore for a needle query
