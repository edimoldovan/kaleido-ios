import SwiftUI
import Charts

// MARK: - Deterministic data

private struct SeededRNG: RandomNumberGenerator {
    var state: UInt64

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

private struct DayValue: Identifiable {
    let id: String
    var steps: Double
}

private struct TrendPoint: Identifiable {
    let id: Int
    var value: Double
}

private struct Slice: Identifiable {
    let id: String
    let symbol: String
    let color: Color
    var value: Double
}

private struct DataSet {
    var days: [DayValue]
    var trend: [TrendPoint]
    var slices: [Slice]

    static let dayNames = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

    static func make(using rng: inout SeededRNG) -> DataSet {
        let days = dayNames.map { name in
            DayValue(id: name, steps: (Double.random(in: 3200...11800, using: &rng) / 100).rounded() * 100)
        }
        let phase = Double.random(in: 0...6.28, using: &rng)
        let trend = (0..<30).map { i -> TrendPoint in
            let wave = 22 * sin(Double(i) * 0.45 + phase)
            return TrendPoint(id: i, value: (60 + wave + Double.random(in: -8...8, using: &rng)).rounded())
        }
        let slices = [
            Slice(id: "Walk", symbol: "figure.walk", color: .mint, value: Double.random(in: 15...45, using: &rng).rounded()),
            Slice(id: "Run", symbol: "figure.run", color: .orange, value: Double.random(in: 10...35, using: &rng).rounded()),
            Slice(id: "Cycle", symbol: "bicycle", color: .cyan, value: Double.random(in: 10...30, using: &rng).rounded()),
            Slice(id: "Swim", symbol: "figure.pool.swim", color: .indigo, value: Double.random(in: 5...25, using: &rng).rounded()),
            Slice(id: "Yoga", symbol: "figure.mind.and.body", color: .pink, value: Double.random(in: 5...20, using: &rng).rounded()),
        ]
        return DataSet(days: days, trend: trend, slices: slices)
    }
}

// MARK: - Screen

struct ChartsScreen: View {
    @State private var sets: [DataSet]
    @State private var rng: SeededRNG
    @State private var which = 0
    @State private var shown = false
    @State private var spin = 0.0

    init() {
        var r = SeededRNG(state: 2718)
        let a = DataSet.make(using: &r)
        let b = DataSet.make(using: &r)
        _sets = State(initialValue: [a, b])
        _rng = State(initialValue: r)
    }

    private var current: DataSet { sets[which] }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    header
                    StepsCard(days: current.days, shown: shown)
                    TrendCard(points: current.trend)
                    DonutCard(slices: current.slices)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 28)
            }
            .background(Backdrop().ignoresSafeArea())
            .navigationTitle("Charts")
            .navigationBarTitleDisplayMode(.large)
        }
        .onAppear {
            guard !shown else { return }
            withAnimation(.spring(response: 0.9, dampingFraction: 0.7).delay(0.15)) { shown = true }
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            Picker("Dataset", selection: Binding(get: { which }, set: { new in
                withAnimation(.spring(response: 0.55, dampingFraction: 0.78)) { which = new }
            })) {
                Text("This week").tag(0)
                Text("Last week").tag(1)
            }
            .pickerStyle(.segmented)

            Button {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                    sets[which] = DataSet.make(using: &rng)
                    spin += 180
                }
            } label: {
                Label {
                    Text("Shuffle")
                } icon: {
                    Image(systemName: "shuffle").rotationEffect(.degrees(spin))
                }
                .font(.subheadline.weight(.semibold))
            }
            .buttonStyle(.glassProminent)
            .tint(.indigo)
        }
        .padding(.top, 4)
    }
}

// MARK: - Backdrop and card

private struct Backdrop: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let dark = scheme == .dark
        ZStack {
            LinearGradient(
                colors: dark
                    ? [Color(red: 0.05, green: 0.04, blue: 0.14), Color(red: 0.02, green: 0.08, blue: 0.13)]
                    : [Color(red: 0.93, green: 0.94, blue: 1.0), Color(red: 0.99, green: 0.94, blue: 0.96)],
                startPoint: .topLeading, endPoint: .bottomTrailing)
            RadialGradient(colors: [Color.indigo.opacity(dark ? 0.55 : 0.35), .clear],
                           center: .topLeading, startRadius: 0, endRadius: 420)
            RadialGradient(colors: [Color.pink.opacity(dark ? 0.35 : 0.28), .clear],
                           center: UnitPoint(x: 1.0, y: 0.45), startRadius: 0, endRadius: 380)
            RadialGradient(colors: [Color.mint.opacity(dark ? 0.30 : 0.30), .clear],
                           center: .bottomLeading, startRadius: 0, endRadius: 400)
        }
    }
}

private struct Card<Content: View>: View {
    let title: String
    let symbol: String
    let tint: Color
    let value: String
    let caption: String
    @ViewBuilder var content: Content

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 26, style: .continuous)
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                Image(systemName: symbol)
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(width: 38, height: 38)
                    .background(tint.gradient, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 1) {
                    Text(title).font(.headline)
                    Text(caption).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Text(value)
                    .font(.title2.weight(.bold).monospacedDigit())
                    .foregroundStyle(tint)
                    .contentTransition(.numericText())
            }
            content
        }
        .padding(18)
        .background(.regularMaterial, in: shape)
        .overlay(shape.strokeBorder(
            LinearGradient(colors: [.white.opacity(0.45), .white.opacity(0.05)],
                           startPoint: .topLeading, endPoint: .bottomTrailing),
            lineWidth: 1))
        .shadow(color: .black.opacity(0.12), radius: 14, y: 8)
    }
}

private struct Bubble: View {
    let top: String
    let bottom: String
    let tint: Color

    var body: some View {
        VStack(spacing: 0) {
            Text(top).font(.caption2.weight(.semibold)).opacity(0.85)
            Text(bottom).font(.callout.weight(.bold).monospacedDigit())
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(tint.gradient, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

// MARK: - Bars

private struct StepsCard: View {
    let days: [DayValue]
    let shown: Bool
    @State private var raw: String?
    @State private var selected: String? = "Thu"

    private var total: Int { Int(days.reduce(0) { $0 + $1.steps }) }
    private var picked: DayValue? { days.first { $0.id == selected } }

    var body: some View {
        let gradient = LinearGradient(colors: [.cyan, .indigo], startPoint: .top, endPoint: .bottom)
        Card(title: "Steps", symbol: "shoeprints.fill", tint: .indigo,
             value: total.formatted(), caption: "Tap or drag across a day") {
            Chart {
                ForEach(days) { day in
                    BarMark(x: .value("Day", day.id),
                            y: .value("Steps", shown ? day.steps : 0),
                            width: .ratio(0.62))
                        .foregroundStyle(gradient)
                        .clipShape(.rect(cornerRadius: 8))
                        .opacity(selected == nil || selected == day.id ? 1 : 0.4)
                }
                if let picked {
                    RuleMark(x: .value("Day", picked.id))
                        .foregroundStyle(Color.indigo.opacity(0.35))
                        .lineStyle(StrokeStyle(lineWidth: 2, dash: [4, 4]))
                        .zIndex(-1)
                        .annotation(position: .top, spacing: 4,
                                    overflowResolution: .init(x: .fit(to: .chart), y: .fit(to: .chart))) {
                            Bubble(top: picked.id, bottom: Int(picked.steps).formatted(), tint: .indigo)
                        }
                }
            }
            .chartYScale(domain: 0...16000)
            .chartYAxis {
                AxisMarks(values: [0, 4000, 8000, 12000]) { value in
                    AxisGridLine().foregroundStyle(.secondary.opacity(0.25))
                    AxisValueLabel {
                        if let v = value.as(Int.self) { Text(v == 0 ? "0" : "\(v / 1000)k") }
                    }
                }
            }
            .chartXSelection(value: $raw)
            .onChange(of: raw) { _, new in
                guard let new, new != selected else { return }
                withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) { selected = new }
            }
            .frame(height: 220)
        }
    }
}

// MARK: - Line + area

private struct TrendCard: View {
    let points: [TrendPoint]

    private var average: Int {
        Int((points.reduce(0) { $0 + $1.value } / Double(max(points.count, 1))).rounded())
    }

    var body: some View {
        let area = LinearGradient(colors: [Color.pink.opacity(0.55), Color.orange.opacity(0.02)],
                                  startPoint: .top, endPoint: .bottom)
        let line = LinearGradient(colors: [.orange, .pink], startPoint: .leading, endPoint: .trailing)
        Card(title: "Energy", symbol: "bolt.heart.fill", tint: .pink,
             value: "\(average)", caption: "30 days, swipe sideways") {
            Chart(points) { p in
                AreaMark(x: .value("Day", Double(p.id)), y: .value("Energy", p.value))
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(area)
                LineMark(x: .value("Day", Double(p.id)), y: .value("Energy", p.value))
                    .interpolationMethod(.catmullRom)
                    .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                    .foregroundStyle(line)
                PointMark(x: .value("Day", Double(p.id)), y: .value("Energy", p.value))
                    .symbolSize(46)
                    .foregroundStyle(Color.pink)
            }
            .chartXScale(domain: -0.5...29.5)
            .chartYScale(domain: 0...110)
            .chartScrollableAxes(.horizontal)
            .chartXVisibleDomain(length: 7)
            .chartScrollTargetBehavior(.valueAligned(unit: 1))
            .chartXAxis {
                AxisMarks(values: (0..<30).map { Double($0) }) { value in
                    AxisGridLine().foregroundStyle(.secondary.opacity(0.15))
                    AxisValueLabel {
                        if let v = value.as(Double.self) { Text("\(Int(v) + 1)") }
                    }
                }
            }
            .chartYAxis {
                AxisMarks(values: [0, 50, 100]) { _ in
                    AxisGridLine().foregroundStyle(.secondary.opacity(0.25))
                    AxisValueLabel()
                }
            }
            .frame(height: 200)
        }
    }
}

// MARK: - Donut

private struct DonutCard: View {
    let slices: [Slice]
    @State private var raw: Double?
    @State private var selected: String? = "Run"

    private var total: Double { max(slices.reduce(0) { $0 + $1.value }, 1) }
    private var picked: Slice? { slices.first { $0.id == selected } }

    private func slice(at angle: Double) -> String? {
        var sum = 0.0
        for s in slices {
            sum += s.value
            if angle <= sum { return s.id }
        }
        return slices.last?.id
    }

    private func share(_ s: Slice) -> Int { Int((s.value / total * 100).rounded()) }

    var body: some View {
        Card(title: "Activity mix", symbol: "chart.pie.fill", tint: picked?.color ?? .mint,
             value: "\(Int(total)) h", caption: "Tap a slice or a chip") {
            Chart(slices) { s in
                SectorMark(angle: .value("Hours", s.value),
                           innerRadius: .ratio(0.62),
                           outerRadius: .ratio(selected == s.id ? 1.0 : 0.9),
                           angularInset: 2.5)
                    .cornerRadius(7)
                    .foregroundStyle(s.color.gradient)
                    .opacity(selected == nil || selected == s.id ? 1 : 0.45)
            }
            .chartLegend(.hidden)
            .chartAngleSelection(value: $raw)
            .onChange(of: raw) { _, new in
                guard let new, let id = slice(at: new), id != selected else { return }
                withAnimation(.spring(response: 0.4, dampingFraction: 0.65)) { selected = id }
            }
            .chartBackground { proxy in
                GeometryReader { geo in
                    if let anchor = proxy.plotFrame {
                        let frame = geo[anchor]
                        center.position(x: frame.midX, y: frame.midY)
                    }
                }
            }
            .frame(height: 230)

            HStack(spacing: 8) {
                ForEach(slices) { s in
                    Button {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.65)) { selected = s.id }
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: s.symbol).font(.subheadline)
                            Text(s.id).font(.caption2.weight(.medium))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .foregroundStyle(selected == s.id ? Color.white : Color.primary)
                        .background(
                            selected == s.id ? AnyShapeStyle(s.color.gradient) : AnyShapeStyle(s.color.opacity(0.18)),
                            in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    @ViewBuilder private var center: some View {
        if let picked {
            VStack(spacing: 0) {
                Image(systemName: picked.symbol)
                    .font(.title3)
                    .foregroundStyle(picked.color)
                Text("\(share(picked))%")
                    .font(.system(size: 34, weight: .bold, design: .rounded).monospacedDigit())
                    .contentTransition(.numericText())
                Text(picked.id).font(.caption).foregroundStyle(.secondary)
            }
        }
    }
}
