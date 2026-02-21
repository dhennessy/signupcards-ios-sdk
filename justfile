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
    #!/usr/bin/env bash
    set -euo pipefail

    version="{{version}}"

    if ! [[ "${version}" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
        echo "Error: version must be SemVer (e.g. 1.2.3)"
        exit 1
    fi

    if ! command -v gh >/dev/null 2>&1; then
        echo "Error: GitHub CLI is required. Install with: brew install gh"
        exit 1
    fi

    if git rev-parse -q --verify "refs/tags/${version}" >/dev/null; then
        echo "Error: tag ${version} already exists"
        exit 1
    fi

    release_notes_file="$(mktemp)"
    cleanup() {
        rm -f "${release_notes_file}"
    }
    trap cleanup EXIT

    # Extract notes from CHANGELOG.md for this version.
    awk -v ver="${version}" '
        $0 ~ "^## \\[" ver "\\]" { in_section=1; next }
        in_section && $0 ~ "^## " { exit }
        in_section { print }
    ' CHANGELOG.md | sed '/^[[:space:]]*$/d' > "${release_notes_file}"

    git tag -a "${version}" -m "Release ${version}"
    git push origin "${version}"

    if [[ -s "${release_notes_file}" ]]; then
        gh release create "${version}" \
            --verify-tag \
            --title "${version}" \
            --notes-file "${release_notes_file}" \
            --latest
    else
        gh release create "${version}" \
            --verify-tag \
            --title "${version}" \
            --generate-notes \
            --latest
    fi

    echo "Release ${version} tagged, pushed, and published on GitHub."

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
