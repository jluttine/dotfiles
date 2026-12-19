# dotfiles

This repository contains my personal dotfiles. I use yadm for managing: https://thelocehiliosan.github.io/yadm/.

## Setting up

You need to have Yadm, Home Manager and optionally SSH installed. For instance:

```
nix-shell -p yadm home-manager openssh
```

Get the dotfiles:

```
yadm clone https://github.com/jluttine/dotfiles.git
```

Set config values if needed. For instance, inside sandbox environments, I set:

```
yadm config local.class sandbox
yadm alt
```

Use Home Manager to set up the rest of the environment:

```
home-manager switch
```

Extra stuff:

Initialize the submodules:

```
yadm submodule --init update ~/.emacs.d
```

After `.emacs.d` is properly populated, install Doom:

```
doom install
```
