import Foundation

/// Controls how SVG content is scaled into a target viewport.
public enum SVGRenderFitting: Sendable {
    /// Fit using the SVG view box or declared width/height.
    case viewBox
    /// Fit using the union of rendered artwork bounds.
    case artwork
}

/// Controls aspect ratio behavior when mapping SVG bounds into a target size.
public enum SVGScaleMode: Sendable {
    /// Preserve aspect ratio and fit entirely within the target size.
    case aspectFit
    /// Preserve aspect ratio and fill the target size, clipping overflow.
    case aspectFill
    /// Stretch independently on each axis to fill the target size exactly.
    case stretch
}