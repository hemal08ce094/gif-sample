# GIF Sample

A small SwiftUI iOS app that plays animated GIFs in a **paginated** viewer.
Tap **Next** / **Previous** to page through the bundled GIFs, one at a time.

## Features

- **Animated GIF playback in SwiftUI** — SwiftUI's `Image` can't animate GIFs, so
  `GIFImage` decodes each frame and its per-frame delay with ImageIO and loops it
  smoothly using `TimelineView`. Decoded GIFs are cached to avoid re-decoding while paging.
- **Pagination** — one GIF on screen at a time with a "GIF X of N" counter and
  Next / Previous buttons that wrap around.
- **Zero-config asset loading** — every `.gif` in the app bundle is auto-discovered
  and sorted by name. Drop a new GIF into the `HelloWorld` folder and it shows up;
  no code changes needed.

## Project structure

| File | Purpose |
|------|---------|
| `HelloWorld/GIFImage.swift` | ImageIO-based GIF decoder + `GIFImage` SwiftUI view |
| `HelloWorld/ContentView.swift` | Paginated viewer with Next / Previous controls |
| `HelloWorld/robot-blue.gif`, `robot-silver.gif` | Sample GIFs |

## Running

Open `HelloWorld.xcodeproj` in Xcode and run on an iOS Simulator or device
(iOS 18+ / built with Xcode 26).

## Adding your own GIFs

Drop any `.gif` file into the `HelloWorld/` folder. The project uses Xcode's
synchronized folders, so the file is added to the build automatically and will
appear in the pager on the next run.
