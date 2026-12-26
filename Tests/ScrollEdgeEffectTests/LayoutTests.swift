import ScrollEdgeEffect
import SwiftUI
import Testing

/// Checks that `scrollEdgeEffect` leaves every frame where it is without the modifier.
@MainActor
@Suite
struct LayoutTests {

  @Test(arguments: Arrangement.allCases, ScrollPosition.allCases)
  func modifierKeepsTheLayout(arrangement: Arrangement, position: ScrollPosition) throws {
    let edges = arrangement.edges
    let original = try Layout(of: arrangement, position: position, fadedEdges: [])
    let fadeCombinations = [Edge.Set.top, .bottom, .leading, .trailing, edges]

    for fadedEdges in fadeCombinations where edges.contains(fadedEdges) {
      let faded = try Layout(of: arrangement, position: position, fadedEdges: fadedEdges)
      #expect(faded == original, "edges: \(fadedEdges)")
    }
  }
}

enum ScrollPosition: CaseIterable {
  case start
  case end
}

enum Arrangement: CaseIterable {
  case vertical
  case horizontal
  case bothAxes
  case contentMargins
  case safeAreaInset
  case list
  case navigationBar

  var edges: Edge.Set {
    switch self {
    case .horizontal: .horizontal
    case .bothAxes: .all
    default: .vertical
    }
  }
}

/// The global frames that a caller can see move.
private struct Layout: Equatable {

  let scrollView: CGRect
  let content: CGRect
  let nextView: CGRect

  @MainActor
  init(of arrangement: Arrangement, position: ScrollPosition, fadedEdges: Edge.Set) throws {
    var frames: [Part: CGRect] = [:]

    host(
      ArrangementView(
        arrangement: arrangement,
        position: position,
        fadedEdges: fadedEdges,
        onLayout: { part, frame in frames[part] = frame }
      ),
      scrolledTo: position
    )

    scrollView = try #require(frames[.scrollView])
    content = try #require(frames[.content])
    nextView = try #require(frames[.nextView])
  }
}

private enum Part {
  case scrollView
  case content
  case nextView
}

private struct ArrangementView: View {

  let arrangement: Arrangement
  let position: ScrollPosition
  let fadedEdges: Edge.Set
  let onLayout: (Part, CGRect) -> Void

  var body: some View {
    switch arrangement {
    case .vertical:
      stack { scrollView(.vertical) }
    case .horizontal:
      stack { scrollView(.horizontal) }
    case .bothAxes:
      stack { scrollView([.horizontal, .vertical]) }
    case .contentMargins:
      stack { scrollView(.vertical).contentMargins(.vertical, 30, for: .scrollContent) }
    case .safeAreaInset:
      stack {
        scrollView(.vertical)
          .safeAreaInset(edge: .top) { Color.clear.frame(height: 30) }
          .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 30) }
      }
    case .list:
      stack { list }
    case .navigationBar:
      NavigationStack {
        stack { scrollView(.vertical) }
          .navigationTitle("Title")
      }
    }
  }

  private func stack(@ViewBuilder scrollView: () -> some View) -> some View {
    VStack(spacing: 0) {
      scrollView()
        .scrollEdgeEffect(edges: fadedEdges, length: 20)
        .onFrameChange { onLayout(.scrollView, $0) }
      Color.clear
        .frame(height: 50)
        .onFrameChange { onLayout(.nextView, $0) }
    }
  }

  private func scrollView(_ axes: Axis.Set) -> some View {
    ScrollView(axes) {
      Color.clear
        .frame(
          width: axes.contains(.horizontal) ? 1000 : nil,
          height: axes.contains(.vertical) ? 1000 : 40
        )
        .onFrameChange { onLayout(.content, $0) }
    }
  }

  private var list: some View {
    List(0..<60, id: \.self) { index in
      Text("Row \(index)")
        .onFrameChange { frame in
          if index == (position == .start ? 0 : 59) {
            onLayout(.content, frame)
          }
        }
    }
  }
}

extension View {
  fileprivate func onFrameChange(_ action: @escaping (CGRect) -> Void) -> some View {
    onGeometryChange(for: CGRect.self) { proxy in
      proxy.frame(in: .global)
    } action: { frame in
      action(frame)
    }
  }
}

/// Lays the view out in a window and moves its scroll view to the position.
@MainActor
private func host(_ view: some View, scrolledTo position: ScrollPosition) {
  let frame = CGRect(x: 0, y: 0, width: 300, height: 500)
  #if canImport(UIKit)
  let window = UIWindow(frame: frame)
  window.rootViewController = UIHostingController(rootView: view)
  window.isHidden = false
  settle()
  if position == .end {
    firstDescendant(UIScrollView.self, of: window)?.scrollToEnd()
    settle()
  }
  #else
  let window = NSWindow(contentRect: frame, styleMask: [.titled], backing: .buffered, defer: false)
  window.isReleasedWhenClosed = false
  let hostingView = NSHostingView(rootView: view)
  window.contentView = hostingView
  settle()
  if position == .end {
    firstDescendant(NSScrollView.self, of: hostingView)?.scrollToEnd()
    settle()
  }
  #endif
}

@MainActor
private func settle() {
  RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05))
}

#if canImport(UIKit)
private typealias PlatformView = UIView

extension UIScrollView {
  fileprivate func scrollToEnd() {
    contentOffset = CGPoint(
      x: max(contentSize.width + adjustedContentInset.right - bounds.width, -adjustedContentInset.left),
      y: max(contentSize.height + adjustedContentInset.bottom - bounds.height, -adjustedContentInset.top)
    )
  }
}
#else
private typealias PlatformView = NSView

extension NSScrollView {
  fileprivate func scrollToEnd() {
    var bounds = contentView.bounds
    bounds.origin = CGPoint(x: CGFloat(100_000), y: 100_000)
    contentView.scroll(to: contentView.constrainBoundsRect(bounds).origin)
    reflectScrolledClipView(contentView)
  }
}
#endif

@MainActor
private func firstDescendant<Target: PlatformView>(
  _ type: Target.Type,
  of view: PlatformView
) -> Target? {
  if let view = view as? Target {
    return view
  }
  for subview in view.subviews {
    if let match = firstDescendant(type, of: subview) {
      return match
    }
  }
  return nil
}
