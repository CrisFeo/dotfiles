declare-option -hidden str dir_cd '.'
declare-option -hidden str dir_target ''

define-command -override -params .. directory %{
  set-option global dir_cd .
  evaluate-commands %sh{
    case "$1" in
      # Without an argument, default to the current buffer directory
      '') dir="$(dirname "$kak_buffile")" ;;
      # Expand ~
      ~*) dir="$HOME/${1#?}" ;;
       *) dir="$1" ;;
    esac
    printf "dir-show '$dir'"
  }
}

define-command -override -hidden -params .. dir-show %{
  # Set up the persistent scratch buffer
  edit -scratch *dir*
  set-option window filetype 'dir'
  # Set dir_cd to the passed in path, expanding to an absolute path
  evaluate-commands %sh{
    case "$1" in
      /*) dir="$1" ;;
       *) dir="$kak_opt_dir_cd/$1" ;;
    esac
    dir="$(readlink -f "$dir")"
    printf "set-option global dir_cd '$dir'"
  }
  # Clear the buffer
  execute-keys -draft '%d'
  # Insert the 'cd' header
  execute-keys -draft "icd '%opt{dir_cd}'<ret><esc>"
  # Insert all directory entries
  execute-keys -draft %sh{
    printf 'i'
    ls -Ap "$kak_opt_dir_cd" | sed -e 's/^/# /'
    printf '<esc>'
  }
  # Remove blank lines
  try %{ execute-keys -draft '%<a-s><a-k>^$<ret>d' }
  # Add the entry for the parent directory
  try %{ execute-keys -draft 'ggo# ../<esc>gh' }
  execute-keys 'ggj'
}

define-command -override -hidden dir-forward %{
  # Read the 'cd' header to retrieve dir_cd
  evaluate-commands -draft %{
    execute-keys %{ggxs^cd <ret>lGls[^']<ret><A-_>}
    set-option global dir_cd %val{selection}
  }
  # Parse the target from the selected line
  evaluate-commands -draft -save-regs a %{
    # Open the selected line in a scratch buffer
    execute-keys '<a-s>;,x_"ay'
    edit -scratch
    execute-keys '"a<A-P>'
    try %{
      # Strip the line prefix
      execute-keys 'xs^# <ret>d'
      # Remove any single quotes
      try %{ execute-keys "xs<'><ret>d" }
      # Store what remains as the dir_target
      execute-keys 'x_'
      set-option global dir_target %val{selection}
    }
    # Clean up the temporary buffer
    delete-buffer
  }
  # Navigate to the dir_target, whether a directory or a file
  evaluate-commands %sh{
    target="$kak_opt_dir_cd/$kak_opt_dir_target"
    if [ -d "$target" ]; then
      printf "dir-show '$kak_opt_dir_target'"
    else
      printf "edit '$target'"
    fi
  }
}

define-command -override -hidden dir-run %{
  try %{
    # Check if this is an entry, if so navigate to it
    execute-keys -draft '<A-s>;,xs^# <ret>'
    dir-forward
  } catch %{
    # Otherwise try and execute the buffer in the shell
    execute-keys -draft '%|. /dev/stdin<ret>'
    dir-show .
  }
}

define-command -override -hidden -params .. dir-eval %{
  execute-keys '|. /dev/stdin<ret>'
  dir-show .
}

rmhooks global dir-hooks
hook -group dir-hooks global WinSetOption filetype=dir %{
  map buffer normal <ret>       ': dir-run<ret>'
  map buffer normal <backspace> ': dir-show ..<ret>'
  add-highlighter window/dir group
  add-highlighter window/dir/ regex '^cd [^\n]+$' 0:comment
  add-highlighter window/dir/ regex '^# [^\n]+$'  0:list
  add-highlighter window/dir/ regex '^# [^\n]+/$' 0:link
  add-highlighter window/dir/ regex '^# '         0:comment
}
