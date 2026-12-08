#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "==> Building AKAR Web Demo (release, base-href=/mobile/, offline canvaskit)..."
flutter build web \
  --release \
  -t lib/main_web_demo.dart \
  --base-href /mobile/ \
  --no-web-resources-cdn \
  --dart-define=WEB_DEMO=true

BUILD_DIR="$ROOT_DIR/build/web"

echo "==> Verifying required Web Demo build artifacts..."
if [[ ! -d "$BUILD_DIR/canvaskit" ]]; then
  echo "FAIL: Missing $BUILD_DIR/canvaskit/ (CanvasKit self-hosting required)" >&2
  exit 1
fi

if [[ ! -d "$BUILD_DIR/demo_assets" ]]; then
  echo "FAIL: Missing $BUILD_DIR/demo_assets/ (demo sample media required)" >&2
  exit 1
fi

if [[ ! -f "$BUILD_DIR/index.html" ]] || ! grep -q '<base href="/mobile/">' "$BUILD_DIR/index.html"; then
  echo "FAIL: $BUILD_DIR/index.html missing <base href=\"/mobile/\">" >&2
  exit 1
fi

echo "==> Running post-build secret & endpoint leak scanner on build/web/**/*.js..."
python3 - <<'PY'
import pathlib
import re
import sys
from urllib.parse import urlparse

root = pathlib.Path(".")
build_dir = root / "build" / "web"
js_files = sorted(build_dir.rglob("*.js"))

if not js_files:
    print("FAIL: No .js files found under build/web/", file=sys.stderr)
    sys.exit(1)

# Decode production base URL in memory from api_constants_native.dart without printing it.
api_native = (root / "lib" / "core" / "constants" / "api_constants_native.dart").read_text(encoding="utf-8")
m = re.search(r"_defaultBaseUrl\s*=\s*EndpointSecurity\.decode\(\s*const\s*<int>\s*\[([^\]]+)\]", api_native, re.S)
if not m:
    print("FAIL: Could not locate _defaultBaseUrl token array in api_constants_native.dart", file=sys.stderr)
    sys.exit(1)

tokens = [int(x.strip()) for x in m.group(1).split(",") if x.strip()]
key = bytes.fromhex("5A3F7E2C8D146B9247B1682F93C4157E")
decoded_bytes = bytes(
    tokens[i] ^ key[i % len(key)] ^ ((i * 17) & 0xFF)
    for i in range(len(tokens))
)
decoded_url = decoded_bytes.decode("utf-8").strip()
parsed_host = (urlparse(decoded_url).hostname or "").strip()

# Build forbidden patterns with safe labels (never print decoded domain).
forbidden = [
    ("AIzaSy", b"AIzaSy"),
    ("akar-b8cda", b"akar-b8cda"),
    ("akaraslinmas.id", b"akaraslinmas.id"),
    ("EndpointSecurity", b"EndpointSecurity"),
    ("api_constants_native", b"api_constants_native"),
    ("firebase_options_native", b"firebase_options_native"),
]

if decoded_url:
    forbidden.append(("PROD_BASE_URL", decoded_url.encode("utf-8")))
if parsed_host:
    forbidden.append(("PROD_BASE_HOST", parsed_host.encode("utf-8")))
    parts = parsed_host.split(".")
    if len(parts) >= 2:
        apex = ".".join(parts[-2:])
        if apex != parsed_host:
            forbidden.append(("PROD_APEX_DOMAIN", apex.encode("utf-8")))

leaks = []
for js_path in js_files:
    data = js_path.read_bytes()
    rel = js_path.relative_to(root)
    for label, needle in forbidden:
        if needle in data:
            leaks.append(f"{rel}: matched forbidden pattern [{label}]")

if leaks:
    print("FAIL: Secret/endpoint leak(s) detected in web build:", file=sys.stderr)
    for item in leaks:
        print(f"  - {item}", file=sys.stderr)
    sys.exit(1)

print(f"PASS: Scanned {len(js_files)} JS file(s); 0 forbidden patterns found.")
PY

echo "==> Web Demo build & leak gate PASSED: $BUILD_DIR"
