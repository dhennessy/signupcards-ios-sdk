# A collection of useful scripts to help with the development of the project.
# See https://github.com/casey/just for more information on how to use just.
# Install on a Mac with `brew install just`.

# If everything's installed correctly, run `just --list` to see the available 
# commands (called 'recipes' by just).

# Default target (prevent a recipe from being run by accident)
_default:
    @just --list

# Publish new SDK release (e.g. just make-release 4.5.6)
make-release version: _ensure-git-clean (_ensure-git-branch "main")
    git tag {{version}}
    git push origin --tags
    @echo Release version {{version}} published

# Helper GIT targets

# Warn and exit if the current git branch is not the one specified (e.g. (ensure-git-branch "main"))
_ensure-git-branch branch:
    #!/usr/bin/env bash
    if [[ `git branch --show-current` != {{branch}} ]]; then
        echo "Warning: This command is intend to be run on the {{branch}} branch"
        exit 1
    fi

# Warn and exit if there are uncommitted git changes (NOTE: use `IGNORE_GIT=1` to skip this check)
_ensure-git-clean:
    #!/usr/bin/env bash
    if [[ `git status --porcelain` ]] && [[ "${IGNORE_GIT}" != "1" ]]; then
        echo "Warning: Project has uncommitted changes. Please commit all changes and try again."
        exit 1
    fi
