# Reflection

## 1. Which prompt did the most work?

I don't feel like there was one prompt that stood out as doing most of the work. The implementation was split into smaller tasks, which made the flow easier to follow and allowed each step to be reviewed separately.

The only prompt that took longer was the code-review prompt, since it required reviewing the implementation and considering the suggested improvements.

## 2. Where did you have to step in?

Claude initially assumed that a comment's parent tweet would have no resources, so it proposed that the tweet's resources would be empty.

I had to step in and clarify that the parent tweet already has its own resources. The comment should have its own resources, while the parent tweet should keep its existing resources. The requirement was that the two sets of resources remain separate.

See **User Prompt #8** in `PROMPTS.md`, where I explained this to Claude.

## 3. What would you put in `CLAUDE.md` so you wouldn't have to next time?

I started by completing `CLAUDE.md` at the beginning of the task. I felt that it was strong enough and contained good rules for guiding the implementation.

During the implementation I noticed that some parts of the implementation still relied on assumptions that were not explicitly documented in `CLAUDE.md`. For example, the relationship between a comment, its parent tweet, and their respective resources. Exact the part that I needed to explain to Claude again.

Also, while writing the code, Claude added comments to some methods or lines. This was a rule I had missed — I should have explicitly told it that the code did not need additional documentation in the form of comments.

These are the rules I should have added to `CLAUDE.md` from the start.
