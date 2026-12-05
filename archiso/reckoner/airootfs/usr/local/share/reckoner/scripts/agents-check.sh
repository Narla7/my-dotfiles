#!/usr/bin/env bash
# Verify the local agent infrastructure. Exit 0 only when every check passes.
#
# Usage: scripts/agents-check.sh

set -uo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root" || exit 1

fail=0
pass=0

ok()   { pass=$((pass + 1)); printf 'ok    %s\n' "$*"; }
bad()  { fail=$((fail + 1)); printf 'FAIL  %s\n' "$*"; }

required=(
    reckoner
    rice-sync-verify
    qml-panel
    hypr-lua
    installer-hardening
    archiso-build
    omarchy-port
    vm-boot-test
)

echo "== skills"

for id in "${required[@]}"; do
    f=".agents/skills/$id/SKILL.md"
    if [[ ! -f $f ]]; then
        bad "missing $f"
        continue
    fi

    if head -n 1 "$f" | grep -qx -- '---'; then :; else bad "$id: missing frontmatter"; fi
    if grep -q '^name: ' "$f"; then :; else bad "$id: missing name"; fi
    if grep -q '^description: Use ' "$f"; then :; else bad "$id: description must start with 'Use '"; fi

    lines=$(wc -l < "$f")
    if (( lines > 150 )); then bad "$id: $lines lines (max 150)"; else ok "$id ($lines lines)"; fi
done

if [[ -d .agents/skills ]]; then
    while IFS= read -r extra; do
        id=$(basename "$(dirname "$extra")")
        skip=0
        for r in "${required[@]}"; do [[ $id == "$r" ]] && skip=1; done
        (( skip == 0 )) && bad "unexpected skill dir '$id' (add it to the required list)"
    done < <(find .agents/skills -name SKILL.md -type f)
fi

echo "== routing"

for id in "${required[@]}"; do
    grep -q "\`$id\`" AGENTS.md || bad "AGENTS.md does not route to '$id'"
done
ok "routing table checked"

lines=$(wc -l < AGENTS.md)
if (( lines > 110 )); then bad "AGENTS.md: $lines lines (max 110)"; else ok "AGENTS.md ($lines lines)"; fi

echo "== references"

while IFS= read -r skill; do
    dir=$(dirname "$skill")
    while IFS= read -r ref; do
        [[ -f "$dir/$ref" ]] || bad "$skill: missing $ref"
    done < <(grep -ohE 'references/[A-Za-z0-9._/-]+' "$skill" | sort -u)
done < <(find .agents/skills -name SKILL.md -type f)
ok "references checked"

echo "== config"

if [[ -f .opencode/opencode.jsonc ]]; then
    if sed 's|^[[:space:]]*//.*$||' .opencode/opencode.jsonc | python3 -m json.tool >/dev/null 2>&1; then
        ok "opencode.jsonc parses"
    else
        bad "opencode.jsonc does not parse"
    fi
else
    bad "missing .opencode/opencode.jsonc"
fi

echo "== links"

for dir in agents commands; do
    [[ -e .opencode/$dir ]] || bad ".opencode/$dir is missing (run scripts/agents-link.sh)"
done

if [[ -L .opencode/agents ]]; then
    first=$(readlink .opencode/agents)
    bash scripts/agents-link.sh >/dev/null 2>&1 || bad "agents-link.sh failed"
    second=$(readlink .opencode/agents)
    [[ $first == "$second" ]] && ok "agents-link.sh is idempotent" || bad "agents-link.sh is not idempotent"
else
    ok "agents are copied (no symlink idempotency to check)"
fi

echo "== shell"

while IFS= read -r sh; do
    bash -n "$sh" || bad "syntax: $sh"
done < <(printf '%s\n' install.sh sync.sh scripts/*.sh hypr/*.sh)
ok "shell syntax checked"

echo
echo "passed: $pass   failed: $fail"
(( fail == 0 ))
