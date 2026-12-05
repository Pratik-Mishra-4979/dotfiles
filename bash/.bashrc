# oh my posh path
export PATH="$PATH:/c/Users/PRATIK/AppData/Local/Microsoft/WindowsApps"

# fzf
export PATH="$PATH:/c/Program Files/fzf/bin"
export FZF_DEFAULT_OPTS="--height 20% --layout=reverse --border"

# history
export HISTFILE="$HOME/.bash_history"
export HISTSIZE=10000
export HISTFILESIZE=20000
export HISTCONTROL=ignoredups:erasedups
shopt -s histappend
PROMPT_COMMAND="history -a; ${PROMPT_COMMAND}"

# my notes fucntion
notes() {
  local input="$*"
  local pattern

  if [ -z "$input" ]; then
    pattern="^(\*+|#\+TITLE:)"
  elif [[ "$input" =~ ^:[a-zA-Z0-9_@#%-]+:$ ]]; then
    pattern="^(\*+.*|#\+FILETAGS:.*)$input"
  elif [[ "$input" =~ ^[a-zA-Z0-9\ _-]+$ ]]; then
    pattern="^(\*+|#\+TITLE:).*$input"
  else
    echo "Error: Invalid search '$input'. Use plain text, :tag:, or leave blank." >&2
    return 1
  fi

  local match
  match=$(grep -rniE --include="*.org" --include="*.txt" --include="*.md" "$pattern" "C:/Users/PRATIK/notes" \
    | sed 's/:/|/2; s/:/|/2' \
    | fzf --delimiter='\|' --with-nth=2.. --preview='cat {1}' --preview-window='right:60%:wrap:+{2}-5')

  if [ -n "$match" ]; then
    emacsclientw.exe -a "" -c -n -F '((visibility . t))' "+$(echo "$match" | cut -d'|' -f2)" "$(echo "$match" | cut -d'|' -f1)"
  fi
}

eval "$(fzf --bash)"
eval "$(oh-my-posh init bash --config 'atomicbit')"
