// Converts iPhone HEIC photos to web-sized JPEGs that keep the HDR gain map.
// Browsers on HDR screens show the HDR version; everything else shows the normal (SDR) image.
// GPS and other metadata are not copied. Orientation is applied.
//
// Usage: swift scripts/heic_to_hdr_jpg.swift <out-dir> <photo1.heic> <photo2.heic> ...
// Writes <out-dir>/1.jpg, 2.jpg, ... in the order given. Upload them to images/photographs/<album>/.
import Foundation
import ImageIO
import UniformTypeIdentifiers

let maxPixels = 2400
let quality = 0.75

let args = Array(CommandLine.arguments.dropFirst())
guard args.count >= 2 else {
  print("Usage: swift scripts/heic_to_hdr_jpg.swift <out-dir> <photo1.heic> [photo2.heic ...]")
  exit(1)
}
let outDir = URL(fileURLWithPath: args[0])
try FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)

for (i, path) in args.dropFirst().enumerated() {
  let outURL = outDir.appendingPathComponent("\(i + 1).jpg")
  guard let src = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil) else {
    print("ERROR: can't open \(path)"); exit(1)
  }
  // Decode as HDR and resize in one step
  let decode: [CFString: Any] = [
    kCGImageSourceDecodeRequest: kCGImageSourceDecodeToHDR,
    kCGImageSourceCreateThumbnailFromImageAlways: true,
    kCGImageSourceCreateThumbnailWithTransform: true,
    kCGImageSourceThumbnailMaxPixelSize: maxPixels,
  ]
  guard let img = CGImageSourceCreateThumbnailAtIndex(src, 0, decode as CFDictionary),
        let dest = CGImageDestinationCreateWithURL(outURL as CFURL, UTType.jpeg.identifier as CFString, 1, nil) else {
    print("ERROR: can't convert \(path)"); exit(1)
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
  print("\(path) -> \(outURL.lastPathComponent)  \(img.width)x\(img.height)  \(size / 1000) KB  HDR: \(hasGainMap ? "yes" : "NO")")
}
