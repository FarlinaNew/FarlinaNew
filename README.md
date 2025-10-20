# PaleoPlaces

An iOS 17+ SwiftUI app for interactive field mapping by a palaeontologist. Log locations, manage records, view time-bounded statistics, and export CSV/PDF — using only Apple first‑party frameworks.

## Requirements
- Xcode 15 or later
- iOS 17+ (Simulator recommended: iPhone 15 Pro)

## How to run
1. Open `PaleoPlaces.xcodeproj` in Xcode.
2. Select a simulator (e.g., iPhone 15 Pro).
3. Ensure signing is set to Automatic under the target settings (Xcode will prompt if needed).
4. Press ⌘R to build and run.

## First launch
- Allow location access when prompted.
- The app seeds 1–2 sample places if the database is empty.

## Using the app
- Map: long‑press to stage a coordinate; tap the floating "Add Here" to create a record. Use recenter and map style toggle buttons. Pins show categories; when a time filter is active, filtered pins are highlighted in red.
- Places: searchable list, swipe to delete, tap for details.
- Detail: view fields, edit or delete, and “Open on Map”.
- Stats: choose quick ranges (This Year, Last Year, Last 30 Days, All Time) or set a custom range. See counts, category chart (Apple Charts), period breakdown, and a compact grid of matching places. Export CSV or PDF.
- Settings: About and export share links (prepared using the current Stats filter).

## Exports
- CSV: includes title, lat, lon, visitedAt (ISO 8601), category, geologicalPeriod, and notes length.
- PDF: generated with `UIGraphicsPDFRenderer`.
  - Cover page: title and total count.
  - Map page: MapKit snapshot with filtered places rendered as red markers.
  - Table pages: list of filtered places (multi‑page).
- Use the generated ShareLink to AirDrop/Print/Save to Files.

## Frameworks used (Apple first‑party)
- SwiftUI
- MapKit (including `MKMapSnapshotter`)
- CoreLocation
- SwiftData
- PhotosUI / Photos
- Charts
- UIKit graphics (`UIGraphicsPDFRenderer`) for PDF

## Simulator tips
- If no destination appears, install an iOS 17+ simulator from Xcode > Settings > Platforms.
- If build fails with signing error, select your team or use Automatic signing.
- Location: in Simulator, set Features > Location (e.g., Freeway Drive) to simulate movement.

## Project structure
```
Sources/
  App/
  Models/
  Services/
  Views/
  Resources/
PaleoPlaces.xcodeproj/
```
