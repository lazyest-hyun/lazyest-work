# Distribution Notes

## Current distribution status

As of September 6, 2026, version 0.4.7 is prepared locally as an Apple Silicon DMG. The app and DMG passed Developer ID signing, Apple notarization, stapling and Gatekeeper checks. This new version has not been uploaded to a public GitHub Release. Any PKG still available on an earlier public release is an older version.

The current installation route is a verified DMG: verify its SHA-256 checksum, mount it, quit the existing app, copy the app into `/Applications`, and run `/Applications/Lazyest Work.app`. Installed runtime checks are still required; packaging alone does not establish runtime or account-login success.

Public users install one signed and notarized app bundle. The publisher Google OAuth Client ID and callback scheme are embedded at build time, so the app's first-run flow is only:

```text
Sign in with Google -> Allow -> Done
```

Users never edit the app bundle or configure Google Cloud.

Google product icon PNGs are not app resources. The release enables the
Settings -> General installer by default, which downloads icons only into the
current user's Application Support directory. To disable that action for a
specific build, use:

```bash
GWS_GOOGLE_PRODUCT_ICON_DOWNLOADS=0
```

Neutral SF Symbols remain the fallback when the user has not installed the
icons or a download fails.

The app version and build number come from the repository-root `VERSION` and
`BUILD_NUMBER` files. Increment both deliberately before a public build; the
same values are embedded in Info.plist and shown in Settings -> General.

## Publisher Google configuration

- Enable Google Calendar API and Gmail API in the publisher project.
- Create the Google Apple-native OAuth client for the release bundle identifier, `com.lazyest.work`.
- Configure the external audience and declare the requested scopes on the OAuth
  consent screen. The current unverified publication can be used with Google's
  warning and applicable user limits; Google verification is the later step
  for removing that warning and supporting broader public distribution.
- `gmail.labels` is a [non-sensitive Gmail scope](https://developers.google.com/workspace/gmail/api/auth/scopes), so this design does not require a restricted Gmail scope or its third-party security assessment.
- Do not create or bundle a Web client secret.

Build with:

```bash
GWS_BUILD_MODE=distribution \
GWS_GOOGLE_CLIENT_ID="<publisher-client-id>" \
GWS_CODESIGN_IDENTITY="Developer ID Application: ..." \
scripts/build-macos-app.sh --distribution
```

The reversed callback scheme is derived from the Client ID. A mismatched scheme, missing publisher ID, or non-Developer-ID signature fails the build. Direct Developer ID builds use the macOS file-based Keychain item named `auth`, so signed local and distribution builds restore the same Google session without a data-protection access group. They must not inject a custom `keychain-access-groups` entitlement. GoogleSignIn 9.1.0 and GTMAppAuth 5.0.0 are pinned because the direct-distribution adapter uses a private SDK initializer. Its file-to-data-protected migration is intentionally disabled for the file-Keychain destination; credentials are never deleted merely because a Keychain read failed. Review this contract explicitly before upgrading either SDK.

## DMG packaging

After building the current app with the distribution command above, package the signed app with a saved notarytool profile:

```bash
LAZYEST_CODESIGN_IDENTITY="Developer ID Application: <publisher> (<apple-team-id>)" \
LAZYEST_NOTARY_PROFILE="<saved-profile>" \
scripts/package-dmg.sh "$PWD/dist/Lazyest Work.app" "$PWD/dist/Lazyest-Work-0.4.7-macOS-arm64.dmg"
```

This verifies Developer ID and Hardened Runtime, notarizes and staples the app and DMG, checks both with Gatekeeper, and writes the adjacent SHA-256 file. No Developer ID Installer certificate is needed for the DMG. It does not publish a GitHub Release.

## Optional PKG packaging

The existing PKG script remains available to publishers with a usable Developer ID Installer identity. It is separate from the current DMG artifact and still requires all signature, notarization and installed-runtime checks. Store notarization credentials once with `notarytool store-credentials`, then package with the saved profile:

```bash
GWS_GOOGLE_CLIENT_ID="<publisher-client-id>" \
GWS_GOOGLE_PRODUCT_ICON_DOWNLOADS=1 \
GWS_CODESIGN_IDENTITY="Developer ID Application: ... (<apple-team-id>)" \
GWS_INSTALLER_IDENTITY="Developer ID Installer: ... (<apple-team-id>)" \
GWS_NOTARY_PROFILE="lazyest-work-notary" \
scripts/package-macos-release.sh
```

`GWS_INSTALLER_IDENTITY` is required and must belong to the same Apple Team as
`GWS_CODESIGN_IDENTITY`; the script exits before building without it.

The packaging script signs the app with the hardened runtime and notarizes it as
a ZIP, then builds the installer package, notarizes and staples that, checks it
with the Installer Gatekeeper assessment, and writes a `.sha256` beside it. The
optional PKG artifact is `dist/LazyestWork-<version>-macOS.pkg`; its intermediate
ZIP only exists to notarize the app. Current users follow the DMG route above.
`Apple Distribution` certificates are intentionally rejected because they are
for App Store workflows, not direct GitHub distribution.

Local development builds may reuse the publisher ID embedded in an existing `/Applications/Lazyest Work.app`. Distribution artifacts still require an explicit publisher ID at packaging time.

## Microsoft Graph

Teams status is optional. An unmanaged installation uses Microsoft 365 CLI once to authenticate through Microsoft's Azure CLI public client and create a single-tenant `Lazyest Work Personal` public client owned by the signed-in user. The creation command registers `http://localhost`, `User.Read`, and `Presence.ReadWrite`. It does not request tenant-wide administrator consent; the organization may still require approval under its policy. Lazyest Work then uses that generated client directly with OAuth authorization code, PKCE, and a temporary localhost callback. Public client and tenant IDs are stored in app preferences; the refresh credential is stored in Keychain.

The tenant must allow ordinary members to register apps and self-consent to these delegated permissions. This setup does not override tenant policy or Conditional Access. Managed builds may include `GWS_MICROSOFT_CLIENT_ID` and `GWS_MICROSOFT_TENANT_ID` only after that client has the app callback and delegated Graph permissions configured. The installer does not copy stale Microsoft client IDs from older app bundles.

The one-time helper installation uses `npm --prefix` under `~/Library/Application Support/Lazyest Work/Tools/microsoft365`, so it does not need macOS administrator access or change another global CLI. Node.js LTS is needed only if this helper is used. A publisher-configured Microsoft public client skips the helper entirely.

The setup login uses Microsoft's Azure CLI public client with a temporary owner-only home directory and may receive broad delegated directory capabilities while registering the user's app. This is a policy-dependent bootstrap, not a guarantee that every tenant permits setup. A production publisher should prefer a configured and reviewed Microsoft public client where available. Existing `m365` connections are neither switched nor modified.

OAuth uses state validation and PKCE. Simultaneous refreshes share one refresh operation, and signing out invalidates pending refreshes. The status automation checks the account and current status before clearing a still-active Busy value it recorded. Microsoft Graph's preferred-presence API does not expose ownership of a later manually selected Busy status; that particular manual change cannot be distinguished from the app's Busy value.

Primary references: [Presence.ReadWrite](https://learn.microsoft.com/en-us/graph/permissions-reference#presencereadwrite), [setUserPreferredPresence](https://learn.microsoft.com/en-us/graph/api/presence-setuserpreferredpresence?view=graph-rest-1.0), [clearUserPreferredPresence](https://learn.microsoft.com/en-us/graph/api/presence-clearuserpreferredpresence?view=graph-rest-1.0).

## Security

- Google auth is handled by Google Sign-In and Keychain.
- Calendar uses `calendar.events.readonly` for the primary calendar's upcoming events.
- Gmail uses `gmail.labels` only for the Inbox unread count and does not send desktop mail alerts.
- Teams call block uses local macOS Accessibility and event monitoring permissions only when enabled.
- Teams status uses a user-owned public client and delegated Microsoft Graph access obtained through browser OAuth with PKCE. It sets user preferred presence and stores its refresh credential in Keychain.
- Generated Google product icons are ignored by Git.
- Public GitHub Release builds require Developer ID signing and notarization; local source builds do not.
