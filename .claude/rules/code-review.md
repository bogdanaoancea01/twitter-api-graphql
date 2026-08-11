# Code Review

Configuration for the `code-review` skill. Only non-default choices are recorded here;
everything unlisted uses the skill's built-in behaviour.

## Build verification

This project has no CI, so there are no status checks to consult. Verify the build by
running the suite locally before reviewing any code:

```
bundle exec rspec
bundle exec rubocop
```

If either fails, pause the review and report the failure — a broken build can't be trusted.
Distinguish pre-existing failures from ones the change introduced.

## Project-specific checks

Apply these in addition to the skill's default checks:

1. **N+1 queries in GraphQL resolvers.** Flag resolvers that load associations per-node
   without batching. Nested types (e.g. `tweet → resources`) are the usual culprits.
2. **External HTTP must be stubbed in tests.** `webmock` is installed. Flag any test that
   could reach the real network — the scraping service calls out to live URLs, so its specs
   must stub those requests rather than depend on them.
3. **Service objects stay thin at the edges.** Business logic belongs in `app/services`,
   following the existing scraping and builder service pattern — not in GraphQL types,
   mutations, or jobs. Flag logic that leaks into those layers.

## Not configured

- **Posting mechanics** — reviews are printed in the conversation, not posted to GitHub.
  The `gh` CLI is not installed on this machine, so PR posting is unavailable until it is.
  Because nothing is posted, the re-review thread-handling modes do not apply.
- **CI integration** — no `.github/workflows/code-review.yml`. Reviews are run manually.
