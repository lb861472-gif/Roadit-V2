# Roadit v0.2.0

Roadit is a SwiftUI / SwiftData iOS driving tracker. This update preserves the original trip and garage models and adds the first integrated Roadit AI, vehicle-on-map, OHGO camera, and Live Activity stages.

## Build

1. Open this repository on macOS with current Xcode.
2. Install XcodeGen (`brew install xcodegen`).
3. Run `xcodegen generate` from the repository root.
4. Open `Roadit.xcodeproj`, select the Roadit scheme, and build for a real iPhone.

The GitHub Actions workflow creates an unsigned IPA. Signing and installing still require an appropriate signing method.

## What changed

- Roadit AI tab with speech recognition, spoken answers, typed questions, listening status, and immediate stop controls.
- The assistant's first-stage answers use actual saved SwiftData drives and vehicle records. It is intentionally deterministic; an external LLM is not wired up yet.
- Automatic driving detection continues to reuse the existing `DriveTracker`, Bluetooth/CarPlay connection signal, GPS tracking, and CoreMotion walking signal. Speed-only trip starts now also require CoreMotion to classify the activity as automotive, reducing cycling/walking false starts.
- A Live Activity and Dynamic Island widget show the active trip, selected vehicle, distance, and elapsed time.
- The active vehicle's colored car icon and recorded route appear on the Home and Cameras maps.
- Garage entry now offers make/model/year pickers for common vehicles, custom make/model entry, and color selection.
- OHGO's official camera endpoint is supported. Add your OHGO public API key under Settings → ODOT / OHGO traffic cameras. The key is stored in the iOS Keychain, not committed in source. If no key is configured, the original sample camera pins remain visible.

## iOS background and microphone behavior

- Background GPS recording uses the existing Core Location background location mode and requires the user to grant **Always** location access. iOS can still defer or interrupt updates under system conditions; no app can guarantee uninterrupted tracking after force-quit or every termination scenario.
- When a trip starts, Roadit switches its internal driving state to ready and starts/updates a Live Activity. This does **not** start microphone capture.
- Speech recognition starts only after the user explicitly starts a voice interaction while Roadit is foregrounded. iOS does not provide a general-purpose way for an app to silently launch continuous wake-word listening from a background GPS event. Siri/App Shortcuts can open Roadit Assistant as an additional hands-free entry point.
- Voice recordings are not written to disk by this implementation. Speech recognition sends audio to Apple's speech recognition service when Apple's on-device recognition is unavailable; the app does not persist the recording.

## Not yet implemented

- An LLM-backed conversational service, contextual traffic-ahead analysis, maintenance reminder persistence, and odometer-based mileage entry.
- A true Siri conversational action that can answer every Roadit query without opening the app; the included App Shortcut opens Roadit Assistant.
- Full end-to-end device testing and an Xcode archive. This environment does not include Apple's iOS SDK or Xcode, so the project must be built and tested on macOS before distribution.
