# Install Instructions for AI Agents

## GitHub Account Routing

- This is a Lazyest brand repository owned by `lazyest-hyun`.
- Use `gh-lazyest` for GitHub CLI operations and the `lazyest-hyun` remote for pushes. Never use `gh auth switch`.
- Keep the repository private unless the user explicitly approves public visibility.
- A source push is not authorization to create a tag, GitHub Release, download, or store submission.

## Distribution install and runtime verification

- Do not launch or use `dist/Lazyest Work.app` for local UI, permission, Keychain, Teams, or runtime testing. Files under `dist/` are packaging artifacts only.
- Runtime verification must use `/Applications/Lazyest Work.app` installed from a verified distribution artifact: the current Developer ID-signed, Apple-notarized and stapled DMG, or an independently verified Developer ID Installer-signed and notarized PKG.
- For current-source DMG verification, build the app in distribution mode with its publisher OAuth configuration and Developer ID Application identity, then package it with `scripts/package-dmg.sh` as documented in `docs/distribution.md`. Require the checksum, app and DMG signatures, notarization, stapled tickets and Gatekeeper checks to pass before copying the app to `/Applications`. After installation, recheck the installed bundle identity/version and strict app signature, then launch and test only `/Applications/Lazyest Work.app`.
- If using the optional PKG route, build and notarize the app and PKG with `scripts/package-macos-release.sh`, verify both signatures and notarization, install that PKG into `/Applications`, and perform the same installed-app checks before runtime testing.
- For a published version, download the intended version from the `lazyest-hyun/lazyest-work` GitHub Release with `gh-lazyest`. Verify its checksum and the distribution-format-specific signatures, notarization, stapled tickets and Gatekeeper assessment before installation. Existing older PKGs must not be mistaken for the new DMG; the current 0.4.7 DMG has been prepared locally but is not yet publicly posted.
- Never treat a source build, a signed app in `dist/`, or successful notarization as runtime verification.
- Do not connect accounts, accept permissions, or change app settings unless the user asks.

The user must enter administrator credentials directly in the macOS Installer UI when installation requires them.
