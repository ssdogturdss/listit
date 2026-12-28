# SwiftUI in Clownin — how it really works

This is a real SwiftUI project. Your screens are Swift files in the
`App/` folder. Start with `App/ContentView.swift`.

## The honest limit

SwiftUI is Apple's own framework. It only compiles with Xcode on a Mac.
Clownin's towers run Linux, so they cannot compile SwiftUI or show an
exact Apple preview. Anyone who tells you otherwise is faking it.

So Clownin gives you three real paths instead:

## 1. Install on your iPhone today (no Mac needed) ⭐

Tap **Build → 📱 Build iPhone app**.

Your SwiftUI views are placed inside a thin Expo shell, then Expo's Mac
builders (EAS) compile and sign the app for your registered phones.
The screens you see on the phone are your real SwiftUI. The shell is
only there so the build can be signed and installed without owning a
Mac. Internal distribution only (your registered phones, up to 100 a
year) — not the App Store.

Notes for this path:
- Your root screen is the view inside `WindowGroup { ... }` in
  `App/MyAppApp.swift` (ContentView by default). Keep that shape.
- Add screens as more `.swift` files in `App/`. They are picked up
  automatically at build time.
- App icon / name / bundle id for this path come from the Clownin
  project name, not from the Xcode project below.
- Capabilities that need entitlements (push, iCloud, Sign in with
  Apple…) need extra setup — ask LeLu before relying on them.

## 2. Sketch preview (instant, approximate)

Tap **Preview**. Clownin draws an approximate sketch of your SwiftUI
layout (stacks, text, buttons, toggles, lists, navigation) so you can
check the shape of a screen in seconds. It is NOT Apple's rendering
and it does not run your Swift logic. The real check is path 1.

## 3. Standalone Xcode project (the "real" Apple way)

`MyApp.xcodeproj` is a complete Xcode project:

- Open it in Xcode on any Mac and press Run.
- Or push this project to GitHub: `.github/workflows/ios.yml`
  compiles it on GitHub's Mac runners on every push (compile check
  only, no signing/installing).
- Or use **Xcode Cloud** for signed builds + TestFlight without owning
  a Mac: in App Store Connect → your app → Xcode Cloud, connect the
  GitHub repo, pick the MyApp scheme, and set your team. One-time
  setup with your Apple ID; after that every push can build. Before
  that, set DEVELOPMENT_TEAM and PRODUCT_BUNDLE_IDENTIFIER in
  `MyApp.xcodeproj/project.pbxproj` (or in Xcode's Signing tab).

## Editing tips

- Big text and big tap targets: `.font(.title3)` or bigger, like the
  starter screen.
- New Swift files: create them under `App/` so both build paths see
  them. For the Xcode project path, also add the file to the target in
  Xcode (or ask LeLu to wire it into project.pbxproj).
- Pictures: Clownin project files are text, so binary images can't
  live here yet. Use SF Symbols (`Image(systemName: "star.fill")`)
  or load images from a URL with AsyncImage.
