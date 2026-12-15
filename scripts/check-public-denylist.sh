#!/usr/bin/env bash
# Fail if tracked (or staged) files match public-denylist patterns.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

CONFIG="$ROOT/config/public-denylist.yml"
LOCAL_CONFIG="$ROOT/config/public-denylist.local.yml"

if [[ ! -f "$CONFIG" ]]; then
  echo "missing $CONFIG" >&2
  exit 1
fi

if ! command -v python3 >/dev/null; then
  echo "python3 required for denylist check" >&2
  exit 1
fi

# Scope: tracked + untracked non-ignored files (what a commit could include).
mapfile -t FILES < <(
  if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git ls-files -z -c -o --exclude-standard | tr '\0' '\n'
  else
    find . -type f ! -path './.git/*' ! -path './tmp/*' ! -path './log/*' ! -path './node_modules/*' ! -path './vendor/bundle/*'
  fi
)

python3 - "$CONFIG" "$LOCAL_CONFIG" "${FILES[@]}" <<'PY'
import re
import sys
from pathlib import Path

try:
    import yaml
except ImportError:
    # Minimal YAML subset loader for our simple denylist files
    yaml = None

config_path = Path(sys.argv[1])
local_path = Path(sys.argv[2])
files = [Path(p) for p in sys.argv[3:]]

def load_config(path: Path) -> dict:
    text = path.read_text(encoding="utf-8", errors="replace")
    if yaml is not None:
        data = yaml.safe_load(text) or {}
        return data
    # Fallback parser: only supports our structure with regex/literal lines
    data = {"patterns": [], "literals": []}
    current = None
    entry = {}
    for line in text.splitlines():
        raw = line
        line = line.split("#", 1)[0].rstrip()
        if not line.strip():
            continue
        if line.strip() == "patterns:":
            current = "patterns"
            continue
        if line.strip() == "literals:":
            if entry:
                data["patterns"].append(entry)
                entry = {}
            current = "literals"
            continue
        if current == "patterns":
            m = re.match(r"\s*-\s*id:\s*(.+)$", line)
            if m:
                if entry:
                    data["patterns"].append(entry)
                entry = {"id": m.group(1).strip().strip('"')}
                continue
            m = re.match(r"\s*description:\s*(.+)$", line)
            if m and entry is not None:
                entry["description"] = m.group(1).strip().strip('"')
                continue
            m = re.match(r"\s*regex:\s*(.+)$", line)
            if m and entry is not None:
                val = m.group(1).strip()
                if (val.startswith("'") and val.endswith("'")) or (val.startswith('"') and val.endswith('"')):
                    val = val[1:-1]
                entry["regex"] = val
                continue
        if current == "literals":
            m = re.match(r'\s*-\s*"(.*)"\s*$', line) or re.match(r"\s*-\s*'(.*)'\s*$", line)
            if m:
                data["literals"].append(m.group(1))
    if entry:
        data["patterns"].append(entry)
    return data

cfg = load_config(config_path)
if local_path.exists():
    local = load_config(local_path)
    cfg.setdefault("patterns", []).extend(local.get("patterns") or [])
    cfg.setdefault("literals", []).extend(local.get("literals") or [])

skip_parts = {
    "config/public-denylist.yml",
    "config/public-denylist.local.yml",
    "scripts/check-public-denylist.sh",
    ".gitleaks.toml",
}

compiled = []
for pat in cfg.get("patterns") or []:
    rid = pat.get("id", "pattern")
    rx = pat.get("regex")
    if not rx:
        continue
    compiled.append((rid, pat.get("description", rid), re.compile(rx)))

literals = [(lit, re.compile(re.escape(lit), re.I)) for lit in (cfg.get("literals") or [])]

hits = []
binary_ext = {".png", ".jpg", ".jpeg", ".gif", ".webp", ".ico", ".pdf", ".woff", ".woff2", ".zip", ".gz"}

for path in files:
    rel = path.as_posix().lstrip("./")
    if rel in skip_parts:
        continue
    if path.suffix.lower() in binary_ext:
        continue
    if not path.is_file():
        continue
    try:
        text = path.read_text(encoding="utf-8", errors="replace")
    except OSError:
        continue
    for rid, desc, cre in compiled:
        for i, line in enumerate(text.splitlines(), 1):
            if cre.search(line):
                hits.append(f"{rel}:{i}: [{rid}] {desc}: {line.strip()[:160]}")
    for lit, cre in literals:
        for i, line in enumerate(text.splitlines(), 1):
            if cre.search(line):
                hits.append(f"{rel}:{i}: [literal] {lit}: {line.strip()[:160]}")

if hits:
    print("Public denylist violations:", file=sys.stderr)
    for h in hits:
        print(f"  {h}", file=sys.stderr)
    sys.exit(1)

print(f"Public denylist OK ({len(files)} files scanned)")
PY
