import SwiftUI
import Combine

// Controls: a Form of native controls with a live preview card in the first section.

struct ControlsScreen: View {
    @State private var model = CardModel()
    @State private var options = OptionsModel()

    var body: some View {
        NavigationStack {
            Form {
                PreviewSection(model: $model)
                ShapeSection(model: $model)
                TogglesSection(options: $options, tint: model.color)
                PickersSection(options: $options, tint: model.color)
                DateSection(options: $options, tint: model.color)
                TextSection(options: $options)
                ProgressSection(tint: model.color)
                GaugesSection(level: model.size, tint: model.color)
                ActionsSection(model: $model)
                InfoSection(model: model)
            }
            .navigationTitle("Controls")
            .navigationBarTitleDisplayMode(.large)
            .tint(model.color)
        }
    }
}

// MARK: - State

private struct CardModel {
    var corner: Double = 34
    var color: Color = Color(red: 0.42, green: 0.36, blue: 0.98)
    var size: Double = 0.78
    var rotation: Double = -6
    var symbol: String = "sparkles"
    var glow: Bool = true
    var count: Int = 3
    var lastAction: String = "None yet"

    static let symbols = ["sparkles", "bolt.fill", "heart.fill", "leaf.fill", "moon.stars.fill", "flame.fill"]
    static let palette: [Color] = [
        Color(red: 0.42, green: 0.36, blue: 0.98),
        Color(red: 0.98, green: 0.36, blue: 0.55),
        Color(red: 0.10, green: 0.74, blue: 0.66),
        Color(red: 1.00, green: 0.62, blue: 0.14),
        Color(red: 0.16, green: 0.58, blue: 1.00),
    ]

    mutating func shuffle() {
        corner = Double.random(in: 8...70)
        size = Double.random(in: 0.55...1.0)
        rotation = Double.random(in: -40...40)
        symbol = CardModel.symbols.randomElement() ?? symbol
        color = CardModel.palette.randomElement() ?? color
        count = Int.random(in: 1...5)
    }

    mutating func reset() {
        let action = lastAction
        self = CardModel()
        lastAction = action
    }
}

private struct OptionsModel {
    var haptics = true
    var autoplay = false
    var reduceMotion = false
    var quantity = 2
    var speed = "Normal"
    var quality = "High"
    var flavor = "Mango"
    var date = Date()
    var email = ""
    var password = ""

    static let speeds = ["Slow", "Normal", "Fast"]
    static let qualities = ["Low", "Medium", "High", "Ultra"]
    static let flavors = ["Lime", "Mango", "Cherry", "Plum", "Mint", "Peach", "Grape"]
}

private let cardSpring = Animation.spring(response: 0.45, dampingFraction: 0.62)

// MARK: - Preview

private struct PreviewSection: View {
    @Binding var model: CardModel
    @State private var pressed = false

    var body: some View {
        Section {
            ZStack {
                backdrop
                card
            }
            .frame(maxWidth: .infinity)
            .frame(height: 230)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .listRowInsets(EdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8))
            .contentShape(Rectangle())
            .onTapGesture {
                withAnimation(cardSpring) { model.shuffle() }
            }
            .onLongPressGesture(minimumDuration: 0.3, pressing: { down in
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { pressed = down }
            }, perform: {})
        } header: {
            Text("Live preview")
        } footer: {
            Text("Tap the card to shuffle. Every control below drives it.")
        }
    }

    private var backdrop: some View {
        ZStack {
            LinearGradient(
                colors: [model.color.opacity(0.28), model.color.opacity(0.06)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            Circle()
                .fill(model.color.opacity(0.22))
                .frame(width: 190, height: 190)
                .offset(x: -120, y: -70)
            Circle()
                .strokeBorder(model.color.opacity(0.30), lineWidth: 1.5)
                .frame(width: 250, height: 250)
                .offset(x: 130, y: 80)
        }
        .animation(.easeInOut(duration: 0.4), value: model.color)
    }

    private var card: some View {
        let shape = RoundedRectangle(cornerRadius: model.corner, style: .continuous)
        return shape
            .fill(
                LinearGradient(
                    colors: [model.color, model.color.opacity(0.72)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )
            )
            .overlay(
                shape.strokeBorder(
                    LinearGradient(
                        colors: [.white.opacity(0.65), .white.opacity(0.05)],
                        startPoint: .top, endPoint: .bottom
                    ),
                    lineWidth: 1.5
                )
            )
            .overlay(symbols)
            .frame(width: 240, height: 150)
            .shadow(
                color: model.color.opacity(model.glow ? 0.75 : 0),
                radius: model.glow ? 22 : 0, x: 0, y: model.glow ? 10 : 0
            )
            .scaleEffect(model.size * (pressed ? 0.92 : 1))
            .rotationEffect(.degrees(model.rotation))
            .animation(cardSpring, value: model.corner)
            .animation(cardSpring, value: model.size)
            .animation(cardSpring, value: model.rotation)
            .animation(cardSpring, value: model.glow)
            .animation(.easeInOut(duration: 0.35), value: model.color)
    }

    private var symbols: some View {
        HStack(spacing: 10) {
            ForEach(0..<model.count, id: \.self) { index in
                Image(systemName: model.symbol)
                    .font(.system(size: model.count > 3 ? 26 : 34, weight: .bold))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.2), radius: 3, y: 2)
                    .contentTransition(.symbolEffect(.replace))
                    .symbolEffect(.bounce, value: model.symbol)
                    .transition(.scale(scale: 0.2).combined(with: .opacity))
                    .offset(y: index.isMultiple(of: 2) ? -4 : 4)
            }
        }
        .animation(cardSpring, value: model.count)
        .animation(cardSpring, value: model.symbol)
    }
}

// MARK: - Shape controls

private struct ShapeSection: View {
    @Binding var model: CardModel

    var body: some View {
        Section("Shape") {
            LabeledSlider(title: "Size", value: $model.size, range: 0.4...1.0,
                          low: "40%", high: "100%",
                          display: "\(Int(model.size * 100))%")
            LabeledSlider(title: "Rotation", value: $model.rotation, range: -45...45,
                          low: "-45°", high: "45°",
                          display: "\(Int(model.rotation))°")
            LabeledSlider(title: "Corner radius", value: $model.corner, range: 0...75,
                          low: "0", high: "75",
                          display: "\(Int(model.corner)) pt")
            ColorPicker(selection: $model.color, supportsOpacity: false) {
                Label("Fill color", systemImage: "paintpalette.fill")
            }
            Picker(selection: $model.symbol) {
                ForEach(CardModel.symbols, id: \.self) { name in
                    Label(prettyName(name), systemImage: name).tag(name)
                }
            } label: {
                Label("Symbol", systemImage: "star.square.on.square.fill")
            }
            Stepper(value: $model.count, in: 1...5) {
                Label("Symbols in a row: \(model.count)", systemImage: "square.stack.3d.up.fill")
            }
            Toggle(isOn: $model.glow) {
                Label("Glow", systemImage: "sun.max.fill")
            }
        }
    }

    private func prettyName(_ symbol: String) -> String {
        let first = symbol.split(separator: ".").first.map(String.init) ?? symbol
        return first.capitalized
    }
}

private struct LabeledSlider: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let low: String
    let high: String
    let display: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                Spacer()
                Text(display)
                    .font(.callout.monospacedDigit().weight(.semibold))
                    .foregroundStyle(.tint)
                    .contentTransition(.numericText())
                    .animation(.snappy, value: display)
            }
            Slider(value: $value, in: range) {
                Text(title)
            } minimumValueLabel: {
                Text(low).font(.caption2).foregroundStyle(.secondary)
            } maximumValueLabel: {
                Text(high).font(.caption2).foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}

// MARK: - Toggles and stepper

private struct TogglesSection: View {
    @Binding var options: OptionsModel
    let tint: Color

    var body: some View {
        Section("Toggles & stepper") {
            Toggle(isOn: $options.haptics) {
                Label("Haptics", systemImage: "waveform")
            }
            .tint(.green)
            Toggle(isOn: $options.autoplay) {
                Label("Autoplay", systemImage: "play.circle.fill")
            }
            .tint(.orange)
            Toggle(isOn: $options.reduceMotion) {
                Label("Reduce motion", systemImage: "tortoise.fill")
            }
            .tint(.pink)
            Stepper(value: $options.quantity, in: 0...9) {
                HStack {
                    Label("Quantity", systemImage: "cart.fill")
                    Spacer()
                    Text("\(options.quantity)")
                        .font(.title3.monospacedDigit().bold())
                        .foregroundStyle(tint)
                        .contentTransition(.numericText(value: Double(options.quantity)))
                        .animation(.snappy, value: options.quantity)
                }
            }
        }
    }
}

// MARK: - Pickers

private struct PickersSection: View {
    @Binding var options: OptionsModel
    let tint: Color

    var body: some View {
        Section("Pickers") {
            Picker("Speed", selection: $options.speed) {
                ForEach(OptionsModel.speeds, id: \.self) { Text($0).tag($0) }
            }
            .pickerStyle(.segmented)

            Picker(selection: $options.quality) {
                ForEach(OptionsModel.qualities, id: \.self) { Text($0).tag($0) }
            } label: {
                Label("Quality", systemImage: "dial.high.fill")
            }
            .pickerStyle(.menu)

            Picker("Flavor", selection: $options.flavor) {
                ForEach(OptionsModel.flavors, id: \.self) { flavor in
                    Text(flavor).tag(flavor)
                }
            }
            .pickerStyle(.wheel)
            .frame(height: 120)
        }
    }
}

// MARK: - Date

private struct DateSection: View {
    @Binding var options: OptionsModel
    let tint: Color

    var body: some View {
        Section("Date") {
            DatePicker("Pick a day", selection: $options.date, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .tint(tint)
        }
    }
}

// MARK: - Text

private struct TextSection: View {
    @Binding var options: OptionsModel

    private var emailValid: Bool {
        let parts = options.email.split(separator: "@")
        return parts.count == 2 && parts[1].contains(".") && !options.email.hasSuffix(".")
    }

    private var strength: Int {
        let p = options.password
        var score = 0
        if p.count >= 8 { score += 1 }
        if p.contains(where: { $0.isNumber }) { score += 1 }
        if p.contains(where: { $0.isUppercase }) { score += 1 }
        if p.contains(where: { !$0.isLetter && !$0.isNumber }) { score += 1 }
        return score
    }

    var body: some View {
        Section("Text fields") {
            VStack(alignment: .leading, spacing: 6) {
                TextField("Email", text: $options.email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                if !options.email.isEmpty {
                    Label(emailValid ? "Looks good" : "Enter a valid email address",
                          systemImage: emailValid ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                        .font(.caption)
                        .foregroundStyle(emailValid ? Color.green : Color.red)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .animation(.snappy, value: options.email.isEmpty)
            .animation(.snappy, value: emailValid)

            VStack(alignment: .leading, spacing: 8) {
                SecureField("Password", text: $options.password)
                if !options.password.isEmpty {
                    HStack(spacing: 4) {
                        ForEach(0..<4, id: \.self) { index in
                            Capsule()
                                .fill(index < strength ? strengthColor : Color.gray.opacity(0.25))
                                .frame(height: 5)
                        }
                    }
                    Text(strengthText)
                        .font(.caption)
                        .foregroundStyle(strengthColor)
                }
            }
            .animation(.snappy, value: options.password.isEmpty)
            .animation(.spring(response: 0.35, dampingFraction: 0.7), value: strength)
        }
    }

    private var strengthColor: Color {
        switch strength {
        case 0, 1: return .red
        case 2: return .orange
        case 3: return .yellow
        default: return .green
        }
    }

    private var strengthText: String {
        switch strength {
        case 0, 1: return "Weak: use 8+ characters, a number and a capital"
        case 2: return "Fair: add a capital or a symbol"
        case 3: return "Good: one more kind of character"
        default: return "Strong password"
        }
    }
}

// MARK: - Progress

private struct ProgressSection: View {
    let tint: Color
    @State private var progress = 0.0
    private let timer = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()

    var body: some View {
        Section("Progress") {
            ProgressView(value: progress) {
                Text("Downloading")
            } currentValueLabel: {
                Text("\(Int(progress * 100))%")
                    .monospacedDigit()
                    .contentTransition(.numericText(value: progress))
            }
            .tint(tint)
            HStack {
                Label("Syncing", systemImage: "arrow.triangle.2.circlepath")
                Spacer()
                ProgressView()
            }
            HStack {
                Label("Circular", systemImage: "circle.dashed")
                Spacer()
                ProgressView(value: progress)
                    .progressViewStyle(.circular)
                    .tint(tint)
            }
        }
        .onReceive(timer) { _ in
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                progress = progress >= 1 ? 0 : min(1, progress + 0.08)
            }
        }
    }
}

// MARK: - Gauges

private struct GaugesSection: View {
    let level: Double
    let tint: Color

    private var normalized: Double { (level - 0.4) / 0.6 }

    var body: some View {
        Section {
            HStack(spacing: 20) {
                Gauge(value: normalized) {
                    Image(systemName: "bolt.fill")
                } currentValueLabel: {
                    Text("\(Int(normalized * 100))")
                }
                .gaugeStyle(.accessoryCircular)
                .tint(Gradient(colors: [.green, .yellow, .red]))

                Gauge(value: normalized) {
                    Text("Capacity")
                } currentValueLabel: {
                    Text("\(Int(normalized * 100))%").monospacedDigit()
                } minimumValueLabel: {
                    Text("0")
                } maximumValueLabel: {
                    Text("100")
                }
                .gaugeStyle(.linearCapacity)
                .tint(tint)
            }
            .padding(.vertical, 4)
            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: normalized)
        } header: {
            Text("Gauges")
        } footer: {
            Text("Both gauges follow the Size slider.")
        }
    }
}

// MARK: - Actions

private struct ActionsSection: View {
    @Binding var model: CardModel

    var body: some View {
        Section("Buttons & actions") {
            HStack(spacing: 10) {
                Button("Shuffle") {
                    withAnimation(cardSpring) { model.shuffle() }
                    model.lastAction = "Shuffle"
                }
                .buttonStyle(.borderedProminent)
                Button("Reset") {
                    withAnimation(cardSpring) { model.reset() }
                    model.lastAction = "Reset"
                }
                .buttonStyle(.bordered)
                Button("Glass") {
                    withAnimation(cardSpring) { model.glow.toggle() }
                    model.lastAction = "Glass"
                }
                .buttonStyle(.glass)
            }
            .frame(maxWidth: .infinity)

            ControlGroup {
                Button {
                    withAnimation(cardSpring) { model.rotation = max(-45, model.rotation - 15) }
                } label: {
                    Label("Left", systemImage: "rotate.left.fill")
                }
                Button {
                    withAnimation(cardSpring) { model.rotation = 0 }
                } label: {
                    Label("Level", systemImage: "equal")
                }
                Button {
                    withAnimation(cardSpring) { model.rotation = min(45, model.rotation + 15) }
                } label: {
                    Label("Right", systemImage: "rotate.right.fill")
                }
            }

            Menu {
                Button {
                    withAnimation(cardSpring) { model.size = 1.0 }
                    model.lastAction = "Grow"
                } label: {
                    Label("Grow", systemImage: "arrow.up.left.and.arrow.down.right")
                }
                Button {
                    withAnimation(cardSpring) { model.size = 0.5 }
                    model.lastAction = "Shrink"
                } label: {
                    Label("Shrink", systemImage: "arrow.down.right.and.arrow.up.left")
                }
                Button {
                    withAnimation(cardSpring) { model.corner = 75 }
                    model.lastAction = "Make round"
                } label: {
                    Label("Make round", systemImage: "circle.fill")
                }
                Divider()
                Button(role: .destructive) {
                    withAnimation(cardSpring) { model.reset() }
                    model.lastAction = "Reset all"
                } label: {
                    Label("Reset all", systemImage: "trash")
                }
            } label: {
                Label("More actions", systemImage: "ellipsis.circle.fill")
            }

            Link(destination: URL(string: "https://apple.com")!) {
                Label("Open apple.com", systemImage: "safari.fill")
            }
            ShareLink(item: "Kaleido: a SwiftUI showcase of native controls.") {
                Label("Share this card", systemImage: "square.and.arrow.up")
            }
        }
        .buttonStyle(.borderless)
    }
}

// MARK: - Info

private struct InfoSection: View {
    let model: CardModel
    @State private var expanded = true
    @State private var nested = false

    var body: some View {
        Section("Details") {
            LabeledContent("Last action", value: model.lastAction)
            LabeledContent("Symbol") {
                Image(systemName: model.symbol)
                    .foregroundStyle(.tint)
                    .contentTransition(.symbolEffect(.replace))
            }
            DisclosureGroup("Card values", isExpanded: $expanded) {
                LabeledContent("Size", value: "\(Int(model.size * 100))%")
                LabeledContent("Rotation", value: "\(Int(model.rotation))°")
                LabeledContent("Corner radius", value: "\(Int(model.corner)) pt")
                DisclosureGroup("More", isExpanded: $nested) {
                    LabeledContent("Symbols", value: "\(model.count)")
                    LabeledContent("Glow", value: model.glow ? "On" : "Off")
                }
            }
        }
    }
}
