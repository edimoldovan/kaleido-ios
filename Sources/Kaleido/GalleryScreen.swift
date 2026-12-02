import SwiftUI

// MARK: - Data

private struct Piece: Identifiable, Hashable {
    let id: Int
    let name: String
    let subtitle: String
    let symbol: String
    let hueA: Double
    let hueB: Double
    let year: Int
    let medium: String

    var colorA: Color { Color(hue: hueA, saturation: 0.78, brightness: 0.98) }
    var colorB: Color { Color(hue: hueB, saturation: 0.88, brightness: 0.62) }

    var gradient: LinearGradient {
        LinearGradient(colors: [colorA, colorB], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

private enum Catalog {
    static let featured: [Piece] = [
        Piece(id: 1, name: "Aurora", subtitle: "Light over the fjord", symbol: "sparkles", hueA: 0.45, hueB: 0.62, year: 2024, medium: "Light"),
        Piece(id: 2, name: "Ember", subtitle: "The last of the fire", symbol: "flame.fill", hueA: 0.07, hueB: 0.98, year: 2023, medium: "Heat"),
        Piece(id: 3, name: "Tidal", subtitle: "Pull of the moon", symbol: "moon.stars.fill", hueA: 0.58, hueB: 0.72, year: 2025, medium: "Water"),
        Piece(id: 4, name: "Canopy", subtitle: "Green on green", symbol: "leaf.fill", hueA: 0.30, hueB: 0.45, year: 2022, medium: "Growth"),
        Piece(id: 5, name: "Voltage", subtitle: "A sudden idea", symbol: "bolt.fill", hueA: 0.14, hueB: 0.05, year: 2026, medium: "Charge"),
        Piece(id: 6, name: "Orbit", subtitle: "Around and around", symbol: "globe.europe.africa.fill", hueA: 0.75, hueB: 0.60, year: 2021, medium: "Motion"),
        Piece(id: 7, name: "Bloom", subtitle: "Opening slowly", symbol: "camera.macro", hueA: 0.92, hueB: 0.80, year: 2025, medium: "Petal"),
        Piece(id: 8, name: "Summit", subtitle: "Thin, bright air", symbol: "mountain.2.fill", hueA: 0.52, hueB: 0.36, year: 2020, medium: "Stone"),
    ]

    private static let names: [(String, String)] = [
        ("Prism", "triangle.fill"), ("Drift", "wind"), ("Nectar", "drop.fill"), ("Halo", "sun.max.fill"),
        ("Quartz", "diamond.fill"), ("Echo", "waveform"), ("Nimbus", "cloud.fill"), ("Pulse", "heart.fill"),
        ("Lattice", "hexagon.fill"), ("Comet", "star.fill"), ("Frost", "snowflake"), ("Signal", "antenna.radiowaves.left.and.right"),
        ("Spiral", "hurricane"), ("Lumen", "lightbulb.fill"), ("Reef", "fish.fill"), ("Wing", "bird.fill"),
        ("Crown", "crown.fill"), ("Tempo", "music.note"), ("Atlas", "map.fill"), ("Flare", "burst.fill"),
        ("Dusk", "sunset.fill"), ("Petal", "leaf.circle.fill"), ("Rune", "seal.fill"), ("Zenith", "paperplane.fill"),
    ]

    private static let media = ["Glass", "Ink", "Light", "Sound", "Stone", "Thread"]

    static let artworks: [Piece] = names.enumerated().map { index, pair in
        let hue = (Double(index) * 0.137).truncatingRemainder(dividingBy: 1)
        return Piece(
            id: 100 + index,
            name: pair.0,
            subtitle: "No. \(index + 1)",
            symbol: pair.1,
            hueA: hue,
            hueB: (hue + 0.12).truncatingRemainder(dividingBy: 1),
            year: 2015 + index % 12,
            medium: media[index % media.count]
        )
    }
}

// MARK: - Screen

struct GalleryScreen: View {
    @Namespace private var zoom

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    HeroHeader()
                        .padding(.horizontal, 16)
                    SectionTitle(text: "Featured", symbol: "star.circle.fill")
                    FeaturedCarousel(zoom: zoom)
                    SectionTitle(text: "Artworks", symbol: "square.grid.2x2.fill")
                    ArtworkGrid(zoom: zoom)
                        .padding(.horizontal, 16)
                }
                .padding(.vertical, 12)
            }
            .navigationTitle("Gallery")
            .navigationBarTitleDisplayMode(.large)
            .navigationDestination(for: Piece.self) { piece in
                PieceDetail(piece: piece)
                    .navigationTransition(.zoom(sourceID: piece.id, in: zoom))
            }
        }
    }
}

private struct SectionTitle: View {
    let text: String
    let symbol: String

    var body: some View {
        Label(text, systemImage: symbol)
            .font(.title2.weight(.bold))
            .padding(.horizontal, 16)
    }
}

// MARK: - Hero

private struct HeroHeader: View {
    var body: some View {
        TimelineView(.animation) { context in
            HeroMesh(time: context.date.timeIntervalSinceReferenceDate)
        }
        .frame(height: 230)
        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
        .background {
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .fill(Color(hue: 0.75, saturation: 0.7, brightness: 0.6))
                .shadow(color: Color(hue: 0.75, saturation: 0.7, brightness: 0.7).opacity(0.35), radius: 18, y: 10)
        }
        .overlay(alignment: .bottomLeading) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Colour in motion")
                    .font(.system(size: 34, weight: .heavy, design: .rounded))
                Text("32 pieces, always moving")
                    .font(.subheadline.weight(.medium))
                    .opacity(0.85)
            }
            .foregroundStyle(.white)
            .shadow(color: .black.opacity(0.25), radius: 6, y: 2)
            .padding(20)
        }
        .overlay(alignment: .topTrailing) {
            Label("Live", systemImage: "dot.radiowaves.left.and.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .glassEffect()
                .padding(16)
        }
    }
}

private struct HeroMesh: View {
    let time: Double

    var body: some View {
        MeshGradient(width: 3, height: 3, points: points, colors: colors)
    }

    private var points: [SIMD2<Float>] {
        let t = time * 0.6
        let top = Float(0.5 + 0.18 * sin(t * 0.9))
        let bottom = Float(0.5 + 0.18 * cos(t * 0.7))
        let left = Float(0.5 + 0.2 * cos(t * 0.8))
        let right = Float(0.5 + 0.2 * sin(t * 1.1))
        let cx = Float(0.5 + 0.28 * sin(t))
        let cy = Float(0.5 + 0.28 * cos(t * 1.3))
        return [
            SIMD2(0, 0), SIMD2(top, 0), SIMD2(1, 0),
            SIMD2(0, left), SIMD2(cx, cy), SIMD2(1, right),
            SIMD2(0, 1), SIMD2(bottom, 1), SIMD2(1, 1),
        ]
    }

    private var colors: [Color] {
        let shift = time * 0.03
        return (0..<9).map { index in
            let hue = (0.55 + Double(index) * 0.085 + shift).truncatingRemainder(dividingBy: 1)
            return Color(hue: hue, saturation: 0.85, brightness: index == 4 ? 1.0 : 0.85)
        }
    }
}

// MARK: - Carousel

private struct FeaturedCarousel: View {
    let zoom: Namespace.ID

    var body: some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: 14) {
                ForEach(Catalog.featured) { piece in
                    NavigationLink(value: piece) {
                        FeaturedCard(piece: piece)
                            .matchedTransitionSource(id: piece.id, in: zoom)
                    }
                    .buttonStyle(.plain)
                    .containerRelativeFrame(.horizontal)
                    .scrollTransition(.interactive, axis: .horizontal) { content, phase in
                        content
                            .scaleEffect(phase.isIdentity ? 1 : 0.84)
                            .rotation3DEffect(.degrees(phase.value * -28), axis: (x: 0, y: 1, z: 0), perspective: 0.6)
                            .opacity(phase.isIdentity ? 1 : 0.7)
                    }
                }
            }
            .scrollTargetLayout()
        }
        .contentMargins(.horizontal, 44, for: .scrollContent)
        .scrollTargetBehavior(.viewAligned)
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
        .frame(height: 340)
    }
}

private struct FeaturedCard: View {
    let piece: Piece

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            piece.gradient
            Circle()
                .fill(.white.opacity(0.16))
                .frame(width: 260, height: 260)
                .offset(x: 110, y: -150)
            Circle()
                .strokeBorder(.white.opacity(0.22), lineWidth: 2)
                .frame(width: 180, height: 180)
                .offset(x: 150, y: -40)
            Image(systemName: piece.symbol)
                .font(.system(size: 110, weight: .bold))
                .foregroundStyle(.white.opacity(0.95))
                .shadow(color: .black.opacity(0.2), radius: 10, y: 6)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .offset(y: -30)
            VStack(alignment: .leading, spacing: 2) {
                Text(piece.name)
                    .font(.system(size: 30, weight: .heavy, design: .rounded))
                Text(piece.subtitle)
                    .font(.callout.weight(.medium))
                    .opacity(0.85)
            }
            .foregroundStyle(.white)
            .padding(20)
        }
        .frame(height: 320)
        .clipShape(RoundedRectangle(cornerRadius: 34, style: .continuous))
        .shadow(color: piece.colorB.opacity(0.45), radius: 14, y: 10)
    }
}

// MARK: - Grid

private struct ArtworkGrid: View {
    let zoom: Namespace.ID
    private let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 14) {
            ForEach(Catalog.artworks) { piece in
                NavigationLink(value: piece) {
                    ArtworkTile(piece: piece)
                        .matchedTransitionSource(id: piece.id, in: zoom)
                }
                .buttonStyle(.plain)
                .scrollTransition(.animated(.spring(duration: 0.45, bounce: 0.3))) { content, phase in
                    content
                        .opacity(phase.isIdentity ? 1 : 0)
                        .scaleEffect(phase.isIdentity ? 1 : 0.72)
                        .offset(y: phase.value * 24)
                }
            }
        }
    }
}

private struct ArtworkTile: View {
    let piece: Piece

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            piece.gradient
            Image(systemName: piece.symbol)
                .font(.system(size: 54, weight: .semibold))
                .foregroundStyle(.white.opacity(0.95))
                .shadow(color: .black.opacity(0.18), radius: 6, y: 4)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .offset(y: -12)
            VStack(alignment: .leading, spacing: 0) {
                Text(piece.name)
                    .font(.headline.weight(.bold))
                Text(piece.subtitle)
                    .font(.caption.weight(.medium))
                    .opacity(0.8)
            }
            .foregroundStyle(.white)
            .padding(12)
        }
        .frame(height: 170)
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
    }
}

// MARK: - Detail

private struct PieceDetail: View {
    let piece: Piece
    @State private var liked = false
    @State private var likes = 0
    @State private var appeared = false

    var body: some View {
        ZStack {
            piece.gradient
                .overlay { RingField() }
                .clipped()
                .ignoresSafeArea()
            VStack(spacing: 26) {
                Spacer()
                Image(systemName: piece.symbol)
                    .font(.system(size: 150, weight: .bold))
                    .foregroundStyle(.white)
                    .symbolEffect(.pulse, options: .repeat(.continuous))
                    .shadow(color: .black.opacity(0.25), radius: 18, y: 10)
                    .scaleEffect(appeared ? 1 : 0.6)
                VStack(spacing: 6) {
                    Text(piece.name)
                        .font(.system(size: 46, weight: .heavy, design: .rounded))
                    Text(piece.subtitle)
                        .font(.title3.weight(.medium))
                        .opacity(0.85)
                }
                .foregroundStyle(.white)
                HStack(spacing: 10) {
                    FactCapsule(symbol: "calendar", text: String(piece.year))
                    FactCapsule(symbol: "paintpalette.fill", text: piece.medium)
                    FactCapsule(symbol: "number", text: String(piece.id))
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 20)
                Spacer()
                likeButton
                    .padding(.bottom, 24)
            }
            .padding(.horizontal, 20)
        }
        .toolbarBackground(.hidden, for: .navigationBar)
        .onAppear {
            withAnimation(.spring(duration: 0.7, bounce: 0.45).delay(0.15)) {
                appeared = true
            }
        }
    }

    private var likeButton: some View {
        Button {
            withAnimation(.spring(duration: 0.4, bounce: 0.5)) {
                liked.toggle()
            }
            likes += 1
        } label: {
            Label(liked ? "Liked" : "Like", systemImage: liked ? "heart.fill" : "heart")
                .font(.title3.weight(.bold))
                .foregroundStyle(liked ? Color.pink : Color.white)
                .symbolEffect(.bounce, value: likes)
                .contentTransition(.symbolEffect(.replace))
                .padding(.horizontal, 30)
                .padding(.vertical, 16)
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive())
        .scaleEffect(liked ? 1.08 : 1)
        .sensoryFeedback(.impact(weight: .medium), trigger: likes)
    }
}

private struct FactCapsule: View {
    let symbol: String
    let text: String

    var body: some View {
        Label(text, systemImage: symbol)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .glassEffect()
    }
}

private struct RingField: View {
    @State private var spin = false

    var body: some View {
        ZStack {
            ForEach(0..<4, id: \.self) { index in
                Circle()
                    .strokeBorder(.white.opacity(0.10 + Double(index) * 0.03), lineWidth: 2)
                    .frame(width: 220 + CGFloat(index) * 130, height: 220 + CGFloat(index) * 130)
                    .overlay(alignment: .top) {
                        Circle()
                            .fill(.white.opacity(0.7))
                            .frame(width: 10, height: 10)
                            .offset(y: -4)
                    }
                    .rotationEffect(.degrees(spin ? 360 : 0) * (index % 2 == 0 ? 1 : -1))
                    .animation(.linear(duration: 9 + Double(index) * 4).repeatForever(autoreverses: false), value: spin)
            }
        }
        .offset(y: -70)
        .onAppear { spin = true }
    }
}
