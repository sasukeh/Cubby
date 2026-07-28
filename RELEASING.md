# Releasing Cubby

Cubby is distributed outside the Mac App Store with a Developer ID certificate, and updates are
delivered by Sparkle. The App Store is not an option: Cubby is GPL-3.0, which is incompatible with
the App Store terms.

No App ID and no provisioning profile are involved. The app ships with no entitlements.

## Prerequisites

- A **Developer ID Application** certificate in the login keychain.
- Notarization credentials stored once, under the profile name `cubby-notary`:

      xcrun notarytool store-credentials cubby-notary \
        --apple-id <your Apple ID> --team-id R64SQWSBG9 --password <app-specific password>

  App-specific passwords are created at <https://appleid.apple.com> under
  Sign-In and Security. The App Store Connect API key route works too, but needs an Issuer ID.

- The Sparkle **private signing key** in the login keychain. It was generated once with Sparkle's
  `generate_keys` and is not stored in this repository. Losing it means existing installs can no
  longer verify updates, so back it up (`generate_keys -x <file>`) somewhere safe.

## Build

`CODE_SIGN_INJECT_BASE_ENTITLEMENTS=NO` is required. Without it Xcode injects
`com.apple.security.get-task-allow`, and the notary service rejects any build carrying it.

    xcodebuild -project Ice.xcodeproj -scheme Ice -configuration Release \
      -derivedDataPath build \
      CODE_SIGN_STYLE=Manual \
      CODE_SIGN_IDENTITY="Developer ID Application: 京平 森山 (R64SQWSBG9)" \
      DEVELOPMENT_TEAM=R64SQWSBG9 \
      CODE_SIGN_INJECT_BASE_ENTITLEMENTS=NO \
      OTHER_CODE_SIGN_FLAGS="--timestamp --options=runtime" \
      build

Note that the team identifier is `R64SQWSBG9`, which is the certificate's OU — not the string in
the certificate's common name.

Verify before going further:

    codesign -dvvv build/Build/Products/Release/Cubby.app     # expect Developer ID + flags=0x10000(runtime)
    codesign -d --entitlements - build/Build/Products/Release/Cubby.app   # expect no entitlements

## Re-sign the Sparkle helpers

    scripts/sign-release.sh build/Build/Products/Release/Cubby.app

This step is not optional. Sparkle ships `Autoupdate`, `Updater.app`, `Downloader.xpc`, and
`Installer.xpc` pre-signed ad-hoc, and Xcode does not re-sign code nested inside a framework —
so a build that looks correctly signed from the outside still fails notarization with eight
copies of "The binary is not signed with a valid Developer ID certificate" and "The signature
does not include a secure timestamp". The script signs them innermost-first, preserving
Autoupdate's entitlement, then re-seals the framework and the app.

## Notarize and staple

    cd build/Build/Products/Release
    ditto -c -k --keepParent --sequesterRsrc Cubby.app Cubby.zip
    xcrun notarytool submit Cubby.zip --keychain-profile cubby-notary --wait
    xcrun stapler staple Cubby.app

Stapling changes the app bundle, so the archive must be rebuilt afterwards — the pre-notarization
zip is not the one to ship.

    rm Cubby.zip
    ditto -c -k --keepParent --sequesterRsrc Cubby.app Cubby.zip
    xcrun stapler validate Cubby.app
    spctl -a -vv -t exec Cubby.app     # expect "accepted", source=Notarized Developer ID

## Sign for Sparkle and publish

    sign_update Cubby.zip

`sign_update` comes from the Sparkle package artifacts in DerivedData
(`SourcePackages/artifacts/sparkle/Sparkle/bin/`). It prints the `sparkle:edSignature` and
`length` for the appcast.

1. Create a GitHub release tagged with the version and attach `Cubby.zip`.
2. Update `docs/appcast.xml`: version, build number, `pubDate`, `length`, `edSignature`, and the
   download URL.
3. Add the release to `docs/ReleaseNotes.html`.
4. Push. GitHub Pages serves `docs/` at <https://sasukeh.github.io/Cubby/>, which is the feed URL
   compiled into the app.

The build number (`CURRENT_PROJECT_VERSION`) must increase on every release — Sparkle compares it,
not the marketing version.
