#!/usr/bin/env bash
# Re-records the README GIF from the repo root against throwaway local dev
# servers. Needs vhs, bao, fzf, jq, yq (mikefarah), curl; on Nix:
# nix shell nixpkgs#vhs nixpkgs#openbao nixpkgs#fzf nixpkgs#jq nixpkgs#yq-go -c docs/tapes/record.sh
set -euo pipefail
cd "$(dirname "$0")/../.."
dir=$PWD/.sandbox
rm -rf "$dir"
trap 'docs/tapes/sandbox.sh stop "$dir"; rm -rf "$dir"' EXIT
docs/tapes/sandbox.sh start "$dir"
vhs docs/demo.tape
ls -la docs/*.gif
