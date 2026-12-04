# first time setup

- install `stow` from your package manager
- set up `profile` using the instructions below to ensure other apps
  have a place for their `~/.profile.d/` modules and`~/.bin/`
  executables

## managing packages

perform all management tasks cd'd into the `apps/` directory

to set up dotfiles for one or more applications:

```shell
stow -t ~ <application>...
```

to remove stowed dotfiles for one or more applications:

```shell
stow -t ~ -D <application>...
```

## required transitive dependencies

- `rg` for searching in kakoune
- "Source Code Pro" font for alacritty
