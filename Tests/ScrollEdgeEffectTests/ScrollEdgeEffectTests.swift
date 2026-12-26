import SwiftUI
import Testing
@testable import ScrollEdgeEffect

@MainActor
@Suite
struct ScrollEdgeMaskTests {

  @Test
  func fadesOnlyTheSelectedEdges() throws {
    let mask = try RenderedMask(edges: .top)

    #expect(mask.opacity(x: 50, y: 0) < 0.1)
    #expect(mask.opacity(x: 50, y: 50) == 1)
    #expect(mask.opacity(x: 50, y: 99) == 1)
    #expect(mask.opacity(x: 0, y: 50) == 1)
    #expect(mask.opacity(x: 99, y: 50) == 1)
  }

  @Test
  func keepsContentOpaqueBeyondTheFadeLength() throws {
    let mask = try RenderedMask(edges: .all)

    for (x, y) in [(50, 21), (50, 78), (21, 50), (78, 50)] {
      #expect(mask.opacity(x: x, y: y) == 1)
    }
  }

  @Test
  func fadesBothAxesAcrossTheCorners() throws {
    let mask = try RenderedMask(edges: .all)

    #expect(mask.opacity(x: 0, y: 10) < 0.1)
    #expect(mask.opacity(x: 10, y: 0) < 0.1)
    #expect(mask.opacity(x: 10, y: 10) < mask.opacity(x: 50, y: 10))
  }

  @Test(arguments: [
    (LayoutDirection.leftToRight, 0, 99),
    (LayoutDirection.rightToLeft, 99, 0),
  ])
  func leadingFadeFollowsLayoutDirection(
    layoutDirection: LayoutDirection,
    leadingX: Int,
    trailingX: Int
  ) throws {
    let mask = try RenderedMask(edges: .leading, layoutDirection: layoutDirection)

    #expect(mask.opacity(x: leadingX, y: 50) < 0.1)
    #expect(mask.opacity(x: trailingX, y: 50) == 1)
  }
}

/// A 100-point square mask with 20-point fades, rendered at one pixel per point.
@MainActor
private struct RenderedMask {

  private let pixels: [UInt8]

  init(edges: Edge.Set, layoutDirection: LayoutDirection = .leftToRight) throws {
    let renderer = ImageRenderer(
      content: ScrollEdgeMask(edges: edges, length: 20)
        .frame(width: 100, height: 100)
        .environment(\.layoutDirection, layoutDirection)
    )
    renderer.scale = 1
    let image = try #require(renderer.cgImage)

    var pixels = [UInt8](repeating: 0, count: 100 * 100 * 4)
    let context = try #require(
      CGContext(
        data: &pixels,
        width: 100,
        height: 100,
        bitsPerComponent: 8,
        bytesPerRow: 400,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
      )
    )
    context.draw(image, in: CGRect(x: 0, y: 0, width: 100, height: 100))
    self.pixels = pixels
  }

  func opacity(x: Int, y: Int) -> Double {
    Double(pixels[(y * 100 + x) * 4 + 3]) / 255
  }
}
