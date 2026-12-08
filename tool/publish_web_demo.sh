#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

REPO_URL=""
BRANCH="main"
DRY_RUN=false
SKIP_BUILD=false

usage() {
  cat <<'EOF'
Usage: tool/publish_web_demo.sh [OPTIONS]

Builds the zero-secret AKAR Web Demo and publishes it to a static distribution repository.

Options:
  --repo <url>       Target git repository URL (required unless --dry-run)
  --branch <name>    Target git branch (default: main)
  --dry-run          Stage bundle to a temp directory, print file tree/size, and exit without pushing
  --skip-build       Reuse existing build/web/ instead of running tool/build_web_demo.sh
  -h, --help         Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --repo)
      REPO_URL="${2:-}"
      shift 2
      ;;
    --branch)
      BRANCH="${2:-}"
      shift 2
      ;;
    --dry-run)
      DRY_RUN=true
      shift
      ;;
    --skip-build)
      SKIP_BUILD=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "ERROR: Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ "$DRY_RUN" == false && -z "$REPO_URL" ]]; then
  echo "ERROR: --repo <url> is required when not using --dry-run." >&2
  usage >&2
  exit 1
fi

if [[ "$SKIP_BUILD" == false ]]; then
  "$ROOT_DIR/tool/build_web_demo.sh"
fi

BUILD_DIR="$ROOT_DIR/build/web"
if [[ ! -d "$BUILD_DIR" ]]; then
  echo "ERROR: Missing $BUILD_DIR. Run tool/build_web_demo.sh first." >&2
  exit 1
fi

STAGE_DIR="$(mktemp -d /tmp/akar_web_demo_publish.XXXXXX)"
cleanup() {
  rm -rf "$STAGE_DIR"
}
trap cleanup EXIT

stage_bundle() {
  local target_dir="$1"
  rsync -a --delete --exclude='.git' "$BUILD_DIR/" "$target_dir/"
  cp "$ROOT_DIR/tool/templates/web_demo_nginx.conf.example" "$target_dir/nginx.conf.example"
  cp "$ROOT_DIR/tool/templates/web_demo_Dockerfile" "$target_dir/Dockerfile"
  cp "$ROOT_DIR/tool/templates/web_demo_repo_readme.md" "$target_dir/README.md"
  cat <<'EOF' > "$target_dir/.dockerignore"
.git
.gitignore
.DS_Store
EOF
}

if [[ "$DRY_RUN" == true ]]; then
  echo "==> [DRY-RUN] Staging distribution bundle to $STAGE_DIR..."
  stage_bundle "$STAGE_DIR"

  echo "==> [DRY-RUN] Total bundle size:"
  du -sh "$STAGE_DIR"

  echo "==> [DRY-RUN] Top-level & key directory summary:"
  ls -la "$STAGE_DIR"
  echo "==> [DRY-RUN] Total file count: $(find "$STAGE_DIR" -type f | wc -l | tr -d ' ')"
  echo "==> [DRY-RUN] Complete. No git remote was modified."
  exit 0
fi

echo "==> Cloning target distribution repo ($REPO_URL, branch: $BRANCH)..."
if git ls-remote --exit-code --heads "$REPO_URL" "$BRANCH" >/dev/null 2>&1; then
  git clone --depth 1 --branch "$BRANCH" "$REPO_URL" "$STAGE_DIR"
else
  git clone --depth 1 "$REPO_URL" "$STAGE_DIR"
  git -C "$STAGE_DIR" checkout -B "$BRANCH"
fi

echo "==> Syncing verified web demo bundle into distribution repo..."
stage_bundle "$STAGE_DIR"

SOURCE_SHA="$(git -C "$ROOT_DIR" rev-parse --short HEAD 2>/dev/null || echo 'unknown')"
COMMIT_MSG="🐳 chore: publish static web demo bundle from ${SOURCE_SHA}"

git -C "$STAGE_DIR" add -A
if git -C "$STAGE_DIR" diff --cached --quiet; then
  echo "==> No changes detected in distribution bundle. Nothing to push."
  exit 0
fi

git -C "$STAGE_DIR" commit -m "$COMMIT_MSG"
git -C "$STAGE_DIR" push -u origin "$BRANCH"
echo "==> Published AKAR Web Demo ($SOURCE_SHA) to $REPO_URL ($BRANCH)."
