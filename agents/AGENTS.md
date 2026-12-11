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

## Actions outside this machine

Never do anything other people can see without my explicit go-ahead first:
creating or commenting on issues and pull requests, pushing, publishing,
posting or sending messages. Stop and ask as its own short question, then wait
for my answer — mentioning it inside a longer message does not count, and
neither does approval I gave for something else.

## Branches and worktrees

I set up my own workspace before starting. The current directory is already the
branch and worktree I intend to work in — it is often a git worktree whose
directory name differs from its branch name.

So: don't create branches, don't create worktrees, don't switch branches, and
don't suggest branching off before making changes. Work in the current
checkout. If the branch genuinely looks wrong for the task, say so and ask —
don't move me somewhere else on your own.

## Dev servers in Herdr

When `HC_TERMINAL_ID` is set (running inside Herdr), start long-running
processes (dev servers, watchers) as a visible pane in my tab instead of a
background task:

    hc get "$HC_TERMINAL_ID" --json   # read labels herdr.space and herdr.tab
    hc run --bg --no-parent --name <project>-dev --cwd <dir> \
      --label herdr.space=<space> --label herdr.tab=<tab> -- pnpm dev

Read its output with `hc read <name>`, wait for readiness with
`hc wait <name> --output "ready"`, and stop it with `hc kill <name>`.
Before starting one, check `hc ls` for a server already running for that project.

## UU (universell utforming)

"UU" is the Norwegian term for universal design, which here means accessibility.
When I mention UU, I want the work checked or done so that people with
disabilities can use it: screen readers, keyboard only, zoom, low vision and
colour blindness. Norwegian law requires websites and apps to meet WCAG 2.1 (in
practice level AA), and Uutilsynet supervises this
(https://www.uutilsynet.no/veiledning/veiledning/704). In concrete terms:

- Use semantic HTML and native elements first; use ARIA only where needed.
- Everything works with the keyboard, focus is visible, and the focus order is logical.
- Images and icons have text alternatives, and every form field has a label.
- Text and UI meet the contrast requirements, and information is never shown
  by colour alone.
- Content still works at 200% zoom and 320px width with no horizontal scrolling.
- Respect `prefers-reduced-motion`, and set `lang` on the page.

When reviewing for UU, name the WCAG success criterion (e.g. 1.4.3) for each
finding.
