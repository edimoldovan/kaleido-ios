import SwiftUI

// Motion: a scroll of animation "stages". UI only, all data in this file.

struct MotionScreen: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    Stage(number: 1, title: "Pulse", api: "PhaseAnimator", tint: .pink) { PulseStage() }
                    Stage(number: 2, title: "Jump", api: "KeyframeAnimator", tint: .orange) { JumpStage() }
                    Stage(number: 3, title: "Symbols", api: ".symbolEffect", tint: .yellow) { SymbolStage() }
                    Stage(number: 4, title: "Orbit", api: "TimelineView + Canvas", tint: .cyan) { OrbitStage() }
                    Stage(number: 5, title: "Swipe", api: "DragGesture", tint: .green) { SwipeStage() }
                    Stage(number: 6, title: "Morph", api: "matchedGeometryEffect", tint: .indigo) { MorphStage() }
                    Stage(number: 7, title: "Count", api: ".numericText()", tint: .purple) { CountStage() }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 32)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("Motion")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

// MARK: - Stage card

private struct Stage<Content: View>: View {
    let number: Int
    let title: String
    let api: String
    let tint: Color
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Text("\(number)")
                    .font(.system(.subheadline, design: .rounded).weight(.heavy))
                    .foregroundStyle(.white)
                    .frame(width: 28, height: 28)
                    .background(Circle().fill(tint.gradient))
                Text(title)
                    .font(.system(.title3, design: .rounded).weight(.bold))
                Spacer()
                Text(api)
                    .font(.system(.caption, design: .monospaced).weight(.medium))
                    .foregroundStyle(tint)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(tint.opacity(0.14)))
            }
            content
                .frame(maxWidth: .infinity)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(Color(uiColor: .secondarySystemGroupedBackground))
                .shadow(color: .black.opacity(0.08), radius: 10, y: 4)
        )
        .scrollTransition { view, phase in
            view
                .opacity(phase.isIdentity ? 1 : 0.55)
                .scaleEffect(phase.isIdentity ? 1 : 0.93)
        }
    }
}

private func caption(_ text: String) -> some View {
    Text(text)
        .font(.footnote)
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity, alignment: .center)
}

// MARK: - 1. PhaseAnimator

private enum PulsePhase: CaseIterable {
    case rest, swell, flare

    var scale: CGFloat {
        switch self {
        case .rest: return 0.94
        case .swell: return 1.06
        case .flare: return 1.0
        }
    }
    var hue: Double {
        switch self {
        case .rest: return 0
        case .swell: return 55
        case .flare: return -70
        }
    }
    var glow: Color {
        switch self {
        case .rest: return .pink
        case .swell: return .orange
        case .flare: return .purple
        }
    }
    var radius: CGFloat {
        switch self {
        case .rest: return 6
        case .swell: return 26
        case .flare: return 14
        }
    }
}

private struct PulseStage: View {
    var body: some View {
        VStack(spacing: 18) {
            PhaseAnimator(PulsePhase.allCases) { phase in
                Label("Ignite", systemImage: "bolt.fill")
                    .font(.system(.title3, design: .rounded).weight(.bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 34)
                    .padding(.vertical, 16)
                    .background(
                        Capsule().fill(
                            LinearGradient(colors: [.pink, .red, .orange],
                                           startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                    )
                    .hueRotation(.degrees(phase.hue))
                    .scaleEffect(phase.scale)
                    .shadow(color: phase.glow.opacity(0.75), radius: phase.radius, y: phase.radius / 3)
            } animation: { phase in
                switch phase {
                case .rest: return .easeInOut(duration: 0.9)
                case .swell: return .spring(duration: 0.7, bounce: 0.5)
                case .flare: return .easeInOut(duration: 0.8)
                }
            }
            .padding(.vertical, 22)
            caption("Three phases, looping: scale, color, shadow")
        }
    }
}

// MARK: - 2. KeyframeAnimator

private struct JumpValues {
    var y: CGFloat = 0
    var sx: CGFloat = 1
    var sy: CGFloat = 1
    var angle: Double = 0
}

private struct JumpStage: View {
    @State private var jumps = 0
    private let symbols = ["swift", "sparkles", "flame.fill", "leaf.fill", "moon.stars.fill"]
    private let tints: [Color] = [.orange, .yellow, .red, .green, .indigo]

    var body: some View {
        VStack(spacing: 10) {
            KeyframeAnimator(initialValue: JumpValues(), trigger: jumps) { v in
                VStack(spacing: 6) {
                    logo
                        .rotationEffect(.degrees(v.angle))
                        .scaleEffect(x: v.sx, y: v.sy, anchor: .bottom)
                        .offset(y: v.y)
                    Ellipse()
                        .fill(.black.opacity(0.22))
                        .frame(width: 70, height: 10)
                        .scaleEffect(1 + v.y / 160)
                        .opacity(1 + Double(v.y) / 140)
                }
            } keyframes: { _ in
                KeyframeTrack(\JumpValues.y) {
                    LinearKeyframe(0, duration: 0.18)
                    CubicKeyframe(-96, duration: 0.32)
                    CubicKeyframe(0, duration: 0.3)
                    SpringKeyframe(0, duration: 0.4, spring: .bouncy)
                }
                KeyframeTrack(\JumpValues.sy) {
                    CubicKeyframe(0.68, duration: 0.18)
                    CubicKeyframe(1.22, duration: 0.2)
                    CubicKeyframe(1.0, duration: 0.3)
                    CubicKeyframe(0.72, duration: 0.12)
                    SpringKeyframe(1.0, duration: 0.4, spring: .bouncy)
                }
                KeyframeTrack(\JumpValues.sx) {
                    CubicKeyframe(1.28, duration: 0.18)
                    CubicKeyframe(0.84, duration: 0.2)
                    CubicKeyframe(1.0, duration: 0.3)
                    CubicKeyframe(1.26, duration: 0.12)
                    SpringKeyframe(1.0, duration: 0.4, spring: .bouncy)
                }
                KeyframeTrack(\JumpValues.angle) {
                    LinearKeyframe(0, duration: 0.2)
                    CubicKeyframe(360, duration: 0.56)
                    LinearKeyframe(360, duration: 0.44)
                }
            }
            .frame(height: 190, alignment: .bottom)
            .contentShape(Rectangle())
            .onTapGesture { jumps += 1 }
            caption("Tap the logo: crouch, jump, spin, land")
        }
    }

    private var logo: some View {
        let tint = tints[jumps % tints.count]
        return Image(systemName: symbols[jumps % symbols.count])
            .font(.system(size: 38, weight: .bold))
            .foregroundStyle(.white)
            .frame(width: 84, height: 84)
            .background(
                Circle().fill(
                    LinearGradient(colors: [tint, tint.opacity(0.65)], startPoint: .top, endPoint: .bottom)
                )
            )
            .overlay(Circle().strokeBorder(.white.opacity(0.35), lineWidth: 2))
            .shadow(color: tint.opacity(0.5), radius: 10, y: 4)
    }
}

// MARK: - 3. SF Symbols effects

private struct SymbolStage: View {
    @State private var taps = Array(repeating: 0, count: 8)
    private let names = ["bounce", "pulse", "variable", "wiggle", "rotate", "breathe", "scale", "replace"]
    private let tints: [Color] = [.blue, .red, .teal, .orange, .gray, .pink, .yellow, .green]
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 4)

    var body: some View {
        VStack(spacing: 12) {
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(0..<8, id: \.self) { i in
                    Button {
                        withAnimation(.spring(duration: 0.4, bounce: 0.4)) { taps[i] += 1 }
                    } label: {
                        VStack(spacing: 8) {
                            symbol(i)
                                .font(.system(size: 28, weight: .semibold))
                                .foregroundStyle(tints[i])
                                .frame(height: 36)
                            Text(names[i])
                                .font(.system(.caption2, design: .monospaced))
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(tints[i].opacity(0.12))
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            caption("Tap a tile to trigger or pause its effect")
        }
    }

    @ViewBuilder
    private func symbol(_ i: Int) -> some View {
        let on = taps[i] % 2 == 0
        switch i {
        case 0:
            Image(systemName: "basketball.fill").symbolEffect(.bounce, value: taps[i])
        case 1:
            Image(systemName: "dot.radiowaves.left.and.right").symbolEffect(.pulse, isActive: on)
        case 2:
            Image(systemName: "wifi").symbolEffect(.variableColor.iterative, isActive: on)
        case 3:
            Image(systemName: "bell.fill").symbolEffect(.wiggle, value: taps[i])
        case 4:
            Image(systemName: "gearshape.fill").symbolEffect(.rotate, options: .repeat(.continuous), isActive: on)
        case 5:
            Image(systemName: "heart.fill").symbolEffect(.breathe, isActive: on)
        case 6:
            Image(systemName: "star.fill").symbolEffect(.scale.up, isActive: !on)
        default:
            Image(systemName: on ? "play.fill" : "pause.fill").contentTransition(.symbolEffect(.replace))
        }
    }
}

// MARK: - 4. Particle orbit

private struct OrbitDot {
    let a: Double        // orbit radius, 0...1
    let cosT: Double     // orbit plane tilt
    let sinT: Double
    let speed: Double
    let phase: Double
    let size: Double
    let hue: Double

    static let all: [OrbitDot] = {
        var seed: UInt64 = 0x9E3779B97F4A7C15
        func rnd() -> Double {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            return Double((seed >> 33) % 10_000) / 10_000
        }
        return (0..<120).map { i in
            let outer = i < 90
            let tilt = outer ? Double(i % 3) * .pi / 3 + (rnd() - 0.5) * 0.08 : rnd() * .pi
            let a = outer ? 0.84 + rnd() * 0.16 : 0.3 + rnd() * 0.3
            return OrbitDot(a: a,
                            cosT: cos(tilt), sinT: sin(tilt),
                            speed: (0.5 + rnd() * 0.4) / a * (outer ? 1 : -1),
                            phase: rnd() * 2 * .pi,
                            size: outer ? 2.5 + rnd() * 3 : 2 + rnd() * 2,
                            hue: Double(i % 3) / 3 + rnd() * 0.12)
        }
    }()
}

private struct OrbitStage: View {
    var body: some View {
        VStack(spacing: 12) {
            TimelineView(.animation) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                Canvas { ctx, size in
                    let cx = size.width / 2, cy = size.height / 2
                    let radius = min(size.width, size.height) / 2 - 10
                    let shift = t * 0.05
                    ctx.blendMode = .plusLighter

                    let core = Color(hue: shift.truncatingRemainder(dividingBy: 1), saturation: 0.6, brightness: 1)
                    let coreR = 26 + 3 * sin(t * 2)
                    ctx.fill(
                        Path(ellipseIn: CGRect(x: cx - coreR, y: cy - coreR, width: coreR * 2, height: coreR * 2)),
                        with: .radialGradient(Gradient(colors: [.white, core, core.opacity(0)]),
                                              center: CGPoint(x: cx, y: cy), startRadius: 0, endRadius: coreR)
                    )

                    for d in OrbitDot.all {
                        let theta = d.phase + t * d.speed
                        let depth = sin(theta)
                        let x0 = d.a * radius * cos(theta)
                        let y0 = d.a * radius * 0.3 * depth
                        let x = cx + x0 * d.cosT - y0 * d.sinT
                        let y = cy + x0 * d.sinT + y0 * d.cosT
                        let s = d.size * (0.8 + 0.35 * depth)
                        let hue = (d.hue + shift).truncatingRemainder(dividingBy: 1)
                        ctx.fill(
                            Path(ellipseIn: CGRect(x: x - s / 2, y: y - s / 2, width: s, height: s)),
                            with: .color(Color(hue: hue, saturation: 0.75, brightness: 1,
                                               opacity: 0.55 + 0.225 * (depth + 1)))
                        )
                    }
                }
            }
            .frame(height: 230)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous).fill(
                    RadialGradient(colors: [Color(red: 0.13, green: 0.1, blue: 0.3), Color(red: 0.03, green: 0.03, blue: 0.09)],
                                   center: .center, startRadius: 0, endRadius: 220)
                )
            )
            caption("120 dots drawn each frame, hue drifting")
        }
    }
}

// MARK: - 5. Swipeable card stack

private struct SwipeCard: Identifiable {
    let id: Int
    let title: String
    let subtitle: String
    let symbol: String
    let colors: [Color]

    static let all: [SwipeCard] = [
        SwipeCard(id: 0, title: "Aurora", subtitle: "Tromsø, 02:14", symbol: "sparkles", colors: [.teal, .indigo]),
        SwipeCard(id: 1, title: "Dunes", subtitle: "Merzouga, sunset", symbol: "sun.haze.fill", colors: [.orange, .pink]),
        SwipeCard(id: 2, title: "Reef", subtitle: "Raja Ampat, 12 m", symbol: "fish.fill", colors: [.cyan, .blue]),
        SwipeCard(id: 3, title: "Summit", subtitle: "Kebnekaise, 2096 m", symbol: "mountain.2.fill", colors: [.mint, .green]),
        SwipeCard(id: 4, title: "Nightfall", subtitle: "Stockholm, blue hour", symbol: "moon.stars.fill", colors: [.purple, .pink]),
    ]
}

private struct SwipeStage: View {
    @State private var deck = SwipeCard.all
    @State private var drag: CGSize = .zero
    @State private var flying = false

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                ForEach(Array(deck.enumerated()), id: \.element.id) { index, card in
                    let depth = CGFloat(deck.count - 1 - index)
                    let isTop = depth == 0
                    cardView(card, isTop: isTop)
                        .scaleEffect(1 - depth * 0.05)
                        .offset(y: depth * 11)
                        .animation(.spring(duration: 0.45, bounce: 0.4), value: deck.count)
                        .offset(isTop ? drag : .zero)
                        .rotationEffect(.degrees(isTop ? Double(drag.width) / 16 : 0), anchor: .bottom)
                        .transition(.asymmetric(insertion: .scale(scale: 0.5).combined(with: .opacity),
                                                removal: .identity))
                        .gesture(isTop && !flying ? swipe : nil)
                }
            }
            .frame(height: 250)
            caption("Drag a card sideways: past the threshold it flies off")
        }
    }

    private var swipe: some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { drag = $0.translation }
            .onEnded { value in
                let w = value.translation.width
                if abs(w) > 110 || abs(value.predictedEndTranslation.width) > 300 {
                    flyOff(direction: w >= 0 ? 1 : -1, y: value.translation.height)
                } else {
                    withAnimation(.spring(duration: 0.5, bounce: 0.5)) { drag = .zero }
                }
            }
    }

    private func flyOff(direction: CGFloat, y: CGFloat) {
        flying = true
        withAnimation(.easeIn(duration: 0.22)) {
            drag = CGSize(width: direction * 560, height: y + 60)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.23) {
            if !deck.isEmpty { deck.removeLast() }
            drag = .zero
            flying = false
            if deck.isEmpty {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    withAnimation(.spring(duration: 0.6, bounce: 0.4)) { deck = SwipeCard.all }
                }
            }
        }
    }

    private func cardView(_ card: SwipeCard, isTop: Bool) -> some View {
        let like = isTop ? min(max(Double(drag.width) / 110, 0), 1) : 0
        let nope = isTop ? min(max(Double(-drag.width) / 110, 0), 1) : 0
        return VStack(alignment: .leading, spacing: 4) {
            HStack {
                stamp("heart.fill", opacity: like)
                Spacer()
                stamp("xmark", opacity: nope)
            }
            Spacer()
            Image(systemName: card.symbol)
                .font(.system(size: 44, weight: .semibold))
                .padding(.bottom, 6)
            Text(card.title)
                .font(.system(.title2, design: .rounded).weight(.bold))
            Text(card.subtitle)
                .font(.subheadline)
                .opacity(0.85)
        }
        .foregroundStyle(.white)
        .padding(18)
        .frame(width: 250, height: 200, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(LinearGradient(colors: card.colors, startPoint: .topLeading, endPoint: .bottomTrailing))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .strokeBorder(.white.opacity(0.3), lineWidth: 1)
        )
        .shadow(color: card.colors[1].opacity(0.35), radius: 8, y: 5)
    }

    private func stamp(_ symbol: String, opacity: Double) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 20, weight: .heavy))
            .frame(width: 40, height: 40)
            .background(Circle().fill(.white.opacity(0.28)))
            .opacity(opacity)
            .scaleEffect(0.6 + 0.4 * opacity)
    }
}

// MARK: - 6. Layout morph

private enum MorphLayout: String, CaseIterable, Identifiable {
    case row = "Row", grid = "Grid", ring = "Ring"
    var id: String { rawValue }
}

private struct MorphStage: View {
    @State private var layout = MorphLayout.row
    @Namespace private var space
    private let count = 8

    var body: some View {
        VStack(spacing: 14) {
            Group {
                switch layout {
                case .row:
                    HStack(spacing: 8) {
                        ForEach(0..<count, id: \.self) { i in
                            tile(i, corner: 15).frame(width: 30, height: 30)
                        }
                    }
                case .grid:
                    VStack(spacing: 10) {
                        ForEach(0..<2, id: \.self) { r in
                            HStack(spacing: 10) {
                                ForEach(0..<4, id: \.self) { c in
                                    tile(r * 4 + c, corner: 16).frame(width: 64, height: 64)
                                }
                            }
                        }
                    }
                case .ring:
                    ZStack {
                        ForEach(0..<count, id: \.self) { i in
                            let angle = Double(i) / Double(count) * 2 * .pi - .pi / 2
                            tile(i, corner: 12)
                                .frame(width: 38, height: 38)
                                .offset(x: cos(angle) * 58, y: sin(angle) * 58)
                        }
                    }
                }
            }
            .frame(height: 160)

            Picker("Layout", selection: $layout.animation(.spring(duration: 0.65, bounce: 0.35))) {
                ForEach(MorphLayout.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            caption("The same eight shapes fly between layouts")
        }
    }

    private func tile(_ i: Int, corner: CGFloat) -> some View {
        let hue = Double(i) / Double(count)
        return RoundedRectangle(cornerRadius: corner, style: .continuous)
            .fill(
                LinearGradient(colors: [Color(hue: hue, saturation: 0.7, brightness: 1),
                                        Color(hue: hue + 0.06, saturation: 0.85, brightness: 0.85)],
                               startPoint: .top, endPoint: .bottom)
            )
            .matchedGeometryEffect(id: i, in: space)
    }
}

// MARK: - 7. Counter

private struct CountStage: View {
    @State private var count = 42

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 22) {
                stepButton("minus", by: -1)
                Text("\(count)")
                    .font(.system(size: 68, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(count)))
                    .foregroundStyle(
                        LinearGradient(colors: [.purple, .pink], startPoint: .top, endPoint: .bottom)
                    )
                    .frame(minWidth: 120)
                stepButton("plus", by: 1)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.purple.opacity(0.15))
                    Capsule()
                        .fill(LinearGradient(colors: [.purple, .pink], startPoint: .leading, endPoint: .trailing))
                        .frame(width: max(10, geo.size.width * CGFloat(count) / 99))
                }
            }
            .frame(height: 10)
            HStack(spacing: 10) {
                ForEach([-10, 10, 25], id: \.self) { step in
                    Button(step > 0 ? "+\(step)" : "\(step)") { change(step) }
                        .buttonStyle(.bordered)
                        .buttonBorderShape(.capsule)
                        .tint(.purple)
                        .font(.system(.subheadline, design: .rounded).weight(.semibold))
                }
            }
            caption("Digits roll up or down with the value")
        }
    }

    private func stepButton(_ symbol: String, by step: Int) -> some View {
        Button { change(step) } label: {
            Image(systemName: symbol)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 52, height: 52)
                .background(Circle().fill(Color.purple.gradient))
                .shadow(color: .purple.opacity(0.4), radius: 6, y: 3)
        }
        .buttonStyle(.plain)
    }

    private func change(_ step: Int) {
        withAnimation(.snappy(duration: 0.35)) {
            count = min(99, max(0, count + step))
        }
    }
}
