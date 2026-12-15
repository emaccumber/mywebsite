// Converts iPhone HEIC (or ProRAW DNG) photos to web-sized JPEGs that keep the HDR gain map.
// Browsers on HDR screens show the HDR version; everything else shows the normal (SDR) image.
// GPS and other metadata are not copied. Orientation is applied.
//
// Usage: swift scripts/heic_to_hdr_jpg.swift <out-dir> [--start N] <photo1.heic> <photo2.heic> ...
// Writes <out-dir>/1.jpg, 2.jpg, ... (or N.jpg, N+1.jpg, ... with --start) in the order given, plus small HDR thumbnails in <out-dir>/thumbs/
// (used by the camera roll grid). Upload both to images/photographs/<album>/ (thumbs/ as a subfolder).
import Foundation
import CoreImage
import ImageIO
import UniformTypeIdentifiers

let maxPixels = 2400
let thumbPixels = 600
let quality = 0.75

var args = Array(CommandLine.arguments.dropFirst())
var start = 1
if args.count > 2, args[1] == "--start", let n = Int(args[2]) {
  start = n
  args.removeSubrange(1...2)
}
guard args.count >= 2 else {
  print("Usage: swift scripts/heic_to_hdr_jpg.swift <out-dir> [--start N] <photo1.heic> [photo2.heic ...]")
  exit(1)
}
let outDir = URL(fileURLWithPath: args[0])
let thumbDir = outDir.appendingPathComponent("thumbs")
try FileManager.default.createDirectory(at: thumbDir, withIntermediateDirectories: true)

// Decode as HDR, resize to `pixels` on the long side, and write a JPEG with an HDR gain map
func convert(_ path: String, pixels: Int, to outURL: URL) {
  guard let img = decodeHDR(path, pixels: pixels),
        let dest = CGImageDestinationCreateWithURL(outURL as CFURL, UTType.jpeg.identifier as CFString, 1, nil) else {
    print("ERROR: can't convert to \(outURL.path)"); exit(1)
  }
  // Write a normal JPEG plus a gain map so HDR screens can brighten the highlights
  let encode: [CFString: Any] = [
    kCGImageDestinationLossyCompressionQuality: quality,
    kCGImageDestinationEncodeRequest: kCGImageDestinationEncodeToISOGainmap,
  ]
  CGImageDestinationAddImage(dest, img, encode as CFDictionary)
  guard CGImageDestinationFinalize(dest) else { print("ERROR: can't write \(outURL.path)"); exit(1) }

  let out = CGImageSourceCreateWithURL(outURL as CFURL, nil)!
  let hasGainMap = CGImageSourceCopyAuxiliaryDataInfoAtIndex(out, 0, kCGImageAuxiliaryDataTypeISOGainMap) != nil
  let size = (try? FileManager.default.attributesOfItem(atPath: outURL.path)[.size] as? Int) ?? 0
  print("  -> \(outURL.path)  \(img.width)x\(img.height)  \(size / 1000) KB  HDR: \(hasGainMap ? "yes" : "NO")")
}

// Decode a photo as HDR with orientation applied, `pixels` on the long side
func decodeHDR(_ path: String, pixels: Int) -> CGImage? {
  let url = URL(fileURLWithPath: path)
  // ProRAW: ImageIO's HDR decode can't be written with a gain map, so develop it with Core Image
  if path.lowercased().hasSuffix(".dng") {
    guard let raw = CIRAWFilter(imageURL: url) else { return nil }
    raw.extendedDynamicRangeAmount = 1
    guard var ci = raw.outputImage else { return nil }
    let scale = CGFloat(pixels) / max(ci.extent.width, ci.extent.height)
    ci = ci.transformed(by: CGAffineTransform(scaleX: scale, y: scale))
    return CIContext().createCGImage(ci, from: ci.extent.integral, format: .RGBAh,
                                     colorSpace: CGColorSpace(name: CGColorSpace.itur_2100_PQ)!)
  }
  guard let src = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
  let decode: [CFString: Any] = [
    kCGImageSourceDecodeRequest: kCGImageSourceDecodeToHDR,
    kCGImageSourceCreateThumbnailFromImageAlways: true,
    kCGImageSourceCreateThumbnailWithTransform: true,
    kCGImageSourceThumbnailMaxPixelSize: pixels,
  ]
  return CGImageSourceCreateThumbnailAtIndex(src, 0, decode as CFDictionary)
}

for (i, path) in args.dropFirst().enumerated() {
  print(path)
  convert(path, pixels: maxPixels, to: outDir.appendingPathComponent("\(start + i).jpg"))
  convert(path, pixels: thumbPixels, to: thumbDir.appendingPathComponent("\(start + i).jpg"))
}
