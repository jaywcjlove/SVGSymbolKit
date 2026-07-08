SVGSymbolKit
===

[![Buy me a coffee](https://img.shields.io/badge/Buy_Me_a_Coffee-ffdd00?logo=buy-me-a-coffee&logoColor=black)](https://jaywcjlove.github.io/#/sponsor)
[![Follow On X](https://img.shields.io/badge/Follow%20on%20X-333333?logo=x&logoColor=white)](https://x.com/jaywcjlove)
[![English](https://img.shields.io/badge/Language-English-blue.svg)](README.md)

SVGSymbolKit 是一个 Swift Package，用于在 iOS 和 macOS 上解析、渲染，并将 SVG 图标转换为类似 SF Symbols 风格的矢量资源。

## 特性

- **SVG 解析器**：将 SVG XML 解析为结构化文档模型
- **SVG 渲染器**：渲染为 `CGPath`、平台图像和 SwiftUI 视图
- **SF Symbol 转换器**：将 SVG 图标归一化到适合模板输出的 100×100 网格
- **导出器**：导出 PNG、PDF、符号友好的 SVG，以及 Xcode `.symbolset` 资源包

## 系统要求

- iOS 15+
- macOS 12+
- Swift 5.9+

## 安装

在 `Package.swift` 中添加 SVGSymbolKit：

```swift
dependencies: [
	.package(path: "../SVGSymbolKit")
]
```

发布后也可以通过 Git URL 引入：

```swift
dependencies: [
	.package(url: "https://github.com/jaywcjlove/SVGSymbolKit.git", from: "0.1.0")
]
```

然后将 `SVGSymbolKit` 添加到目标依赖：

```swift
.target(
	name: "YourApp",
	dependencies: ["SVGSymbolKit"]
)
```

## 快速开始

### 解析 SVG

```swift
import SVGSymbolKit

let svg = """
<svg viewBox="0 0 24 24">
  <path d="M12 2 L22 12 L12 22 L2 12 Z" fill="black"/>
</svg>
"""

let document = try SVGSymbolKit.parse(svg)
```

### 渲染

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

### 转换为 SF Symbol 风格

```swift
let asset = SVGSymbolKit.convertToSFSymbol(document)
let symbolPath = asset.path

// 导出为适合模板使用的 SVG
let symbolSVG = SVGExporter.exportSymbolSVG(asset: asset, name: "my-icon")
```

### 导出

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

// 导出 Xcode Asset Catalog symbolset
let symbolsetURL = try SVGSymbolKit.exportSymbolset(
	document,
	name: "my-icon",
	to: outputDirectory
)
```

### SwiftUI 符号视图

```swift
let asset = SVGSymbolKit.convertToSFSymbol(document)

SVGSymbolImage(asset: asset)
	.frame(width: 44, height: 44)
```

## 项目结构

```
SVGSymbolKit/
├── Package.swift
├── README.md
├── README.zh.md
├── Sources/SVGSymbolKit/
│   ├── SVGSymbolKit.swift          # 对外 API 入口
│   ├── Model/                      # 文档、元素、属性模型
│   ├── Parser/                     # XML 与路径解析
│   ├── Renderer/                   # CGPath 与平台渲染
│   │   └── SwiftUI/                # SwiftUI SVGImage 视图
│   ├── Converter/                  # SF Symbol 转换
│   └── Exporter/                   # PNG / PDF / SVG / symbolset 导出
└── Tests/SVGSymbolKitTests/
```

## 支持的 SVG 子集（v0.3）

| 功能 | 支持情况 |
|------|----------|
| `path`, `rect`, `circle`, `ellipse`, `line`, `polyline`, `polygon` | ✅ |
| `g`（分组）, `defs`, `use` | ✅ |
| `linearGradient`, `radialGradient`, `stop` | ✅ |
| `fill` / `stroke` 使用 `url(#id)` 渐变引用 | ✅ |
| 路径命令（含 `S/s`, `T/t` 平滑曲线） | ✅ |
| `transform`（matrix、translate、scale、rotate、skew） | ✅ |
| `viewBox`, `width`, `height` | ✅ |
| `fill`, `stroke`, `stroke-width`, opacity | ✅ |
| `stroke-linecap`, `stroke-linejoin`, `stroke-miterlimit` | ✅ |
| `stroke-dasharray`, `stroke-dashoffset` | ✅ |
| Xcode `.symbolset` 导出 | ✅ |
| 文本、CSS | ❌（计划中） |

## API 概览

| 类型 | 用途 |
|------|------|
| `SVGParser` | 从 `String`、`Data` 或 `URL` 解析 SVG |
| `SVGDocument` | 解析后的根文档模型 |
| `SVGRenderer` | 将文档渲染为 `CGPath` / `PlatformImage` |
| `SVGImage` | SwiftUI 视图 |
| `SFSymbolConverter` | 转换为归一化的符号资源 |
| `SFSymbolAsset` | 转换后的路径和元数据 |
| `SVGExporter` | 导出 PNG、PDF、符号 SVG |
| `SymbolsetExporter` | 导出 Xcode `.symbolset` 资源包 |
| `SVGSymbolImage` | 用于转换后符号的 SwiftUI 视图 |
| `SVGDocument.resolved()` | 展开 `<use>` 引用 |
| `SVGStrokeStyle` | 渲染使用的描边样式 |
| `document.gradients` | 按 id 存储的渐变定义 |

## 开发

```bash
swift build
swift test
```

## 许可证

MIT
