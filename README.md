# SwiftUI Scroll Edge Effect

A lightweight SwiftUI package for fading scrollable content at its edges.

Use it with `ScrollView`, `List`, or any SwiftUI view that owns a scroll view.

## Requirements

- iOS 17.0+
- macOS 14.0+
- Swift 6.0+

## Installation

Add the package with Swift Package Manager:

```swift
dependencies: [
  .package(url: "https://github.com/FluidGroup/swiftui-scroll-edge-effect.git", from: "0.2.0")
]
```

Then add `ScrollEdgeEffect` to your target dependencies.

## Usage

Apply the modifier directly to the view that scrolls.

```swift
import ScrollEdgeEffect
import SwiftUI

struct ContentView: View {
  var body: some View {
    ScrollView {
      LazyVStack {
        ForEach(items) { item in
          ItemRow(item: item)
        }
      }
    }
    .scrollEdgeEffect()
  }
}
```

Choose the edges and the length of the fade when the defaults don't fit.

```swift
.scrollEdgeEffect(edges: .horizontal, length: 8)
```

### Layout

The modifier doesn't change the layout. The scroll view extends by `length` past each
selected edge, and only that extension fades, so content at rest stays aligned with the
views around it and is never covered by the fade.

Leave at least `length` of space next to a faded edge. At the edge of the screen, the fade
falls outside the visible area.

## License

MIT license.
