#!/bin/bash
# Link every file in home/ to the same place under $HOME.
#   ./install.sh          create/repair links (existing files are backed up as *.pre-dotfiles)
#   ./install.sh --check  only report links that are missing or were replaced by a real file
set -u
cd "$(dirname "$0")" || exit 1
SRC="$PWD/home"; check=0; [ "${1:-}" = "--check" ] && check=1; bad=0
while IFS= read -r -d '' f; do
  rel=${f#"$SRC"/}; dst="$HOME/$rel"
  [ "$(readlink "$dst" 2>/dev/null)" = "$f" ] && continue
  bad=1
  if [ $check = 1 ]; then
    if [ -e "$dst" ]; then echo "⚠️  replaced by a real file: ~/$rel   (diff: diff ~/$rel $f)"; else echo "❌ missing: ~/$rel"; fi
    continue
  fi
  mkdir -p "$(dirname "$dst")"
  [ -e "$dst" ] || [ -L "$dst" ] && mv "$dst" "$dst.pre-dotfiles" && echo "backed up ~/$rel -> ~/$rel.pre-dotfiles"
  ln -s "$f" "$dst" && echo "linked ~/$rel"
done < <(find "$SRC" -type f -print0)
chmod 700 "$HOME/.ssh" 2>/dev/null; chmod 600 "$SRC/.ssh/config" 2>/dev/null
[ $check = 1 ] && [ $bad = 0 ] && echo "✅ all dotfiles linked"
exit 0
