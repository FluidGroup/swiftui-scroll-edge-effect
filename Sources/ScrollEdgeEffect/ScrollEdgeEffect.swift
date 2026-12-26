import GaussianLinearGradient
import SwiftUI

extension View {

  /// Fades scrollable content out at the selected edges.
  ///
  /// Apply this modifier directly to a `ScrollView`, `List`, or another view that owns a
  /// scroll view. The scroll view extends by `length` past each selected edge, and only
  /// that extension fades. The layout stays the same as without the modifier, and
  /// content is fully visible at rest.
  ///
  /// - Parameters:
  ///   - edges: The edges to fade.
  ///   - length: The length of each fade, drawn outside the view's layout bounds.
  public func scrollEdgeEffect(
    edges: Edge.Set = [.top, .bottom],
    length: CGFloat = 4
  ) -> some View {
    safeAreaPadding(edges, length)
      .mask {
        ScrollEdgeMask(edges: edges, length: length)
      }
      .padding(edges, -length)
  }
}

/// A mask that is opaque inside and ramps to transparent at the selected edges.
struct ScrollEdgeMask: View {

  let edges: Edge.Set
  let length: CGFloat

  @Environment(\.layoutDirection) private var layoutDirection

  var body: some View {
    let isRightToLeft = layoutDirection == .rightToLeft
    let left: Edge.Set = isRightToLeft ? .trailing : .leading
    let right: Edge.Set = isRightToLeft ? .leading : .trailing

    VStack(spacing: 0) {
      if edges.contains(.top) {
        ramp(from: .top, to: .bottom)
          .frame(height: length)
      }

      Color.black

      if edges.contains(.bottom) {
        ramp(from: .bottom, to: .top)
          .frame(height: length)
      }
    }
    .mask {
      HStack(spacing: 0) {
        if edges.contains(left) {
          ramp(from: .leading, to: .trailing)
            .frame(width: length)
        }

        Color.black

        if edges.contains(right) {
          ramp(from: .trailing, to: .leading)
            .frame(width: length)
        }
      }
      // Gradients don't mirror on iOS 17, so the edges are resolved to left and right above.
      .environment(\.layoutDirection, .leftToRight)
    }
  }

  private func ramp(from edge: UnitPoint, to interior: UnitPoint) -> GaussianLinearGradient {
    GaussianLinearGradient(
      startColor: .clear,
      endColor: .black,
      startPoint: edge,
      endPoint: interior
    )
  }
}
