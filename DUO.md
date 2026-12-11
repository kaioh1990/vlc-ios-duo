# VLC for iOS — iPhone Duo edition

A fork of [VLC for iOS](https://code.videolan.org/videolan/vlc-ios) 3.7.3 that makes the app
work properly on Apple's foldable **iPhone Duo**, built with Xcode 27 / the iOS 27 SDK.
Work happens on the `duo` branch.

## What changes

**Works on the Duo**
- **Tab bar:** shows as iOS's floating side bar on the unfolded screen. VLC's legacy tab bar styling stopped
  the iOS 26+ bar from drawing its items there.
- **External display detection:** the Duo's second built-in panel is no longer mistaken for a TV. This removes
  the stuck "This video is playing on the TV" card and the unneeded external-screen output.
- **Half-open player:** when the hinge is partly folded (`UIHingeInteraction`, iOS 27.1+), video plays in one
  half and the controls stay on a dark panel in the other.
- **Safe areas:** the player clears the Duo's real, one-sided safe area instead of a hard-coded 30 pt notch,
  and the home-indicator strip uses the theme background.

**Resizability groundwork**
- `UIScreen.main`, device-orientation and phone-vs-iPad checks replaced with window, trait and safe-area based
  layout, so screens adapt when the window changes size (fold/unfold, Stage Manager).

**Build and personal-build changes** (not intended for upstream)
- Builds with Xcode 27: iOS 15 minimum, arm64 only, AFNetworking private-header fix in the `Podfile`.
- `Buildsystem/SharedConfig.xcconfig` sets a personal bundle prefix, and the Debug app target uses
  `Resources/iOS/VLC-Duo-Dev.entitlements`. That file drops VideoLAN-only capabilities (multicast, CarPlay,
  Apple Pay, iCloud container), so the app can be signed with a personal team.
- The monthly donation prompt is turned off.

## Building

```bash
pod install
xcodebuild -workspace VLC.xcworkspace -scheme VLC-iOS -configuration Debug \
  -destination 'id=<your device id>' DEVELOPMENT_TEAM=<your team id> -allowProvisioningUpdates build
```

Change `BUNDLE_IDENTIFIER_PREFIX` in `Buildsystem/SharedConfig.xcconfig` to your own reverse-DNS name first.
Cloud sign-ins (OneDrive, pCloud, Dropbox, Box) need your own client IDs. The public VLC source ships them
empty.

## License

Same as VLC for iOS (GPLv2 / MPLv2, see `COPYING`). All credit for VLC goes to VideoLAN and its contributors.
