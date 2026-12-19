if [[ $OSTYPE == darwin* ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# User-local binaries (claude, cw, graphify)
export PATH="$HOME/.local/bin:$PATH"
