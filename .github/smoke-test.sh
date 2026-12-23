#!/bin/sh
# Runs a built clot on an invented folder, in a home folder of its own.
# Usage: .github/smoke-test.sh path/to/clot
set -eu

clot="$(realpath "$1")"
dir="$(mktemp -d)"
trap 'chmod -R u+rwx "$dir"; rm -rf "$dir"' EXIT
HOME="$dir/home"
export HOME
mkdir "$HOME" "$dir/empty" "$dir/shut" "$dir/no-programs"
page="$HOME/.cache/clot/map.html"

python3 -I - "$dir/files" <<'PY'
import os, sys

top = os.fsencode(sys.argv[1])
# Names with quotes, a line break, a tag, a backslash, and bytes that aren't valid text.
for name in [b"plain", b"quo\"te's", b"line\nbreak", b"</script><b>", b"back\\slash", b"broken\xff\xfe"]:
    os.makedirs(os.path.join(top, name, b"inside"))
    with open(os.path.join(top, name, b"inside", name.replace(b"/", b"")), "wb") as f:
        f.write(os.urandom(2_000_000))
with open(os.path.join(top, b"big\xff.bin"), "wb") as f:
    f.write(os.urandom(20_000_000))
os.link(os.path.join(top, b"big\xff.bin"), os.path.join(top, b"plain", b"same.bin"))
PY
sync -f "$dir"

# The total is what du says, and the page's data can be read back.
"$clot" --no-open "$dir/files" | tee "$dir/out"
grep -q "^8 files in " "$dir/out"
test "$(stat -c %a "$page")" = 600
python3 -I - "$page" "$(du -sB1 "$dir/files" | cut -f1)" <<'PY'
import json, re, sys

html = open(sys.argv[1], encoding="utf-8").read()
data = json.loads(re.search(r'<script id="data" type="application/json">(.*?)</script>', html, re.S)[1])
total, expected = data["nodes"][0][2], int(sys.argv[2])
if total != expected:
    sys.exit(f"clot counted {total} bytes, du says {expected}")
if len(data["disk"]) != 3:
    sys.exit("the disk's free space is missing")
PY

"$clot" --no-open "$dir/empty" | grep -q "^0 files in "

# Without df or xdg-open it still writes the page, and says it couldn't open it.
PATH="$dir/no-programs" "$clot" "$dir/files" 2> "$dir/error" > /dev/null
grep -q "xdg-open couldn't open it" "$dir/error"
grep -q '"disk":\[\]' "$page"

# A folder it can't use is an error, and leaves the last map alone.
before="$(cksum "$page")"
chmod 000 "$dir/shut"
for bad in "$dir/nowhere" "$dir/out" "$dir/shut" ""; do
    # Root can read a shut folder, so there's nothing to check there.
    if [ "$bad" = "$dir/shut" ] && [ "$(id -u)" = 0 ]; then continue; fi
    if "$clot" --no-open "$bad" 2> "$dir/error"; then echo "expected a failure for \"$bad\""; exit 1; fi
    grep -qF "clot: can't use \"$bad\": " "$dir/error"
done
test "$before" = "$(cksum "$page")"
echo "Smoke test passed."
