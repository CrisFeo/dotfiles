declare-option -hidden str-list buffers_data

define-command -override buffers %{
  edit -scratch *buffers*
  set-option window filetype 'buffers'

  execute-keys '%d'
  set-option global buffers_data
  evaluate-commands -buffer * %{ set-option -add global buffers_data "%val{modified}:%val{bufname}" }
  execute-keys '!echo $kak_quoted_opt_buffers_data | xargs -n1 printf "%s\n"<ret>'

  try %{ execute-keys '%<a-s><a-K>^$<ret>ght:sfalse<ret>c_ <esc>' }
  try %{ execute-keys '%<a-s><a-K>^$<ret>ght:strue<ret>c* <esc>' }
  execute-keys '%<a-s><a-K>^$<ret>ghf:;d'
  execute-keys 'gg'
}

rmhooks global buffers-hooks
hook -group buffers-hooks global WinSetOption filetype=buffers %{
  map buffer normal <ret> 'x<a-k>^[*_] <ret>gif lGl:edit <c-r>.<ret>'
  add-highlighter window/buffers group
  add-highlighter window/buffers/ regex '^(_) [^\n]+$' 0:Default
  add-highlighter window/buffers/ regex '^(\*) [^\n]+$' 0:Default 1:yellow
}
