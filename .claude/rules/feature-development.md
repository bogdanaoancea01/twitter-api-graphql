# Feature Development

Configuration for the `feature-development` skill. Only non-default choices are recorded
here; everything unlisted uses the skill's defaults.

## Branch naming

Do **not** use the skill default (`feature/<slug>` from `main`). This repo follows a
week-based convention:

```
twitter-api-<topic>-week-<N>
```

Branch from the **current working branch**, not `main`. Determine the next `N` by
inspecting existing local and remote branches (`git branch -a`) rather than assuming.
If the topic or week number is ambiguous, ask before branching.

## Review hand-off

The `code-review` skill is installed for this project — delegate the hand-off review to it
rather than using the skill's inline checklist.
