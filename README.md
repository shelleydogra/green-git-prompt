# Green Git Prompt

A minimal Zsh prompt with clean directory paths and green Git branches.

Built for developers who prefer simplicity.

## Preview

```text
/ >
/Desktop >
/Desktop/my-project (main) >
/Desktop/my-project (feature/development) >
```

The Git branch appears in green. The directory path and
prompt symbol use your Terminal's default foreground color.

## Features

- Home-relative paths without the tilde (~).
- Green Git branch names enclosed in parentheses.
- Full absolute paths outside your home directory.
- Automatic branch detection.
- Short commit hashes in detached HEAD state.
- Automatic configuration backups.
- Safe reinstallation and upgrades.
- Simple uninstallation.
- No additional packages required.

## Prerequisites

- macOS
- Zsh
- Git

Check your environment:

```sh
echo $SHELL
git --version
```

If Git is missing, install Apple's Command Line Tools:

```sh
xcode-select --install
```

Homebrew, Node.js, Python and a GitHub account are not required.

## Installation

Clone the repository and run the installer:

```sh
git clone https://github.com/shelleydogra/green-git-prompt.git
cd green-git-prompt
./install.sh
exec zsh -l
```

Review install.sh before running it if you want to inspect
the changes it makes to your shell configuration.

## How it works

Green Git Prompt adds a managed configuration block to
your Zsh configuration file.

It uses Zsh's precmd hook to update the prompt before
each command.

The displayed directory is relative to your home folder.
For example:

| Actual directory | Displayed directory |
| --- | --- |
| /Users/alex | / |
| /Users/alex/Desktop | /Desktop |
| /Users/alex/Desktop/project | /Desktop/project |
| /Applications | /Applications |

This changes only the visual prompt. It does not change
your actual working directory or filesystem.

Use pwd to display your actual working directory.

## Updating

From the cloned repository:

```sh
git pull
./install.sh
exec zsh -l
```

The installer replaces its existing managed configuration
block rather than creating duplicate prompt hooks.

## Uninstallation

From the cloned repository:

```sh
./uninstall.sh
exec zsh -l
```

The uninstaller removes the managed configuration block
while preserving unrelated shell settings.

## Backups

The installer and uninstaller create uniquely named
backups of your Zsh configuration before modifying it.

The backup location is printed after each operation.

## Compatibility

Designed and tested on macOS with Zsh and Git.

Existing prompt frameworks such as Starship,
Powerlevel10k and Oh My Zsh themes may conflict.

The prompt uses your Terminal's existing color palette.
The exact shade of green may vary between themes.

Other operating systems and prompt frameworks have
not been formally tested.

## Testing

Run the automated regression suite:

```sh
./test.sh
```

Tests run in isolated temporary directories and do not
modify your personal Zsh configuration.

The initial release includes 15 passing tests covering
installation, reinstallation, backups, directory paths,
Git branches, detached HEAD and uninstallation.

## Philosophy

Simple by design.

No icons, timestamps, unnecessary status indicators
or complicated themes.

Just your directory and Git branch.

## Author

Developed by **Shelley Dogra**, founder of
[Code Structure](https://codestructure.com).

An open-source utility by Code Structure, built to make
everyday development workflows simpler and more enjoyable.

## License

MIT License. See LICENSE for details.
