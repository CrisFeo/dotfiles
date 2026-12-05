set -o vi

export PATH="$HOME/.bin:$PATH"

export PS1="\[\033[1m\]\w\n>\[\033[0m\] "

if [ -d "$HOME/.profile.d" ]; then
  for file in "$HOME/.profile.d"/*; do
    if [ -r "$file" ]; then
      . "$file"
    fi
  done
  unset file
fi
