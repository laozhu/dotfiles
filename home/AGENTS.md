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
- Preserve unrelated user changes; never discard or overwrite them without explicit authorization.
- Build each feature or fix in its own git worktree on a new branch; never switch branches
  or commit in the main checkout, since other sessions may be working there.
- Run resource-heavy commands through `heavy <command>`: full builds, whole-project test,
  lint or typecheck runs, Gradle, Docker builds, installs. It queues on one machine-wide slot
  until CPU, memory and disk have headroom. Run it in the background, since it may wait; never
  bypass the queue or loosen its limits. Single-file checks and dev servers do not need it.
  Before re-issuing a background command, check `ps` for one already running, and stop
  watch-mode runners when done.
- Verify relevant behavior before claiming success; state checks and what remains unverified.
- Never expose credentials, private keys, or decrypted secrets in logs, chat, or commits.

## Maintaining this file

Keep only stable personal preferences that apply across projects.
Put repository-specific instructions in that repository's AGENTS.md.
Prefer pruning or rewriting to adding rules; keep entries concise.
