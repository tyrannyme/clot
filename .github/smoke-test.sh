#!/bin/sh
# Runs a built clot on an invented folder, in a home folder of its own. In CI it also opens the page on Windows, and
# maps the whole disk elsewhere.
# Usage: .github/smoke-test.sh path/to/clot
set -eu

clot="$(realpath "$1")"
dir="$(realpath "$(mktemp -d)")"
# Windows won't delete what a browser still has open, and that's no reason to fail.
trap '{ chmod 700 "$dir/shut"; rm -rf "$dir"; } 2> /dev/null || true' EXIT
# On Windows, in Git Bash, programs need Windows' way of writing the path.
windows=
if command -v cygpath > /dev/null; then windows=yes; dir="$(cygpath -m "$dir")"; fi
export HOME="$dir/home" USERPROFILE="$dir/home"
mkdir "$HOME" "$dir/empty" "$dir/shut" "$dir/no-programs"
page="$HOME/.cache/clot/map.html"

python3 -I - "$dir/files" <<'PY'
import os, sys

top = os.fsencode(sys.argv[1])
names = [b"plain", "caf\u00e9".encode()]
# Names with quotes, a line break, a tag and a backslash, where the system allows them.
if os.name == "posix":
    names += [b"quo\"te's", b"line\nbreak", b"</script><b>", b"back\\slash"]
# Bytes that aren't valid text.
if sys.platform == "linux":
    names += [b"broken\xff\xfe"]
for name in names:
    os.makedirs(os.path.join(top, name, b"inside"))
    with open(os.path.join(top, name, b"inside", name.replace(b"/", b"")), "wb") as f:
        f.write(os.urandom(2_000_000))
with open(os.path.join(top, b"big.bin"), "wb") as f:
    f.write(os.urandom(20_000_000))
os.link(os.path.join(top, b"big.bin"), os.path.join(top, b"plain", b"same.bin"))
PY
sync

# The total is what du says, and the page's data can be read back.
"$clot" --no-open "$dir/files" | tee "$dir/out"
python3 -I - "$page" "$dir/files" "$dir/out" <<'PY'
import json, os, re, sys

page, top, out = sys.argv[1:]
data = json.loads(re.search(r'<script id="data" type="application/json">(.*?)</script>', open(page, encoding="utf-8").read(), re.S)[1])
seen, files, expected = set(), 0, 0
for folder, _, names in os.walk(os.fsencode(top)):
    for path in [folder] + [os.path.join(folder, n) for n in names]:
        st = os.lstat(path)
        files += path != folder
        if (st.st_dev, st.st_ino) in seen:
            continue
        seen.add((st.st_dev, st.st_ino))
        # What du adds up. Python can't ask Windows for it, so there the length has to do.
        expected += st.st_blocks * 512 if hasattr(st, "st_blocks") else st.st_size
total = data["nodes"][0][2]
if abs(total - expected) > (0 if os.name == "posix" else expected / 100):
    sys.exit(f"clot counted {total} bytes, not {expected}")
if data["files"] != files or not open(out, encoding="utf-8").read().startswith(f"{files} files in "):
    sys.exit(f"clot counted {data['files']} files, not {files}")
if len(data["disk"]) != 2:
    sys.exit("the disk's free space is missing")
if os.name == "posix" and os.stat(page).st_mode & 0o777 != 0o600:
    sys.exit("others can read the page")
PY

"$clot" --no-open "$dir/empty" | grep -q "^0 files in "

# Without df or something to open it with, it still writes the page, and says it couldn't open it.
# Windows always has both.
if [ -z "$windows" ]; then
    PATH="$dir/no-programs" "$clot" "$dir/files" 2> "$dir/error" > /dev/null
    grep -q "open couldn't open it" "$dir/error"
    grep -q '"disk":\[\]' "$page"
elif [ -n "${CI:-}" ]; then
    "$clot" "$dir/files"
    sleep 10
    powershell -NoProfile -Command "if (!(Get-CimInstance Win32_Process | Where-Object { \$_.Name -ne 'rundll32.exe' -and \$_.CommandLine -match 'clot.map\.html' })) { 'no browser opened the page'; exit 1 }"
fi

# A folder it can't use is an error, and leaves the last map alone.
before="$(cksum "$page")"
chmod 000 "$dir/shut"
for bad in "$dir/nowhere" "$dir/out" "$dir/shut" ""; do
    # Root can read a shut folder, and Windows doesn't shut it, so there's nothing to check there.
    if [ "$bad" = "$dir/shut" ] && ls "$bad" > /dev/null 2>&1; then continue; fi
    if "$clot" --no-open "$bad" 2> "$dir/error"; then echo "expected a failure for \"$bad\""; exit 1; fi
    tr '\\' / < "$dir/error" | grep -qF "clot: can't use \"$bad\": "
done
test "$before" = "$(cksum "$page")"

# Nothing on the disk may be counted twice, and most of it should be there. Copies that share their space can bring
# it a little over what is used. A runner's Windows disk takes too long.
if [ -n "${CI:-}" ] && [ -z "$windows" ]; then
    "$clot" --no-open
    python3 -I - "$page" <<'PY'
import json, re, sys

data = json.loads(re.search(r'<script id="data" type="application/json">(.*?)</script>', open(sys.argv[1], encoding="utf-8").read(), re.S)[1])
size, free = data["disk"]
share = data["nodes"][0][2] / (size - free)
print(f"The map has {share:.0%} of what is used on the disk.")
paths = []
for up, name, *_ in data["nodes"]:
    paths.append(paths[up].rstrip("/") + "/" + name if paths else name)
# A Mac shows these folders in two places.
if sys.platform == "darwin" and ("/Users" not in paths or "/System/Volumes/Data/Users" in paths):
    sys.exit("/Users should be there once")
if not 0.4 < share < 1.2:
    sys.exit("that can't be right")
PY
fi
echo "Smoke test passed."
