set -o vi

export PATH="$HOME/.bin:$PATH"

export PS1="\[$(tput bold)\]\w${NL}>\[$(tput sgr0)\] "

if [ -d "$HOME/.profile.d" ]; then
  for file in "$HOME/.profile.d"/*; do
    if [ -r "$file" ]; then
      . "$file"
    fi
  done
  unset file
fi
