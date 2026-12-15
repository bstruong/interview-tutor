#!/usr/bin/env bash
# Install pre-commit hooks without requiring a global lefthook install.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HOOK="$ROOT/.git/hooks/pre-commit"
mkdir -p "$ROOT/.git/hooks"
cat > "$HOOK" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
ROOT="$(git rev-parse --show-toplevel)"
cd "$ROOT"
bash scripts/check-public-denylist.sh
if command -v gitleaks >/dev/null 2>&1; then
  gitleaks protect --staged --config .gitleaks.toml --verbose
else
  echo "WARNING: gitleaks not installed; skipping local secret scan (CI will still run it)"
fi
EOF
chmod +x "$HOOK"
echo "Installed $HOOK"
