import SwiftUI

#if DEBUG
#Preview("Music Queue") {
  MusicQueuePreview()
}

#Preview("List") {
  List(0..<80, id: \.self) { index in
    Text("List Item \(index)")
  }
  .scrollEdgeEffect()
}

private struct Album: Identifiable {
  let id: Int
  let artist: String
  let tracks: [String]
  let ground: Color
  let ink: Color
  let accent: Color
}

private struct Track: Identifiable, Hashable {
  let id: String
  let title: String
  let albumID: Int
}

private func rgb(_ hex: UInt32) -> Color {
  Color(
    red: Double(hex >> 16 & 0xFF) / 255,
    green: Double(hex >> 8 & 0xFF) / 255,
    blue: Double(hex & 0xFF) / 255
  )
}

private let albums: [Album] = [
  .init(id: 0, artist: "Mira Oduya", tracks: ["Low Tide", "Paper Boats", "Salt"], ground: rgb(0xE8492E), ink: rgb(0xF6E7D0), accent: rgb(0x1D1B1A)),
  .init(id: 1, artist: "Kite Season", tracks: ["Northbound", "Two Windows", "Field Notes"], ground: rgb(0x1F3FA8), ink: rgb(0xF2C230), accent: rgb(0xF1EDE4)),
  .init(id: 2, artist: "Haru Lind", tracks: ["Glasshouse", "Slow Bloom", "Rain Room"], ground: rgb(0xEFE6D5), ink: rgb(0x1E5B45), accent: rgb(0xEB6A3A)),
  .init(id: 3, artist: "Second Harbor", tracks: ["Night Ferry", "Signal", "Undertow"], ground: rgb(0x2F5D50), ink: rgb(0xEDEAE2), accent: rgb(0xE5484D)),
  .init(id: 4, artist: "Ona Reyes", tracks: ["Citrus", "Afternoon", "Long Shadow"], ground: rgb(0xF4B62C), ink: rgb(0x23201C), accent: rgb(0xE2512F)),
  .init(id: 5, artist: "The Cartographers", tracks: ["Contour", "Meridian", "Scale"], ground: rgb(0x9CC4C0), ink: rgb(0x173B45), accent: rgb(0xF4EBDD)),
  .init(id: 6, artist: "Vesper Lane", tracks: ["Velvet Hour", "Exit Music", "Half Light"], ground: rgb(0x5B2A6E), ink: rgb(0xF0A6B8), accent: rgb(0xF7E9D7)),
  .init(id: 7, artist: "Toma Brandt", tracks: ["Steps", "Concrete", "Open Plan"], ground: rgb(0xD9D5CC), ink: rgb(0x2A2A2A), accent: rgb(0x2F6BDE)),
]

private let queue: [Track] = (0..<3).flatMap { index in
  albums.map { Track(id: "\($0.id)-\(index)", title: $0.tracks[index], albumID: $0.id) }
}

/// Flat geometric cover art, drawn so the preview needs no image assets.
private struct Cover: View {
  let album: Album

  var body: some View {
    Canvas { context, size in
      let s = size.width
      func fill(_ path: Path, _ color: Color) { context.fill(path, with: .color(color)) }
      func circle(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: (x - r) * s, y: (y - r) * s, width: r * 2 * s, height: r * 2 * s))
      }
      func rect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> Path {
        Path(CGRect(x: x * s, y: y * s, width: w * s, height: h * s))
      }
      func pie(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, from: Double, to: Double) -> Path {
        Path { p in
          let c = CGPoint(x: x * s, y: y * s)
          p.move(to: c)
          p.addArc(center: c, radius: r * s, startAngle: .degrees(from), endAngle: .degrees(to), clockwise: false)
        }
      }

      fill(rect(0, 0, 1, 1), album.ground)
      switch album.id {
      case 0:
        fill(circle(0.5, 0.46, 0.3), album.ink)
        for i in 0..<5 { fill(rect(0, 0.5 + CGFloat(i) * 0.1, 1, 0.035 + CGFloat(i) * 0.012), album.accent) }
      case 1:
        for i in 0..<4 { fill(pie(0, 1, 0.95 - CGFloat(i) * 0.22, from: 270, to: 360), i.isMultiple(of: 2) ? album.ink : album.ground) }
        fill(circle(0.8, 0.2, 0.09), album.accent)
      case 2:
        for (x, y, a) in [(0.5, 0.5, 180.0), (0.5, 0.5, 0.0)] { fill(pie(x, y, 0.42, from: a, to: a + 90), album.ink) }
        fill(circle(0.71, 0.29, 0.16), album.accent)
        fill(circle(0.29, 0.71, 0.16), album.accent)
      case 3:
        for i in 0..<9 { fill(rect(0.1 + CGFloat(i) * 0.09, 0.5 - [0.1, 0.2, 0.34, 0.26, 0.4, 0.18, 0.3, 0.14, 0.08][i], 0.045, [0.2, 0.4, 0.68, 0.52, 0.8, 0.36, 0.6, 0.28, 0.16][i]), i == 4 ? album.accent : album.ink) }
      case 4:
        fill(pie(0.5, 0.5, 0.38, from: 180, to: 360), album.accent)
        fill(pie(0.5, 0.54, 0.38, from: 0, to: 180), album.ink)
      case 5:
        for i in 0..<6 { fill(circle(0.42 + CGFloat(i) * 0.02, 0.56 - CGFloat(i) * 0.02, 0.48 - CGFloat(i) * 0.08), i.isMultiple(of: 2) ? album.ink : album.accent) }
      case 6:
        fill(circle(0.38, 0.5, 0.28), album.ink)
        fill(circle(0.5, 0.5, 0.28), album.ground)
        fill(circle(0.66, 0.5, 0.2), album.accent)
      default:
        for i in 0..<5 { fill(rect(CGFloat(i) * 0.2, 0.8 - CGFloat(i) * 0.16, 0.2, 1), i == 3 ? album.accent : album.ink) }
      }
    }
    .aspectRatio(1, contentMode: .fit)
    .accessibilityHidden(true)
  }
}

private struct MusicQueuePreview: View {
  @State private var length = 4.0
  @State private var current = queue[0].id
  @State private var starred: Set<String> = [queue[1].id]
  @State private var isTuning = false

  var body: some View {
    NavigationStack {
      ScrollViewReader { proxy in
        VStack(spacing: 24) {
          covers(proxy)
          tracks
        }
      }
      .padding(.horizontal, 16)
      .padding(.top, 8)
      .background(rgb(0x1B1718), ignoresSafeAreaEdges: .all)
      .navigationTitle("Up Next")
      .toolbar {
        Button("Adjust Fade", systemImage: "slider.horizontal.3") { isTuning.toggle() }
      }
    }
    .foregroundStyle(.white)
    .tint(.white)
    .preferredColorScheme(.dark)
    .sheet(isPresented: $isTuning) {
      FadeControls(length: $length)
        .presentationDetents([.height(104)])
        .presentationBackgroundInteraction(.enabled)
        .presentationDragIndicator(.visible)
    }
  }

  private func covers(_ proxy: ScrollViewProxy) -> some View {
    ScrollView(.horizontal, showsIndicators: false) {
      HStack(spacing: 12) {
        ForEach(albums) { album in
          Button {
            withAnimation(.smooth) { proxy.scrollTo(queue.first { $0.albumID == album.id }?.id, anchor: .top) }
          } label: {
            Cover(album: album)
              .frame(width: 216)
              .clipShape(.rect(cornerRadius: 12))
          }
          .buttonStyle(.plain)
          .accessibilityLabel(album.artist)
        }
      }
    }
    .frame(height: 216)
    .scrollEdgeEffect(edges: .horizontal, length: length)
  }

  private var tracks: some View {
    ScrollView(showsIndicators: false) {
      LazyVStack(spacing: 0) {
        ForEach(queue) { track in
          row(track, album: albums[track.albumID])
            .id(track.id)
        }
      }
    }
    .scrollEdgeEffect(length: length)
  }

  private func row(_ track: Track, album: Album) -> some View {
    HStack(spacing: 12) {
      Button { current = track.id } label: {
        HStack(spacing: 12) {
          Cover(album: album)
            .frame(width: 56)
            .clipShape(.rect(cornerRadius: 6))
            .overlay {
              if current == track.id {
                RoundedRectangle(cornerRadius: 6).fill(.black.opacity(0.55))
                Image(systemName: "waveform")
                  .font(.title3)
                  .symbolEffect(.variableColor.iterative)
              }
            }
          VStack(alignment: .leading, spacing: 2) {
            Text(track.title)
              .font(.body.weight(.semibold))
            Text(album.artist)
              .font(.subheadline)
              .foregroundStyle(.secondary)
          }
          Spacer(minLength: 0)
        }
        .contentShape(.rect)
      }
      .buttonStyle(.plain)
      .accessibilityAddTraits(current == track.id ? .isSelected : [])

      Button("Favorite", systemImage: starred.contains(track.id) ? "star.fill" : "star") {
        starred.formSymmetricDifference([track.id])
      }
      .labelStyle(.iconOnly)
      .font(.title3)
      .foregroundStyle(starred.contains(track.id) ? .primary : .secondary)
      .frame(width: 44, height: 44, alignment: .trailing)
      .contentShape(.rect)
    }
    .padding(.vertical, 6)
  }
}

private struct FadeControls: View {
  @Binding var length: Double

  var body: some View {
    Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 16) {
      GridRow {
        Text("Length")
        Picker("Length", selection: $length) {
          ForEach([2.0, 4, 8, 16, 40], id: \.self) { Text("\(Int($0))pt").tag($0) }
        }
      }
    }
    .pickerStyle(.segmented)
    .padding(.horizontal, 20)
  }
}
#endif
