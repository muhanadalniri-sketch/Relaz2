# FieldOps Oman

Single-user iOS app (SwiftUI + Core Data + Swift Charts) for Oman Oil WOs and NAMA WNSC.
- iOS 16+ / Xcode 15+ / Swift 5.9 (Swift Package-based iOS application).
- Two themes: **Oman Oil (blue)** and **NAMA (red)** with press interactions (scale=0.98, tilt 2–4°, gradient morph, inner shadow), haptics, and accessibility (RTL Arabic by default).

## Run
1. Open **Package.swift** in Xcode 15+.
2. Select target **FieldOps Oman** (from the package product) and run on iPhone/iPad (iOS 16+).
3. First launch seeds sample data.

### Notes
- CloudKit sync is stubbed (off by default) to keep the package portable; wire up entitlements if you want iCloud sync.
- PDF export uses **PDFKit**, CSV export is built-in.
- Face ID lock is optional; enable it from Settings inside the app.

## Structure
- **Sources/App**: Swift code organized by layers (Views ↔ ViewModels ↔ Services ↔ Persistence).
- **Resources**: Assets, Localizations, Core Data model.
- **Tests**: Unit tests for duration/validation/colors; a basic UI test stub.

## Accessibility
- Arabic RTL is primary; English can be toggled in Settings.
- Reduce Motion disables tilt/parallax and uses minimal color change.

## License
For internal use. Edit as needed.
