#!/bin/bash
# Installs or updates Handcuffs and Custody on a Steam Deck.
# Desktop Mode, Konsole, same command every time:
#   curl -fsSL https://raw.githubusercontent.com/GreatestPanda/Skyrim-Bounty-Hunter/HEAD/install-steamdeck.sh | bash
# Run from a copy of the repo instead, it installs that copy.
set -euo pipefail

main() {
esp="HandcuffsAndCustody.esp"
source_url="${BOUNTY_HUNTER_URL:-https://github.com/GreatestPanda/Skyrim-Bounty-Hunter/archive/HEAD.tar.gz}"
here=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
  here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi
if [ -z "$here" ] || [ ! -f "$here/mod/$esp" ]; then
  here="$(mktemp -d)"
  echo "Downloading the latest version..."
  curl -fsSL "$source_url" | tar -xz -C "$here" --strip-components=1 || { echo "Download failed. Check your connection, and that the GitHub repo is public."; exit 1; }
  [ -f "$here/mod/$esp" ] || { echo "The download does not contain the mod."; exit 1; }
fi

game=""; lib=""
for vdf in "$HOME/.local/share/Steam/steamapps/libraryfolders.vdf" "$HOME/.steam/steam/steamapps/libraryfolders.vdf"; do
  [ -f "$vdf" ] || continue
  while IFS= read -r path; do
    if [ -d "$path/steamapps/common/Skyrim Special Edition/Data" ]; then
      lib="$path/steamapps"; game="$lib/common/Skyrim Special Edition"; break 2
    fi
  done < <(sed -n 's/.*"path"[[:space:]]*"\(.*\)".*/\1/p' "$vdf")
done
[ -n "$game" ] || { echo "Skyrim Special Edition was not found. Install it in Steam first."; exit 1; }

echo "Installing into: $game/Data"
cp -r "$here/mod/." "$game/Data/"

found=0
while IFS= read -r prefix; do
  dir="$prefix/pfx/drive_c/users/steamuser/AppData/Local/Skyrim Special Edition"
  [ -d "$dir" ] || continue
  found=1
  list="$(find "$dir" -maxdepth 1 -iname plugins.txt | head -n 1)"
  [ -n "$list" ] || list="$dir/Plugins.txt"
  touch "$list"
  if grep -qi "^\*$esp" "$list"; then
    echo "Already enabled."
  else
    cp "$list" "$list.bak"
    sed -i "/^$esp/Id" "$list"
    [ -z "$(tail -c 1 "$list")" ] || printf '\r\n' >> "$list"
    printf '*%s\r\n' "$esp" >> "$list"
    echo "Enabled in: $list"
  fi
done < <(printf '%s\n' "$lib/compatdata/489830" "$HOME/.local/share/Steam/steamapps/compatdata/489830" | sort -u)
[ "$found" = 1 ] || { echo "Files copied, but Skyrim has never been started. Run it once, then run this again."; exit 1; }
echo "Done. Start Skyrim and look for the 'Handcuffs & Custody is active' message."
}

main "$@"
