# Personal preferences

## Package manager

In Node/JS projects, use `pnpm`. Not npm, not yarn, not npx — use `pnpm exec`
for local binaries and `pnpm dlx` for one-off packages. The exception is a
project whose lockfile shows another package manager: use that one there. This
applies only to project dependencies and scripts; other ecosystems use their
own tooling.

For global or system-wide tools, I mostly use Homebrew (`brew`), so prefer a
`brew` formula. Some Node tools are better installed globally with `pnpm`
(`pnpm add -g`) — never with npm or yarn. Either way, ask before installing
anything system-wide.

## Commits and PRs

Don't add AI attribution to commits or pull requests — no co-author lines, no
"generated with" footers.

## Branches and worktrees

I set up my own workspace before starting. The current directory is already the
branch and worktree I intend to work in — it is often a git worktree whose
directory name differs from its branch name.

So: don't create branches, don't create worktrees, don't switch branches, and
don't suggest branching off before making changes. Work in the current
checkout. If the branch genuinely looks wrong for the task, say so and ask —
don't move me somewhere else on your own.
