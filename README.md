# instructions

## first time setup

1. install `stow` from your package manager

2. set up `profile` using the instructions below

this ensures that other apps you set up have a place for their
`~/.profile.d/` modules and`~/.bin/` executables

3. source `~/.profile` from your shell-specific profile script

this repo does not overwrite shell-specific profiles such as `.zshrc`
or `.bashrc` as they often require sensitive device-specific
configuration

to handle this you should add `. "$HOME/.profile"` to that file to
pull in all profile customizations from stowed applications.

## managing applications

perform all management tasks cd'd into the `apps/` directory

to set up dotfiles for one or more applications:

```shell
stow -t ~ <application>...
```

to remove stowed dotfiles for one or more applications:

```shell
stow -t ~ -D <application>...
```

## device-specific bundles

a specific user device may be set up with a subset of all available
applications as a "bundle". these bundles consist of a subdirectory
with relative symlinks to included applications from the `apps/`
directory.

similar to before, perform all management tasks cd'd into bundle's
directory

to set up dotfiles for all of this bundle's apps:

```shell
stow -t ~ *
```

likewise, you can remove all stowed dotfiles for this bundle's apps
with:

```shell
stow -t ~ -D *
```

to add an application to the device bundle:

```shell
ln -s ../apps/<application>
```

### copying bundles

if you would like to duplicate a bundle, say to use it as a starting
point for setting up a new device, use `cp -a <existing> <new>` so
symlinks are preserved. if you use `-r`, then the app symlinks will be
followed instead of just copied as-is.

## required transitive dependencies

- `rg` for searching in kakoune
- "Source Code Pro" font for alacritty
