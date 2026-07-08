SVGSymbolKit
===

[![Buy me a coffee](https://img.shields.io/badge/Buy_Me_a_Coffee-ffdd00?logo=buy-me-a-coffee&logoColor=black)](https://jaywcjlove.github.io/#/sponsor)
[![Follow On X](https://img.shields.io/badge/Follow%20on%20X-333333?logo=x&logoColor=white)](https://x.com/jaywcjlove)
[![中文](https://jaywcjlove.github.io/sb/lang/chinese.svg)](README.zh.md)

SVGSymbolKit is a Swift Package for parsing, rendering, and converting SVG icons into SF Symbols–style vector assets on iOS and macOS.

## Features

- **SVG Parser** — Parse SVG XML into a structured document model
- **SVG Renderer** — Render to `CGPath`, platform images, and SwiftUI views
- **SF Symbol Converter** — Normalize SVG icons to a 100×100 template-friendly grid
- **Exporter** — Export PNG, PDF, symbol-ready SVG, and Xcode `.symbolset` bundles

## Requirements

- iOS 15+
- macOS 12+
- Swift 5.9+

## Installation

Add SVGSymbolKit to your `Package.swift`:

```swift
dependencies: [
    .package(path: "../SVGSymbolKit")
]
```

Or via Git URL once published:

```swift
dependencies: [
    .package(url: "https://github.com/jaywcjlove/SVGSymbolKit.git", from: "0.1.0")
]
```

Then add `SVGSymbolKit` to your target dependencies:

```swift
.target(
    name: "YourApp",
    dependencies: ["SVGSymbolKit"]
)
```

## Quick Start

### Parse SVG

```swift
import SVGSymbolKit

let svg = """
<svg viewBox="0 0 24 24">
  <path d="M12 2 L22 12 L12 22 L2 12 Z" fill="black"/>
</svg>
"""

let document = try SVGSymbolKit.parse(svg)
```

### Render

```swift
let renderer = SVGRenderer(document: document)
let path = renderer.cgPath
let image = renderer.render(size: CGSize(width: 128, height: 128))
```

### SwiftUI

```swift
import SwiftUI
import SVGSymbolKit

struct ContentView: View {
    var body: some View {
        try? SVGImage(svgString: svg, size: CGSize(width: 44, height: 44))
    }
}
```

### Convert to SF Symbol Style

```swift
let asset = SVGSymbolKit.convertToSFSymbol(document)
let symbolPath = asset.path

// Export as template-friendly SVG
let symbolSVG = SVGExporter.exportSymbolSVG(asset: asset, name: "my-icon")
```

### Export

```swift
try SVGExporter.exportPNG(
    document: document,
    size: CGSize(width: 256, height: 256),
    to: outputURL
)

try SVGExporter.exportPDF(
    document: document,
    size: CGSize(width: 256, height: 256),
    to: pdfURL
)

try SVGExporter.exportSymbolPDF(asset: asset, to: symbolPDFURL)

// Export Xcode Asset Catalog symbolset
let symbolsetURL = try SVGSymbolKit.exportSymbolset(
    document,
    name: "my-icon",
    to: outputDirectory
)
```

### SwiftUI Symbol View

```swift
let asset = SVGSymbolKit.convertToSFSymbol(document)

SVGSymbolImage(asset: asset)
    .frame(width: 44, height: 44)
```

## Project Structure

```
SVGSymbolKit/
├── Package.swift
├── README.md
├── Sources/SVGSymbolKit/
│   ├── SVGSymbolKit.swift          # Public API facade
│   ├── Model/                      # Document, elements, attributes
│   ├── Parser/                     # XML & path parsing
│   ├── Renderer/                   # CGPath & platform rendering
│   │   └── SwiftUI/                # SwiftUI SVGImage view
│   ├── Converter/                  # SF Symbol conversion
│   └── Exporter/                   # PNG / PDF / SVG / symbolset export
└── Tests/SVGSymbolKitTests/
```

## Supported SVG Subset (v0.3)

| Feature | Support |
|---------|---------|
| `path`, `rect`, `circle`, `ellipse`, `line`, `polyline`, `polygon` | ✅ |
| `g` (group), `defs`, `use` | ✅ |
| `linearGradient`, `radialGradient`, `stop` | ✅ |
| `fill` / `stroke` with `url(#id)` gradient references | ✅ |
| Path commands incl. `S/s`, `T/t` smooth curves | ✅ |
| `transform` (matrix, translate, scale, rotate, skew) | ✅ |
| `viewBox`, `width`, `height` | ✅ |
| `fill`, `stroke`, `stroke-width`, opacity | ✅ |
| `stroke-linecap`, `stroke-linejoin`, `stroke-miterlimit` | ✅ |
| `stroke-dasharray`, `stroke-dashoffset` | ✅ |
| Xcode `.symbolset` export | ✅ |
| Text, CSS | ❌ (planned) |

## API Overview

| Type | Purpose |
|------|---------|
| `SVGParser` | Parse SVG from `String`, `Data`, or `URL` |
| `SVGDocument` | Root parsed model |
| `SVGRenderer` | Render document to `CGPath` / `PlatformImage` |
| `SVGImage` | SwiftUI view |
| `SFSymbolConverter` | Convert to normalized symbol asset |
| `SFSymbolAsset` | Converted path + metadata |
| `SVGExporter` | Export PNG, PDF, symbol SVG |
| `SymbolsetExporter` | Export Xcode `.symbolset` bundles |
| `SVGSymbolImage` | SwiftUI view for converted symbols |
| `SVGDocument.resolved()` | Expand `<use>` references |
| `SVGStrokeStyle` | Resolved stroke styling for rendering |
| `document.gradients` | Parsed gradient definitions by id |

## Development

```bash
swift build
swift test
```

## License

MIT