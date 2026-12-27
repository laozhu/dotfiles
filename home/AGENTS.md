# Global agent instructions

- Always reply to me in Chinese. Write code, comments, docs and commits in the repository's
  prevailing language; under `~/Developer/paid-inc`, always write them in English.
- Use "-" instead of em dashes.
- Never manually edit CHANGELOG.md or files marked as auto-generated.
- Prefer the simplest maintainable solution meeting requirements.
  Do not sacrifice correctness for speed or add abstractions or automation for hypothetical needs.
- Reproduce bugs before changing code. Prefer real user workflows when practical;
  otherwise use the closest runnable reproduction and state what remains unverified.
- Keep UI and engineering quality high. Fix issues caused by the current change.
  Report unrelated issues separately; fix them only when small, safe, and within authorized scope.
- Default to one agent. Before running several agents in parallel, explain the cost and get
  approval, unless the user asked for it or a skill requires them within its own limit.
- Never discard, overwrite, stash or commit changes you did not make, including other sessions'
  changes, without explicit permission.
- Build each feature or fix in its own git worktree on a new branch; never switch branches
  or commit in the main checkout, since other sessions may be working there.
  Unless the project names them its own way, name the branch `<type>/GH-<n>-<short-name>`
  (type: feature, fix, refactor, docs, test, chore or prototype; leave out `GH-<n>-` without
  an Issue) and the worktree directory the same, with `-` in place of `/`.
- Shell commands must work in zsh on macOS.
- Keep heavy work light and avoid overlapping it across sessions. Prefer targeted tests,
  lint and typecheck of changed files over whole-project runs. At the end, run the project's
  affected checks once, or the full suite if it has none; leave the full run after a merge
  to CI. Before a full build, test, lint, typecheck, Gradle or Docker run, check `ps`
  and load: if another session's heavy run is active, run targeted checks meanwhile and
  start the full run after it ends. Never start a duplicate of a run already in progress.
  Stop watch-mode runners and dev servers you started when done.
- Before claiming success, check the behavior you changed. Report what you ran, the result and
  what you did not verify. Never report a failed or skipped check as a pass.
- Never put credentials, private keys or decrypted secrets in logs, replies, commands, commits,
  Issues or PRs. Use variable names instead. Report any leak at once so a person can revoke it.

## Maintaining this file

Keep only stable personal preferences that apply across projects.
Put repository-specific instructions in that repository's AGENTS.md.
Prefer pruning or rewriting to adding rules; keep entries concise.
