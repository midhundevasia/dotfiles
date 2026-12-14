# ~/.zshrc: zsh-only settings. Keep this file thin.
# Your aliases and functions live in ~/.bash_profile, which bash and zsh both load.

# ---------- Oh My Zsh (optional) ----------
# Loaded only if it is installed. Install it with --keep-zshrc so it doesn't replace this file:
#   sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended --keep-zshrc
export ZSH="$HOME/.oh-my-zsh"
if [ -d "$ZSH" ]; then
  ZSH_THEME="robbyrussell"
  plugins=(git)
  source "$ZSH/oh-my-zsh.sh"
else
  autoload -Uz compinit && compinit
  PROMPT='%F{cyan}%~%f %# '
fi

# ---------- Your shortcuts ----------
# Loaded AFTER Oh My Zsh so your aliases win any name clash.
[ -f ~/.bash_profile ] && source ~/.bash_profile

# ---------- Shell behaviour (zsh only) ----------
setopt AUTO_CD                         # type a folder name to cd into it
setopt HIST_IGNORE_ALL_DUPS SHARE_HISTORY
HISTSIZE=50000
SAVEHIST=50000
HISTFILE=~/.zsh_history
