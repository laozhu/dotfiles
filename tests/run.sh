#!/usr/bin/env bash
set -euo pipefail

tests_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"

tests=(
  format.sh
  profile.sh
  git-identities.sh
  wezterm.sh
  dsh-plugins.sh
  nix-cache-env.sh
  software-inventory.sh
  software-profiles.sh
  homebrew-formulae.sh
  ensure-cask-app.sh
  check-sops-age-key.sh
  bootstrap.sh
  prefetch-uu-booster.sh
  rebuild.sh
  sync-editors.sh
  disable-screen-lock.sh
  update-macos-binaries.sh
  repository-policy.sh
  non-shallow-git.sh
  claude-settings.sh
  orbstack-docker.sh
  codex-statusline.sh
  pi-settings.sh
  pi-config.sh
  pi-help.sh
  sing-box-config.sh
  shadowrocket-config.sh
  qr.sh
  serve-once.sh
  heavy.sh
  render-sing-box-config.sh
  publish-sing-box-config.sh
)

for test_name in "${tests[@]}"; do
  printf '==> %s\n' "$test_name"
  bash "$tests_dir/$test_name"
done

printf '%s\n' 'All tests passed.'
