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
  addStandardGainMapMetadata(outURL)

  let out = CGImageSourceCreateWithURL(outURL as CFURL, nil)!
  let hasGainMap = CGImageSourceCopyAuxiliaryDataInfoAtIndex(out, 0, kCGImageAuxiliaryDataTypeISOGainMap) != nil
  let size = (try? FileManager.default.attributesOfItem(atPath: outURL.path)[.size] as? Int) ?? 0
  print("  -> \(outURL.path)  \(img.width)x\(img.height)  \(size / 1000) KB  HDR: \(hasGainMap ? "yes" : "NO")")
}

// macOS describes the gain map in Apple's own way, which only Safari reads. Chrome and Edge need
// Adobe's standard gain map XMP (hdrgm): a version marker on the main image (plus Google's Ultra HDR
// container list) and the standard keys on the gain map image. Pixels are untouched.
func addStandardGainMapMetadata(_ url: URL) {
  var d = [UInt8](try! Data(contentsOf: url))
  func u16(_ i: Int) -> Int { Int(d[i]) << 8 | Int(d[i + 1]) }
  func ascii(_ s: String) -> [UInt8] { Array(s.utf8) }
  func find(_ needle: [UInt8], from: Int) -> Int? {
    guard d.count >= needle.count else { return nil }
    for i in from...(d.count - needle.count) where Array(d[i..<i + needle.count]) == needle { return i }
    return nil
  }
  func xmpSegment(_ xml: String) -> [UInt8] {
    let body = ascii("http://ns.adobe.com/xap/1.0/") + [0] + ascii(xml)
    return [0xFF, 0xE1, UInt8((body.count + 2) >> 8), UInt8((body.count + 2) & 0xFF)] + body
  }

  // MPF (in the main image's APP2) records where the gain map image starts and its size
  guard let mpfID = find(ascii("MPF") + [0], from: 2) else { print("  (no gain map to describe)"); return }
  let tiff = mpfID + 4  // MPF offsets count from here
  let big = d[tiff] == 0x4D
  func u32(_ i: Int) -> Int { big ? Int(d[i]) << 24 | Int(d[i+1]) << 16 | Int(d[i+2]) << 8 | Int(d[i+3])
                                  : Int(d[i+3]) << 24 | Int(d[i+2]) << 16 | Int(d[i+1]) << 8 | Int(d[i]) }
  func m16(_ i: Int) -> Int { big ? u16(i) : Int(d[i + 1]) << 8 | Int(d[i]) }
  func put32(_ i: Int, _ v: Int) {
    let b = [UInt8(v >> 24 & 0xFF), UInt8(v >> 16 & 0xFF), UInt8(v >> 8 & 0xFF), UInt8(v & 0xFF)]
    for k in 0..<4 { d[i + k] = big ? b[k] : b[3 - k] }
  }
  let ifd = tiff + u32(tiff + 4)
  var entries = 0
  for t in 0..<m16(ifd) {
    let tag = ifd + 2 + t * 12
    if m16(tag) == 0xB002 { entries = tiff + u32(tag + 8) }
  }
  guard entries > 0 else { print("  ERROR: MPF has no image list"); exit(1) }
  let gainSizeAt = entries + 16 + 4, gainOffsetAt = entries + 16 + 8
  let gainStart = tiff + u32(gainOffsetAt)

  // Read Apple's values from the gain map's XMP, then swap that XMP for the standard keys
  guard let oldXMP = find(ascii("http://ns.adobe.com/xap/1.0/") + [0], from: gainStart) else {
    print("  ERROR: gain map has no XMP"); exit(1)
  }
  let segStart = oldXMP - 4, segEnd = oldXMP - 2 + u16(oldXMP - 2)
  let apple = String(decoding: d[oldXMP + 29..<segEnd], as: UTF8.self)
  func value(_ key: String) -> String {
    guard let r = apple.range(of: "<HDRToneMap:\(key)>"),
          let e = apple.range(of: "</HDRToneMap:\(key)>", range: r.upperBound..<apple.endIndex) else {
      print("  ERROR: gain map XMP has no \(key)"); exit(1)
    }
    return String(apple[r.upperBound..<e.lowerBound])
  }
  let gainXMP = xmpSegment("""
    <x:xmpmeta xmlns:x="adobe:ns:meta/"><rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#">\
    <rdf:Description rdf:about="" xmlns:hdrgm="http://ns.adobe.com/hdr-gain-map/1.0/" \
    xmlns:apdi="http://ns.apple.com/pixeldatainfo/1.0/" hdrgm:Version="1.0" \
    hdrgm:GainMapMin="\(value("GainMapMin"))" hdrgm:GainMapMax="\(value("GainMapMax"))" \
    hdrgm:Gamma="\(value("Gamma"))" hdrgm:OffsetSDR="\(value("OffsetSDR"))" \
    hdrgm:OffsetHDR="\(value("OffsetHDR"))" hdrgm:HDRCapacityMin="\(value("BaseHeadroom"))" \
    hdrgm:HDRCapacityMax="\(value("AlternateHeadroom"))" \
    hdrgm:BaseRenditionIsHDR="\(value("BaseRenditionIsHDR") == "1" ? "True" : "False")" \
    apdi:AuxiliaryImageType="urn:com:apple:photo:2020:aux:hdrgainmap"/></rdf:RDF></x:xmpmeta>
    """)
  d.replaceSubrange(segStart..<segEnd, with: gainXMP)
  let gainSize = u32(gainSizeAt) + gainXMP.count - (segEnd - segStart)
  put32(gainSizeAt, gainSize)

  // Main image: insert the version marker just before the MPF segment, so MPF's
  // offsets (relative to itself) still point at the gain map
  let mainXMP = xmpSegment("""
    <x:xmpmeta xmlns:x="adobe:ns:meta/"><rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#">\
    <rdf:Description rdf:about="" xmlns:hdrgm="http://ns.adobe.com/hdr-gain-map/1.0/" \
    xmlns:Container="http://ns.google.com/photos/1.0/container/" \
    xmlns:Item="http://ns.google.com/photos/1.0/container/item/" hdrgm:Version="1.0">\
    <Container:Directory><rdf:Seq>\
    <rdf:li rdf:parseType="Resource"><Container:Item Item:Semantic="Primary" Item:Mime="image/jpeg"/></rdf:li>\
    <rdf:li rdf:parseType="Resource"><Container:Item Item:Semantic="GainMap" Item:Mime="image/jpeg" \
    Item:Length="\(gainSize)"/></rdf:li>\
    </rdf:Seq></Container:Directory></rdf:Description></rdf:RDF></x:xmpmeta>
    """)
  d.insert(contentsOf: mainXMP, at: mpfID - 4)
  try! Data(d).write(to: url)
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
