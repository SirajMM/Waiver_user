// IconTool.swift
//
// Generates Android and iOS launcher-icon resources for one event icon from a single
// square source image. Called by generate_event_icon.sh; see that script and
// tool/app_icons/README.md for usage. Uses only macOS system frameworks (CoreGraphics,
// ImageIO) so no third-party image tool or licence is needed.
//
// Outputs (paths are relative to the given roots):
//   Android: mipmap-<density>/ic_launcher_<id>.png             legacy, pre-API-26
//            mipmap-<density>/ic_launcher_<id>_foreground.png  adaptive foreground
//            mipmap-anydpi-v26/ic_launcher_<id>.xml            adaptive icon
//            values/ic_launcher_<id>_background.xml            adaptive background colour
//   iOS:     <iosName>.appiconset/ (same sizes as the primary AppIcon set)
//   Preview: <previewDir>/<id>_preview.png (circle, squircle, iOS masks side by side)

import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

// MARK: - Arguments

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(("IconTool: " + message + "\n").data(using: .utf8)!)
    exit(1)
}

func parseArgs() -> [String: String] {
    var result = [String: String]()
    var iterator = CommandLine.arguments.dropFirst().makeIterator()
    while let key = iterator.next() {
        guard key.hasPrefix("--"), let value = iterator.next() else {
            fail("bad arguments near \(key)")
        }
        result[String(key.dropFirst(2))] = value
    }
    return result
}

let args = parseArgs()
func arg(_ name: String) -> String {
    guard let value = args[name], !value.isEmpty else { fail("missing --\(name)") }
    return value
}

let inputPath = arg("input")
let iconId = arg("id")
let iosName = arg("ios-name")
let androidRes = arg("android-res")
let iosAssets = arg("ios-assets")
let previewDir = arg("preview-dir")
guard let cropPercent = Double(arg("crop-percent")), (0...20).contains(cropPercent) else {
    fail("--crop-percent must be a number from 0 to 20")
}

// Adaptive icon geometry (dp on a 108 dp canvas). The artwork is scaled to 66 dp, the
// diameter of Android's guaranteed safe zone, so no launcher mask shape can cut it.
// Its outer 6 % fades into the background colour so no square seam shows.
let adaptiveCanvasDp = 108.0
let artworkDp = 66.0
let visibleDp = 72.0
let featherFraction = 0.06

let srgb = CGColorSpace(name: CGColorSpace.sRGB)!

// MARK: - Image helpers

func loadImage(_ path: String) -> CGImage {
    guard let source = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil),
          let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
        fail("cannot read image \(path)")
    }
    return image
}

func makeContext(_ width: Int, _ height: Int, opaque: Bool) -> CGContext {
    let info = opaque ? CGImageAlphaInfo.noneSkipLast.rawValue : CGImageAlphaInfo.premultipliedLast.rawValue
    guard let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: srgb, bitmapInfo: info) else {
        fail("cannot create a \(width)x\(height) bitmap")
    }
    context.interpolationQuality = .high
    return context
}

func writePNG(_ image: CGImage, _ path: String) {
    let url = URL(fileURLWithPath: path)
    try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    guard let destination = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else {
        fail("cannot write \(path)")
    }
    CGImageDestinationAddImage(destination, image, nil)
    if !CGImageDestinationFinalize(destination) { fail("cannot write \(path)") }
}

func writeText(_ text: String, _ path: String) {
    let url = URL(fileURLWithPath: path)
    try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    do { try text.write(to: url, atomically: true, encoding: .utf8) } catch { fail("cannot write \(path)") }
}

/// Downscales in halving steps before the final resize; a single large-ratio resize
/// (e.g. 3360 px -> 20 px) skips source pixels and looks grainy.
func resized(_ image: CGImage, _ size: Int, opaque: Bool = true) -> CGImage {
    var current = image
    while current.width / 2 >= size * 2 {
        let half = current.width / 2
        let context = makeContext(half, half, opaque: opaque)
        context.draw(current, in: CGRect(x: 0, y: 0, width: half, height: half))
        current = context.makeImage()!
    }
    let context = makeContext(size, size, opaque: opaque)
    context.draw(current, in: CGRect(x: 0, y: 0, width: size, height: size))
    return context.makeImage()!
}

/// Centred square crop that removes `percent` of the side on every edge.
func centreCrop(_ image: CGImage, percent: Double) -> CGImage {
    let side = min(image.width, image.height)
    let inset = Int((Double(side) * percent / 100).rounded())
    let cropSide = side - 2 * inset
    let x = (image.width - side) / 2 + inset
    let y = (image.height - side) / 2 + inset
    guard let cropped = image.cropping(to: CGRect(x: x, y: y, width: cropSide, height: cropSide)) else {
        fail("crop failed")
    }
    return cropped
}

/// RGB bytes of a small opaque copy, for sampling.
func samplePixels(_ image: CGImage, _ n: Int) -> (CGContext, UnsafeMutablePointer<UInt8>) {
    let context = makeContext(n, n, opaque: true)
    context.draw(image, in: CGRect(x: 0, y: 0, width: n, height: n))
    let pointer = context.data!.bindMemory(to: UInt8.self, capacity: context.bytesPerRow * n)
    return (context, pointer)
}

/// Average colour of the outer ring; used as the adaptive background so the faded
/// artwork edge blends in.
func edgeColour(_ image: CGImage) -> (UInt8, UInt8, UInt8) {
    let n = 64
    let (context, p) = samplePixels(image, n)
    var r = 0, g = 0, b = 0, count = 0
    for y in 0..<n {
        for x in 0..<n where x < 2 || y < 2 || x >= n - 2 || y >= n - 2 {
            let o = y * context.bytesPerRow + x * 4
            r += Int(p[o]); g += Int(p[o + 1]); b += Int(p[o + 2]); count += 1
        }
    }
    return (UInt8(r / count), UInt8(g / count), UInt8(b / count))
}

/// Warns when a corner is near-white and unsaturated, i.e. a baked-in rounded corner
/// the crop did not remove.
func checkCorners(_ image: CGImage) -> [String] {
    let n = 200
    let (context, p) = samplePixels(image, n)
    var warnings = [String]()
    let corners = [("top-left", 0, n - 1), ("top-right", n - 1, n - 1), ("bottom-left", 0, 0), ("bottom-right", n - 1, 0)]
    for (name, x, y) in corners {
        let o = y * context.bytesPerRow + x * 4
        let r = Int(p[o]), g = Int(p[o + 1]), b = Int(p[o + 2])
        if min(r, g, b) > 225 && max(r, g, b) - min(r, g, b) < 30 {
            warnings.append("\(name) corner is near-white (\(r),\(g),\(b)); increase --crop-percent")
        }
    }
    return warnings
}

func featherMask(_ size: Int, fraction: Double) -> CGImage {
    let gray = CGColorSpaceCreateDeviceGray()
    let context = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: size,
                            space: gray, bitmapInfo: CGImageAlphaInfo.none.rawValue)!
    let p = context.data!.bindMemory(to: UInt8.self, capacity: size * size)
    let feather = max(1.0, fraction * Double(size))
    for y in 0..<size {
        for x in 0..<size {
            let distance = Double(min(min(x, y), min(size - 1 - x, size - 1 - y))) + 0.5
            var t = min(1.0, distance / feather)
            t = t * t * (3 - 2 * t)
            p[y * size + x] = UInt8((t * 255).rounded())
        }
    }
    return context.makeImage()!
}

func adaptiveForeground(_ image: CGImage, canvas: Int) -> CGImage {
    let context = makeContext(canvas, canvas, opaque: false)
    let side = Int((Double(canvas) * artworkDp / adaptiveCanvasDp).rounded())
    let origin = (canvas - side) / 2
    let rect = CGRect(x: origin, y: origin, width: side, height: side)
    context.saveGState()
    context.clip(to: rect, mask: featherMask(side, fraction: featherFraction))
    context.draw(resized(image, side), in: rect)
    context.restoreGState()
    return context.makeImage()!
}

// MARK: - Generate

let source = loadImage(inputPath)
if source.width != source.height {
    fail("source is \(source.width)x\(source.height); it must be square. Crop it by hand first so the focal point is chosen deliberately.")
}
if source.width < 1024 {
    fail("source is \(source.width) px; at least 1024 px is needed for the iOS marketing icon")
}

let artwork = centreCrop(source, percent: cropPercent)
for warning in checkCorners(artwork) { print("WARNING: \(warning)") }
let (br, bg, bb) = edgeColour(artwork)
let backgroundHex = String(format: "#%02X%02X%02X", br, bg, bb)
let generatedNote = "Generated by tool/app_icons/generate_event_icon.sh. Do not edit by hand."

// Android
let densities: [(String, Double)] = [("mdpi", 1), ("hdpi", 1.5), ("xhdpi", 2), ("xxhdpi", 3), ("xxxhdpi", 4)]
var largestForeground: CGImage?
for (density, scale) in densities {
    let legacy = Int(48 * scale)
    let canvas = Int(adaptiveCanvasDp * scale)
    writePNG(resized(artwork, legacy), "\(androidRes)/mipmap-\(density)/ic_launcher_\(iconId).png")
    let foreground = adaptiveForeground(artwork, canvas: canvas)
    writePNG(foreground, "\(androidRes)/mipmap-\(density)/ic_launcher_\(iconId)_foreground.png")
    largestForeground = foreground
}
writeText("""
<?xml version="1.0" encoding="utf-8"?>
<!-- \(generatedNote) -->
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
  <background android:drawable="@color/ic_launcher_\(iconId)_background"/>
  <foreground android:drawable="@mipmap/ic_launcher_\(iconId)_foreground"/>
</adaptive-icon>

""", "\(androidRes)/mipmap-anydpi-v26/ic_launcher_\(iconId).xml")
writeText("""
<?xml version="1.0" encoding="utf-8"?>
<!-- \(generatedNote) -->
<resources>
    <color name="ic_launcher_\(iconId)_background">\(backgroundHex)</color>
</resources>

""", "\(androidRes)/values/ic_launcher_\(iconId)_background.xml")

// iOS: mirror the primary AppIcon set so no size is missing. Icons must be opaque.
let iosEntries: [(String, Double, Int)] = [
    ("iphone", 20, 2), ("iphone", 20, 3), ("iphone", 29, 1), ("iphone", 29, 2), ("iphone", 29, 3),
    ("iphone", 40, 2), ("iphone", 40, 3), ("iphone", 60, 2), ("iphone", 60, 3),
    ("ipad", 20, 1), ("ipad", 20, 2), ("ipad", 29, 1), ("ipad", 29, 2), ("ipad", 40, 1), ("ipad", 40, 2),
    ("ipad", 76, 1), ("ipad", 76, 2), ("ipad", 83.5, 2),
    ("car", 60, 2), ("car", 60, 3),
    ("ios-marketing", 1024, 1),
]
let setDir = "\(iosAssets)/\(iosName).appiconset"
try? FileManager.default.removeItem(atPath: setDir)
var jsonImages = [String]()
for (idiom, size, scale) in iosEntries {
    let sizeText = size == size.rounded() ? String(Int(size)) : String(size)
    let file = "\(iosName)-\(sizeText)@\(scale)x~\(idiom).png"
    writePNG(resized(artwork, Int((size * Double(scale)).rounded())), "\(setDir)/\(file)")
    jsonImages.append("""
        {
          "filename" : "\(file)",
          "idiom" : "\(idiom)",
          "scale" : "\(scale)x",
          "size" : "\(sizeText)x\(sizeText)"
        }
    """)
}
writeText("""
{
  "images" : [
\(jsonImages.joined(separator: ",\n"))
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}

""", "\(setDir)/Contents.json")

// Preview: Android circle mask, Android squircle mask, iOS mask.
let tile = 432
let gap = 32
let preview = makeContext(tile * 3 + gap * 4, tile + gap * 2, opaque: true)
preview.setFillColor(gray: 0.92, alpha: 1)
preview.fill(CGRect(x: 0, y: 0, width: preview.width, height: preview.height))
let fullAdaptive = makeContext(tile, tile, opaque: true)
fullAdaptive.setFillColor(red: CGFloat(br) / 255, green: CGFloat(bg) / 255, blue: CGFloat(bb) / 255, alpha: 1)
fullAdaptive.fill(CGRect(x: 0, y: 0, width: tile, height: tile))
fullAdaptive.draw(largestForeground!, in: CGRect(x: 0, y: 0, width: tile, height: tile))
let visiblePx = Int(Double(tile) * visibleDp / adaptiveCanvasDp)
let visibleOrigin = (tile - visiblePx) / 2
let visible = fullAdaptive.makeImage()!.cropping(to: CGRect(x: visibleOrigin, y: visibleOrigin, width: visiblePx, height: visiblePx))!
let masks: [(CGImage, CGPath)] = [
    (visible, CGPath(ellipseIn: CGRect(x: 0, y: 0, width: tile, height: tile), transform: nil)),
    (visible, CGPath(roundedRect: CGRect(x: 0, y: 0, width: tile, height: tile), cornerWidth: CGFloat(tile) * 0.3, cornerHeight: CGFloat(tile) * 0.3, transform: nil)),
    (resized(artwork, tile), CGPath(roundedRect: CGRect(x: 0, y: 0, width: tile, height: tile), cornerWidth: CGFloat(tile) * 0.2237, cornerHeight: CGFloat(tile) * 0.2237, transform: nil)),
]
for (index, (image, path)) in masks.enumerated() {
    preview.saveGState()
    preview.translateBy(x: CGFloat(gap + index * (tile + gap)), y: CGFloat(gap))
    preview.addPath(path)
    preview.clip()
    preview.draw(image, in: CGRect(x: 0, y: 0, width: tile, height: tile))
    preview.restoreGState()
}
writePNG(preview.makeImage()!, "\(previewDir)/\(iconId)_preview.png")

print("OK \(iconId): source \(source.width)px, crop \(cropPercent)% -> \(artwork.width)px, Android background \(backgroundHex), iOS set \(iosName)")
