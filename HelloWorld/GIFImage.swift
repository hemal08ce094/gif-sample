//
//  GIFImage.swift
//  HelloWorld
//
//  A lightweight, dependency-free animated GIF player for SwiftUI.
//  SwiftUI's `Image` cannot animate GIFs, so we decode the individual
//  frames (and their per-frame delays) with ImageIO and drive the
//  animation with a `TimelineView`.
//

import SwiftUI
import ImageIO
import UIKit

/// A decoded GIF: its frames and the matching per-frame delays.
struct DecodedGIF {
    let frames: [UIImage]
    let delays: [TimeInterval]
    let totalDuration: TimeInterval

    /// Cumulative end-time of each frame, used to map elapsed time -> frame index.
    let frameEndTimes: [TimeInterval]

    /// Decode a GIF from a file URL. Returns `nil` if the file isn't a valid GIF.
    init?(url: URL) {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        self.init(source: source)
    }

    /// Decode a GIF from raw data.
    init?(data: Data) {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        self.init(source: source)
    }

    private init?(source: CGImageSource) {
        let count = CGImageSourceGetCount(source)
        guard count > 0 else { return nil }

        var frames: [UIImage] = []
        var delays: [TimeInterval] = []
        frames.reserveCapacity(count)
        delays.reserveCapacity(count)

        for index in 0..<count {
            guard let cgImage = CGImageSourceCreateImageAtIndex(source, index, nil) else { continue }
            frames.append(UIImage(cgImage: cgImage))
            delays.append(DecodedGIF.frameDelay(at: index, source: source))
        }

        guard !frames.isEmpty else { return nil }

        self.frames = frames
        self.delays = delays
        self.totalDuration = delays.reduce(0, +)

        var running: TimeInterval = 0
        self.frameEndTimes = delays.map { running += $0; return running }
    }

    /// The frame to display at a given elapsed time within the loop.
    func frame(at elapsed: TimeInterval) -> UIImage {
        guard totalDuration > 0 else { return frames[0] }
        let t = elapsed.truncatingRemainder(dividingBy: totalDuration)
        for (i, end) in frameEndTimes.enumerated() where t < end {
            return frames[i]
        }
        return frames[frames.count - 1]
    }

    /// Reads the GIF frame delay, honouring the unclamped delay when present.
    private static func frameDelay(at index: Int, source: CGImageSource) -> TimeInterval {
        let defaultDelay: TimeInterval = 0.1
        guard
            let properties = CGImageSourceCopyPropertiesAtIndex(source, index, nil) as? [CFString: Any],
            let gifProperties = properties[kCGImagePropertyGIFDictionary] as? [CFString: Any]
        else { return defaultDelay }

        let unclamped = gifProperties[kCGImagePropertyGIFUnclampedDelayTime] as? TimeInterval
        let clamped = gifProperties[kCGImagePropertyGIFDelayTime] as? TimeInterval
        let delay = unclamped ?? clamped ?? defaultDelay
        // GIFs with a delay < 0.02s are typically clamped to ~0.1s by browsers.
        return delay < 0.011 ? defaultDelay : delay
    }
}

/// Simple in-memory cache so repeated paging doesn't re-decode the same GIF.
private final class GIFCache {
    static let shared = GIFCache()
    private var store: [String: DecodedGIF] = [:]

    func gif(named name: String) -> DecodedGIF? {
        if let cached = store[name] { return cached }

        // Accept names with or without the ".gif" extension.
        let resource = name.hasSuffix(".gif") ? String(name.dropLast(4)) : name
        guard
            let url = Bundle.main.url(forResource: resource, withExtension: "gif"),
            let decoded = DecodedGIF(url: url)
        else { return nil }

        store[name] = decoded
        return decoded
    }
}

/// A view that plays an animated GIF bundled in the app, looping forever.
///
/// ```swift
/// GIFImage(name: "party")          // loads party.gif from the bundle
/// ```
struct GIFImage: View {
    let name: String

    var body: some View {
        if let gif = GIFCache.shared.gif(named: name) {
            TimelineView(.animation) { context in
                let elapsed = context.date.timeIntervalSinceReferenceDate
                Image(uiImage: gif.frame(at: elapsed))
                    .resizable()
                    .scaledToFit()
            }
        } else {
            // Fallback when the GIF can't be found/decoded.
            ContentUnavailableView(
                "Couldn't load \(name)",
                systemImage: "photo.badge.exclamationmark"
            )
        }
    }
}
