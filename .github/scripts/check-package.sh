#!/usr/bin/env bash
# Tries a finished package the way its users do, before anyone can download it.
#
# A build can be green although the package only works in the folder it was built in.
# Ruby and Python were published like that, and nobody could start them. So this script
#
#   1. unpacks the archive into /usr/local, as the guides in docs/packages say,
#   2. moves the build folder out of the way, so that nothing can use it by accident,
#   3. looks for the build folder in the places where it breaks something for users,
#   4. asks for every program whether it finds its libraries,
#   5. runs the check-script of the package's workflow.
#
# It then removes the files again, so that the next steps use the tools of the machine
# and not those of the package.
#
# From the workflow: ASSET_PATH, GITHUB_WORKSPACE and CHECK_SCRIPT.
set -euo pipefail

# Tools of the machine only. The package may bring its own ls, tar or readelf.
export PATH=/usr/sbin:/usr/bin:/sbin:/bin LC_ALL=C

if [ "${GITHUB_ACTIONS:-}" != true ]; then
  echo "This script changes /usr/local. It is only for the machines of GitHub Actions." >&2
  exit 1
fi

case "$ASSET_PATH" in
  *.tar.gz) ;;
  *.whl)
    echo "A Python wheel. Its build has already installed and imported it."
    exit 0 ;;
  *)
    echo "::error::Only .tar.gz and .whl can be checked: $ASSET_PATH"
    exit 1 ;;
esac

if ! command -v readelf > /dev/null; then
  echo "::error::This check needs readelf. Add build-essential or binutils to apt-packages."
  exit 1
fi

ROOT=/usr/local
BUILD=$GITHUB_WORKSPACE
TMP=$(mktemp -d)
for LIST in files links scripts paths programs own-libraries; do : > "$TMP/$LIST"; done

clean_up() {
  cd "$ROOT"
  if [ -d "$BUILD.away" ]; then mv -T "$BUILD.away" "$BUILD"; fi
  # With full paths, because sudo would look in /usr/local/bin first.
  sudo /usr/bin/xargs -r -d '\n' -a "$TMP/files" /usr/bin/rm -f --
  rm -rf "$TMP" || true
}
trap clean_up EXIT

PROBLEMS=0
# problem TEXT: reports the fault, with details from the standard input.
problem() {
  local details
  details=$(cat)
  [ -n "$details" ] || return 0
  PROBLEMS=$((PROBLEMS + 1))
  echo "::error::$1"
  head -n 20 <<< "$details" | sed 's/^/    /'
}

# ---- 1. unpack ---------------------------------------------------------------
tar --quoting-style=literal -tzf "$ASSET_PATH" > "$TMP/list"
sed -e '/\/$/d' -e 's|^\./||' "$TMP/list" > "$TMP/files"
echo "Unpacking $(basename "$ASSET_PATH") into $ROOT, $(wc -l < "$TMP/files") files"
sudo tar -xzf "$ASSET_PATH" -C "$ROOT"

# ---- 2. hide the build folder ------------------------------------------------
cd "$ROOT"
mv -T "$BUILD" "$BUILD.away"

# ---- 3. traces of the build --------------------------------------------------
# With another owner, "sudo tar" would hand /usr/local to a normal user.
problem "Files in the archive must belong to root (see TAR_OPTIONS in _build-package.yaml)" \
  < <(xargs -d '\n' -a "$TMP/list" stat -c '%u:%g %n' | grep -v '^0:0 ' || true)

problem "These files send other programs to the build folder" < <({
  grep -E '\.(pc|cmake)$' "$TMP/files" | xargs -r -d '\n' grep -lF -- "$BUILD"
  grep -E '\.la$' "$TMP/files" | xargs -r -d '\n' grep -l -- "^libdir=.*$BUILD"
} || true)

MACHINE=$(readelf -h /bin/sh | grep 'Machine:')
while IFS= read -r FILE; do
  if [ -L "$FILE" ]; then
    TARGET=$(readlink "$FILE")
    if [[ "$TARGET" == "$BUILD"/* ]]; then echo "$FILE -> $TARGET" >> "$TMP/links"; fi
    continue
  fi
  [ -f "$FILE" ] || continue
  START=""
  IFS= read -r -N 4 START < "$FILE" 2>/dev/null || true
  if [[ "$START" == '#!'* && -x "$FILE" ]]; then
    IFS= read -r LINE < "$FILE" || true
    read -r INTERPRETER _ <<< "${LINE#??}" || true
    case "$INTERPRETER" in
      "$BUILD"/* | "$ROOT"/*)
        [ -x "$INTERPRETER" ] || echo "$FILE: $LINE" >> "$TMP/scripts" ;;
    esac
  elif [ "$START" = $'\x7fELF' ]; then
    INFO=$(readelf -Whld "$FILE" 2>/dev/null) || true
    # Files for another processor cannot run here, like the x86 libraries of box64.
    grep -qxF -- "$MACHINE" <<< "$INFO" || continue
    grep -E '\((RPATH|RUNPATH)\)' <<< "$INFO" | grep -F -- "$BUILD" \
      | sed "s|^.*\[|$FILE: [|" >> "$TMP/paths" || true
    sed -n 's/^.*(SONAME).*\[\(.*\)\]$/\1/p' <<< "$INFO" >> "$TMP/own-libraries"
    # The last two are for programs that need no library at all, like those in Go.
    if grep -qE 'program interpreter|Type: +EXEC|FLAGS_1.* PIE' <<< "$INFO"; then
      echo "$FILE" >> "$TMP/programs"
    fi
  fi
done < "$TMP/files"

problem "These links lead to the build folder" < "$TMP/links"
problem "These scripts start with a program that is not there" < "$TMP/scripts"
problem "These files look for libraries in the build folder" < "$TMP/paths"

# Mostly harmless: help texts, debug information. Good to know when something is odd.
OTHERS=$(xargs -r -d '\n' -a "$TMP/files" grep -lsF -- "$BUILD" || true)
if [ -n "$OTHERS" ]; then
  echo "The build folder is named in $(wc -l <<< "$OTHERS") files, for example:"
  head -n 5 <<< "$OTHERS" | sed 's/^/    /'
fi

# ---- 4. libraries of the programs --------------------------------------------
# A library that the package brings must also come from the package. Otherwise the
# program quietly uses an older one of the system.
while IFS= read -r FILE; do
  { ldd "$ROOT/$FILE" 2>&1 || true; } | awk -v file="$FILE" -v root="$ROOT/" '
    FILENAME != "-" { own[$1]; next }
    /not found/ || (($1 in own) && $2 == "=>" && index($3, root) != 1) { print file ": " $0 }
  ' "$TMP/own-libraries" -
done < "$TMP/programs" > "$TMP/libraries"
problem "These programs do not find their libraries" < "$TMP/libraries"

# ---- 5. the commands of the package ------------------------------------------
if [ -n "${CHECK_SCRIPT:-}" ]; then
  echo "Running the check-script"
  mkdir "$TMP/home"
  cd "$TMP/home"
  env -i HOME="$TMP/home" LANG=C.UTF-8 \
    PATH="$ROOT/sbin:$ROOT/bin:/usr/sbin:/usr/bin:/sbin:/bin" \
    timeout 20m bash -euxo pipefail -c "$CHECK_SCRIPT" < /dev/null \
    || problem "The check-script failed" <<< "Its last command is in the lines above."
else
  problem "The workflow of this package needs a check-script" <<< "See CONTRIBUTING.md."
fi

if [ "$PROBLEMS" -gt 0 ]; then
  echo "::error::The package does not work for its users, so it is not published."
  exit 1
fi
echo "The package works in $ROOT."
