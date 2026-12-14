# ~/.bash_profile: shortcuts, functions and settings.
# Works in both bash and zsh (zsh loads it from ~/.zshrc).
#
# Add your own aliases under a "# ---------- Section ----------" header and give each
# one a "# comment". The `cheat` command (Option+/) builds its list from these.

# ---------- PATH ----------
[ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"   # Homebrew
export PATH="$HOME/.local/bin:$PATH"                                         # your own scripts

# ---------- Editor ----------
export EDITOR='nano'                   # change to 'code --wait', 'vim', …
export VISUAL="$EDITOR"

# ---------- Navigation ----------
alias ..='cd ..'                       # up one folder
alias ...='cd ../..'                   # up two folders
alias ws='cd ~/Workspace'              # jump to your projects folder
alias dl='cd ~/Downloads'              # jump to Downloads
alias dot='cd ~/.dotfiles'             # jump to this repo

# mkcd <name> -> make a folder and cd into it
mkcd() { mkdir -p "$1" && cd "$1" || return; }

# ---------- Listing files ----------
alias ls='eza --group-directories-first'          # nicer ls
alias ll='eza -l --git --group-directories-first' # long list with git status
alias la='eza -la --group-directories-first'      # long list, including hidden files
alias lt='eza --tree --level=2'                   # tree, two levels deep
alias cat='bat --paging=never --style=plain'      # cat with syntax highlighting

# ---------- Git ----------
alias gs='git status -sb'              # short status
alias ga='git add'                     # stage files
alias gc='git commit'                  # commit
alias gd='git diff'                    # unstaged changes
alias gl='git log --oneline --graph --decorate -20'   # last 20 commits as a graph
alias gp='git push'                    # push

# ---------- Homebrew ----------
alias bi='brew install'                # install a tool: bi ripgrep
alias bup='brew update && brew upgrade && brew cleanup'   # update everything
alias bl='brew list'                   # list installed tools

# ---------- Utilities ----------
alias reload='exec $SHELL -l'          # reload the shell after editing dotfiles
alias path='echo $PATH | tr ":" "\n"'  # one PATH entry per line
alias myip='curl -s https://ifconfig.me; echo'   # your public IP address
alias ports='lsof -iTCP -sTCP:LISTEN -n -P'      # what is listening on which port

# ---------- Dotfiles ----------
alias dotcheck='~/.dotfiles/install.sh --check'  # find links an app replaced with a real file

# dotsave "message" -> save the Brewfile, then commit and push this repo
dotsave() { (cd ~/.dotfiles \
  && brew bundle dump --force --file=Brewfile \
  && git add -A && git commit -m "${*:-update dotfiles}" && git push); }

# ---------- Cheat sheet ----------
# cheat [query]  -> searchable list of your aliases & functions (Enter puts it on the command line)
# Built from this file's section headers and # comments, so new aliases show up automatically.
_cheat_list() {
  awk '
    function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t]+$/, "", s); return s }
    /^# -+ .* -+$/ { sec = $0; gsub(/^# -+ | -+$/, "", sec); cmt = ""; next }
    /^#/ { c = $0; sub(/^#[ \t]*/, "", c); cmt = (cmt == "" ? c : cmt " " c); next }
    /^alias [A-Za-z0-9_.-]+=/ {
      line = $0; sub(/^alias /, "", line)
      name = substr(line, 1, index(line, "=") - 1); rest = substr(line, index(line, "=") + 1)
      q = substr(rest, 1, 1); rest = substr(rest, 2); val = substr(rest, 1, index(rest, q) - 1)
      tail = substr(rest, index(rest, q) + 1); desc = ""
      if (match(tail, /#.*/)) desc = trim(substr(tail, RSTART + 1))
      print sec "\t" name "\t" val "\t" desc; cmt = ""; next
    }
    /^[A-Za-z][A-Za-z0-9_-]*\(\)/ {
      name = $0; sub(/\(\).*/, "", name); desc = ""
      if (match($0, /\}[ \t]*#.*/)) { desc = substr($0, RSTART); sub(/^\}[ \t]*#[ \t]*/, "", desc) }
      else if (cmt != "") desc = cmt
      print sec "\t" name "\t(function)\t" trim(desc); cmt = ""; next
    }
    { cmt = "" }
  ' ~/.bash_profile
}
_cheat_fmt() { awk -F'\t' '{ n++; S[n] = $1; N[n] = $2; C[n] = $3; D[n] = $4; if (length($1) > w) w = length($1) }
  END { for (i = 1; i <= n; i++) { c = C[i]; if (length(c) > 42) c = substr(c, 1, 41) "…"
    printf "%s\t%-" (w + 3) "s %-13s %-43s %s\n", N[i], "[" S[i] "]", N[i], c, (D[i] == "" ? "" : "# " D[i]) } }'; }
cheat() {
  if [ -t 1 ] && command -v fzf >/dev/null; then
    local pick; pick=$(_cheat_list | _cheat_fmt | fzf --delimiter='\t' --with-nth=2 --query="$*" \
      --prompt='alias/function > ' --header='Enter: put on command line · Esc: close' --height=60% --layout=reverse --border) || return
    pick=${pick%%$'\t'*}
    if [ -n "$ZSH_VERSION" ]; then print -z -- "$pick "; else echo "$pick"; fi
  else
    _cheat_list | _cheat_fmt | cut -f2- | { if [ -n "$*" ]; then grep -i -- "$*"; else cat; fi; }
  fi
}
# Option+/  -> open the cheat sheet from anywhere on the prompt, insert the choice at the cursor
# (in iTerm2, set Profiles > Keys > Left Option key to "Esc+" so Option works as Alt)
if [ -n "$ZSH_VERSION" ]; then
  _cheat_widget() {
    local pick; pick=$(_cheat_list | _cheat_fmt | fzf --delimiter='\t' --with-nth=2 --prompt='alias/function > ' \
      --header='Enter: insert · Esc: close' --height=60% --layout=reverse --border) && LBUFFER+="${pick%%$'\t'*} "
    zle reset-prompt
  }
  zle -N _cheat_widget; bindkey '\e/' _cheat_widget
elif [ -n "$BASH_VERSION" ] && [[ $- == *i* ]]; then
  _cheat_bash() { local p; p=$(_cheat_list | _cheat_fmt | fzf --delimiter='\t' --with-nth=2 --height=60% --layout=reverse --border) && READLINE_LINE+="${p%%$'\t'*} " && READLINE_POINT=${#READLINE_LINE}; }
  bind -x '"\e/": _cheat_bash'
fi

# ---------- My aliases ----------
# Add your own below. Keep the "# comment" so they show up in `cheat`.
