# Contributing

## Branches and pull requests

`main` is the protected integration branch. Start from the latest `origin/main` and use `feature/<name>` for features, tests, or documentation and `fix/<name>` for bug fixes. Send all changes through pull requests.

Reuse the existing tests and add or update coverage for changed behavior. Update the README and `doc/snippet-picker.txt` when the public API, defaults, dependencies, or installation instructions change. Record user-visible changes under Unreleased in the changelog.

Use `gh pr create --base main` and add `Closes #123` to the body when the PR resolves an issue. Use `gh pr checks --watch` to monitor CI and `gh run view --log-failed` to diagnose failures. Re-run local verification after fixes. Once the required checks pass and manual verification is complete, merge with `gh pr merge --squash --delete-branch` and prune obsolete remote-tracking branches with `git fetch --prune`.

## Automated verification

Install StyLua and Luacheck. Use the LuaSnip and Snacks.nvim revisions in the CI workflow to reproduce CI locally. Pass absolute dependency paths to the test runner and set `NVIM` to select an executable.

```sh
stylua --check lua tests
luacheck lua tests
NVIM=nvim bash tests/run.sh /absolute/path/to/LuaSnip /absolute/path/to/snacks.nvim
```

The runner uses an isolated XDG profile. It covers source filtering and normalization, missing dependencies, and a real picker with LuaSnip and Snacks.nvim. CI runs on PR creation and updates and after changes land on `main`.

## Manual release verification

Use a separate Neovim profile and register sample snippets in the current filetype, in `all`, and in an extended filetype. Include a hidden snippet, a long wide-character label, and a snippet with tabstops.

- Exercise each documented installation method. Use Neovim 0.12 or later for vim.pack. In the local lazy.nvim spec, verify the first mapped call and inspect `debug.getinfo(require("snippet-picker").open, "S").source` to confirm the checkout was loaded.
- Open the picker with the documented mapping and with `open()`. Check the list and the stacked Preview and Details. Search separately by trigger, name, description, and filetype. Verify empty results and hidden entries.
- Navigate quickly, resize the terminal, close and reopen. Check column alignment and watch for stale panels.
- Confirm a snippet inside existing text. Check the insertion position and tabstops. Copy via the default mapping and paste into a separate application with a real clipboard provider. Repeat with copying disabled and verify your custom layout and title.

## Releases

The maintainer approves each release after CI on the target `main` commit and manual verification. Move the Unreleased notes to the version heading through a PR. After approval, use `gh release create` with the approved commit as the target and the reviewed changelog excerpt as the release notes.

GitHub source archives are sufficient for this Lua plugin. A release workflow could prepare a draft from approved release notes, but before adopting one, decide who may dispatch it and require an explicit approval step before publishing.
