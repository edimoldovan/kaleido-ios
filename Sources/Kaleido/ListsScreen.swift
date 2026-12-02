import SwiftUI

// MARK: - Data

private enum Region: String, CaseIterable, Identifiable {
    case europe = "Europe"
    case asia = "Asia & Pacific"
    case americas = "Americas"
    case africa = "Africa"

    var id: String { rawValue }

    var short: String {
        switch self {
        case .europe: return "Europe"
        case .asia: return "Asia"
        case .americas: return "Americas"
        case .africa: return "Africa"
        }
    }

    var symbol: String {
        switch self {
        case .europe: return "globe.europe.africa.fill"
        case .asia: return "globe.asia.australia.fill"
        case .americas: return "globe.americas.fill"
        case .africa: return "sun.max.fill"
        }
    }
}

private struct City: Identifiable, Hashable {
    let name: String
    let country: String
    let region: Region
    let symbol: String
    let color: Color
    let millions: Double
    let blurb: String

    var id: String { name }

    var gradient: LinearGradient {
        LinearGradient(
            colors: [color, color.mix(with: .indigo, by: 0.45)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

private func c(_ name: String, _ country: String, _ region: Region, _ symbol: String,
               _ color: Color, _ millions: Double, _ blurb: String) -> City {
    City(name: name, country: country, region: region, symbol: symbol,
         color: color, millions: millions, blurb: blurb)
}

private let allCities: [City] = [
    c("Stockholm", "Sweden", .europe, "ferry.fill", .blue, 1.0, "Fourteen islands stitched together by bridges and ferries."),
    c("Lisbon", "Portugal", .europe, "tram.fill", .yellow, 0.5, "Yellow trams climbing tiled hills above the Tagus."),
    c("Paris", "France", .europe, "cup.and.saucer.fill", .pink, 2.1, "Zinc rooftops, corner cafes and a very long river walk."),
    c("Rome", "Italy", .europe, "building.columns.fill", .orange, 2.8, "Two thousand years of ruins with scooters weaving between."),
    c("Amsterdam", "Netherlands", .europe, "bicycle", .teal, 0.9, "More bicycles than people, all of them in a hurry."),
    c("Vienna", "Austria", .europe, "music.note", .red, 1.9, "Coffee houses, concert halls and cake as a food group."),
    c("Reykjavik", "Iceland", .europe, "snowflake", .cyan, 0.1, "Corrugated colour under the northern lights."),
    c("Barcelona", "Spain", .europe, "paintpalette.fill", .purple, 1.6, "Gaudi curves, late dinners and a beach at the end of the metro."),
    c("Prague", "Czechia", .europe, "crown.fill", .brown, 1.3, "A hundred spires and a clock that puts on a show."),
    c("Edinburgh", "Scotland", .europe, "book.fill", .indigo, 0.5, "A castle on a volcano and a festival every August."),
    c("Copenhagen", "Denmark", .europe, "sailboat.fill", .mint, 0.7, "Harbour baths, bakeries and effortless design."),
    c("Athens", "Greece", .europe, "theatermasks.fill", .blue, 0.6, "Marble on the hill, souvlaki in the street below."),

    c("Tokyo", "Japan", .asia, "sparkles", .pink, 14.0, "Neon crossings, quiet shrines, trains to the second."),
    c("Kyoto", "Japan", .asia, "leaf.fill", .red, 1.5, "Maple gardens and ten thousand vermilion gates."),
    c("Seoul", "South Korea", .asia, "bolt.fill", .purple, 9.4, "Palaces, night markets and the fastest wifi anywhere."),
    c("Singapore", "Singapore", .asia, "tree.fill", .green, 5.9, "A garden city where even the towers grow plants."),
    c("Bangkok", "Thailand", .asia, "flame.fill", .orange, 10.5, "Golden temples and street woks that never cool down."),
    c("Hanoi", "Vietnam", .asia, "cup.and.saucer.fill", .brown, 8.1, "Egg coffee, old quarter lanes and a river of scooters."),
    c("Mumbai", "India", .asia, "film.fill", .yellow, 12.5, "Monsoon sea walls and the dream factory of Bollywood."),
    c("Kathmandu", "Nepal", .asia, "mountain.2.fill", .teal, 0.9, "Prayer flags with the Himalaya as a backdrop."),
    c("Dubai", "UAE", .asia, "building.2.fill", .cyan, 3.6, "A skyline drawn with a ruler pointed at the sky."),
    c("Sydney", "Australia", .asia, "water.waves", .blue, 5.3, "Sails on the harbour and surf before breakfast."),
    c("Auckland", "New Zealand", .asia, "sailboat.fill", .mint, 1.7, "A city of sails spread across sleeping volcanoes."),
    c("Hong Kong", "China", .asia, "cablecar.fill", .indigo, 7.4, "Towers stacked up a mountain, ferries below."),

    c("New York", "USA", .americas, "building.2.fill", .indigo, 8.3, "Five boroughs, one grid and a park in the middle."),
    c("San Francisco", "USA", .americas, "cloud.fog.fill", .orange, 0.8, "Fog rolling through a red bridge every afternoon."),
    c("Mexico City", "Mexico", .americas, "fork.knife", .green, 9.2, "Murals, markets and tacos at every hour."),
    c("Havana", "Cuba", .americas, "guitars.fill", .teal, 2.1, "Pastel facades, old chrome and music from every doorway."),
    c("Rio de Janeiro", "Brazil", .americas, "beach.umbrella.fill", .yellow, 6.7, "Granite peaks dropping straight into the Atlantic."),
    c("Buenos Aires", "Argentina", .americas, "wineglass.fill", .purple, 3.1, "Tango halls, bookshops and steak at midnight."),
    c("Vancouver", "Canada", .americas, "tree.fill", .mint, 0.7, "Rainforest, ocean and ski slopes in one skyline."),
    c("Cusco", "Peru", .americas, "mountain.2.fill", .brown, 0.4, "Inca stonework at the gateway to Machu Picchu."),
    c("New Orleans", "USA", .americas, "music.quarternote.3", .pink, 0.4, "Brass bands, iron balconies and beignets."),
    c("Montreal", "Canada", .americas, "snowflake", .cyan, 1.8, "Bagels, festivals and winters taken seriously."),

    c("Cape Town", "South Africa", .africa, "mountain.2.fill", .teal, 4.8, "A flat-topped mountain with two oceans at its feet."),
    c("Marrakech", "Morocco", .africa, "moon.stars.fill", .red, 1.0, "Rose walls, spice souks and rooftop sunsets."),
    c("Cairo", "Egypt", .africa, "pyramid.fill", .yellow, 10.0, "Pyramids on the horizon of a city that never sleeps."),
    c("Nairobi", "Kenya", .africa, "pawprint.fill", .green, 4.4, "Giraffes against a skyline, coffee from the hills."),
    c("Zanzibar", "Tanzania", .africa, "fish.fill", .cyan, 0.2, "Carved doors, dhows and the scent of cloves."),
    c("Dakar", "Senegal", .africa, "wind", .orange, 1.2, "Atlantic surf and mbalax rhythms on the peninsula."),
]

private enum SortMode: String, CaseIterable, Identifiable {
    case name = "Name"
    case country = "Country"
    case random = "Shuffle"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .name: return "textformat.abc"
        case .country: return "flag.fill"
        case .random: return "shuffle"
        }
    }
}

// MARK: - Screen

struct ListsScreen: View {
    @State private var cities = allCities
    @State private var pinned: Set<String> = []
    @State private var favorites: Set<String> = []
    @State private var query = ""
    @State private var scope: Region? = nil
    @State private var sort: SortMode? = nil
    @State private var featuredID = "Stockholm"
    @State private var pinPulse = 0

    private var searching: Bool { !query.isEmpty || scope != nil }

    private var visible: [City] {
        let q = query.trimmingCharacters(in: .whitespaces)
        return cities.filter { city in
            (scope == nil || city.region == scope)
                && (q.isEmpty
                    || city.name.localizedCaseInsensitiveContains(q)
                    || city.country.localizedCaseInsensitiveContains(q))
        }
    }

    private var featured: City? {
        cities.first { $0.id == featuredID } ?? cities.first
    }

    var body: some View {
        NavigationStack {
            list
                .navigationTitle("Lists")
                .navigationBarTitleDisplayMode(.large)
                .navigationDestination(for: City.self) { city in
                    CityDetail(
                        city: city,
                        siblings: cities.filter { $0.region == city.region && $0.id != city.id },
                        isPinned: pinBinding(city),
                        isFavorite: favoriteBinding(city),
                        onDelete: { delete(city) }
                    )
                }
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) { EditButton() }
                    ToolbarItem(placement: .topBarTrailing) { sortMenu }
                }
        }
        .searchable(text: $query, prompt: "City or country")
        .searchScopes($scope) {
            Text("All").tag(Region?.none)
            ForEach(Region.allCases) { region in
                Text(region.short).tag(Region?.some(region))
            }
        }
        .searchSuggestions {
            if query.isEmpty {
                Section("Try") {
                    ForEach(["Tokyo", "Lisbon", "Japan", "Canada", "Cape Town"], id: \.self) { term in
                        Label(term, systemImage: "magnifyingglass")
                            .searchCompletion(term)
                    }
                }
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: pinPulse)
    }

    private var list: some View {
        let shown = visible
        let pinnedCities = shown.filter { pinned.contains($0.id) }

        return List {
            if !searching, let featured {
                Section {
                    NavigationLink(value: featured) {
                        FeaturedCard(city: featured)
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                    .id(featured.id)
                    .transition(.asymmetric(
                        insertion: .scale(scale: 0.9).combined(with: .opacity),
                        removal: .opacity
                    ))
                } header: {
                    Label("Featured  ·  pull to refresh", systemImage: "arrow.down.circle")
                }
            }

            if !pinnedCities.isEmpty {
                Section {
                    rows(pinnedCities)
                } header: {
                    SectionHeader(title: "Pinned", symbol: "pin.fill", count: pinnedCities.count, tint: .orange)
                }
                .listRowBackground(Color.orange.opacity(0.12))
            }

            ForEach(Region.allCases) { region in
                let items = shown.filter { $0.region == region && !pinned.contains($0.id) }
                if !items.isEmpty {
                    Section {
                        rows(items)
                    } header: {
                        SectionHeader(title: region.rawValue, symbol: region.symbol, count: items.count, tint: .accentColor)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .refreshable { await refresh() }
        .overlay {
            if shown.isEmpty {
                if query.isEmpty {
                    ContentUnavailableView(
                        "Nothing left here",
                        systemImage: "tray",
                        description: Text("Pull down to bring the cities back.")
                    )
                } else {
                    ContentUnavailableView.search(text: query)
                }
            }
        }
    }

    private func rows(_ items: [City]) -> some View {
        ForEach(items) { city in
            NavigationLink(value: city) {
                CityRow(city: city, pinned: pinned.contains(city.id), favorite: favorites.contains(city.id))
            }
            .swipeActions(edge: .leading, allowsFullSwipe: true) {
                Button {
                    togglePin(city)
                } label: {
                    Label(pinned.contains(city.id) ? "Unpin" : "Pin",
                          systemImage: pinned.contains(city.id) ? "pin.slash.fill" : "pin.fill")
                }
                .tint(.orange)
            }
            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                Button(role: .destructive) {
                    delete(city)
                } label: {
                    Label("Delete", systemImage: "trash.fill")
                }
                Button {
                    toggleFavorite(city)
                } label: {
                    Label("Favorite", systemImage: favorites.contains(city.id) ? "heart.slash.fill" : "heart.fill")
                }
                .tint(.pink)
            }
            .contextMenu {
                Button {
                    togglePin(city)
                } label: {
                    Label(pinned.contains(city.id) ? "Unpin" : "Pin to top",
                          systemImage: pinned.contains(city.id) ? "pin.slash" : "pin")
                }
                Button {
                    toggleFavorite(city)
                } label: {
                    Label(favorites.contains(city.id) ? "Remove favorite" : "Favorite",
                          systemImage: favorites.contains(city.id) ? "heart.slash" : "heart")
                }
                Button {
                    withAnimation(.spring(duration: 0.5, bounce: 0.3)) { featuredID = city.id }
                } label: {
                    Label("Make featured", systemImage: "star")
                }
                Divider()
                Button(role: .destructive) {
                    delete(city)
                } label: {
                    Label("Delete", systemImage: "trash")
                }
            } preview: {
                CityPreview(city: city)
            }
        }
        .onDelete { offsets in
            let ids = Set(offsets.map { items[$0].id })
            withAnimation(.spring(duration: 0.45, bounce: 0.2)) {
                cities.removeAll { ids.contains($0.id) }
                pinned.subtract(ids)
            }
        }
        .onMove { from, to in
            move(items, from: from, to: to)
        }
    }

    private var sortMenu: some View {
        Menu {
            Section("Sort by") {
                ForEach(SortMode.allCases) { mode in
                    Button {
                        apply(mode)
                    } label: {
                        if sort == mode, mode != .random {
                            Label(mode.rawValue, systemImage: "checkmark")
                        } else {
                            Label(mode.rawValue, systemImage: mode.symbol)
                        }
                    }
                }
            }
            Section {
                Button {
                    withAnimation(.spring(duration: 0.6, bounce: 0.25)) {
                        cities = allCities
                        pinned = []
                        sort = nil
                    }
                } label: {
                    Label("Reset list", systemImage: "arrow.counterclockwise")
                }
            }
        } label: {
            Image(systemName: "arrow.up.arrow.down")
                .symbolEffect(.bounce, value: cities.map(\.id))
        }
    }

    // MARK: Actions

    private func pinBinding(_ city: City) -> Binding<Bool> {
        Binding(
            get: { pinned.contains(city.id) },
            set: { on in
                withAnimation(.spring(duration: 0.5, bounce: 0.3)) {
                    if on { pinned.insert(city.id) } else { pinned.remove(city.id) }
                }
            }
        )
    }

    private func favoriteBinding(_ city: City) -> Binding<Bool> {
        Binding(
            get: { favorites.contains(city.id) },
            set: { on in
                withAnimation(.spring(duration: 0.4, bounce: 0.4)) {
                    if on { favorites.insert(city.id) } else { favorites.remove(city.id) }
                }
            }
        )
    }

    private func togglePin(_ city: City) {
        pinPulse += 1
        withAnimation(.spring(duration: 0.55, bounce: 0.3)) {
            if pinned.contains(city.id) { pinned.remove(city.id) } else { pinned.insert(city.id) }
        }
    }

    private func toggleFavorite(_ city: City) {
        withAnimation(.spring(duration: 0.4, bounce: 0.4)) {
            if favorites.contains(city.id) { favorites.remove(city.id) } else { favorites.insert(city.id) }
        }
    }

    private func delete(_ city: City) {
        withAnimation(.spring(duration: 0.45, bounce: 0.2)) {
            cities.removeAll { $0.id == city.id }
            pinned.remove(city.id)
            if featuredID == city.id, let next = cities.randomElement() {
                featuredID = next.id
            }
        }
    }

    private func move(_ items: [City], from: IndexSet, to: Int) {
        var reordered = items
        reordered.move(fromOffsets: from, toOffset: to)
        let ids = Set(items.map(\.id))
        var next = reordered.makeIterator()
        cities = cities.map { ids.contains($0.id) ? (next.next() ?? $0) : $0 }
        sort = nil
    }

    private func apply(_ mode: SortMode) {
        withAnimation(.spring(duration: 0.7, bounce: 0.25)) {
            sort = mode
            switch mode {
            case .name: cities.sort { $0.name < $1.name }
            case .country: cities.sort { ($0.country, $0.name) < ($1.country, $1.name) }
            case .random: cities.shuffle()
            }
        }
    }

    private func refresh() async {
        try? await Task.sleep(for: .seconds(1))
        if cities.isEmpty {
            withAnimation(.spring(duration: 0.6, bounce: 0.25)) { cities = allCities }
        }
        let candidates = cities.filter { $0.id != featuredID }
        guard let pick = candidates.randomElement() else { return }
        withAnimation(.spring(duration: 0.6, bounce: 0.35)) {
            featuredID = pick.id
        }
    }
}

// MARK: - Rows

private struct SectionHeader: View {
    let title: String
    let symbol: String
    let count: Int
    let tint: Color

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: symbol).foregroundStyle(tint)
            Text(title)
            Spacer()
            Text("\(count)")
                .font(.caption2.weight(.bold))
                .monospacedDigit()
                .contentTransition(.numericText())
                .padding(.horizontal, 7)
                .padding(.vertical, 2)
                .background(tint.opacity(0.18), in: Capsule())
                .foregroundStyle(tint)
        }
    }
}

private struct CityIcon: View {
    let city: City
    var size: CGFloat = 44

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
            .fill(city.gradient)
            .frame(width: size, height: size)
            .overlay {
                Image(systemName: city.symbol)
                    .font(.system(size: size * 0.45, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .shadow(color: city.color.opacity(0.35), radius: 5, y: 3)
    }
}

private struct CityRow: View {
    let city: City
    let pinned: Bool
    let favorite: Bool

    var body: some View {
        HStack(spacing: 14) {
            CityIcon(city: city)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(city.name).font(.headline)
                    if pinned {
                        Image(systemName: "pin.fill")
                            .font(.caption)
                            .foregroundStyle(.orange)
                            .transition(.scale.combined(with: .opacity))
                    }
                    if favorite {
                        Image(systemName: "heart.fill")
                            .font(.caption)
                            .foregroundStyle(.pink)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                Text(city.blurb)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 4)
            Text(city.country)
                .font(.caption2.weight(.semibold))
                .lineLimit(1)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(city.color.opacity(0.16), in: Capsule())
                .foregroundStyle(city.color)
        }
        .padding(.vertical, 3)
    }
}

private struct FeaturedCard: View {
    let city: City
    @State private var appeared = false

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            city.gradient
            Circle()
                .fill(.white.opacity(0.14))
                .frame(width: 190, height: 190)
                .offset(x: 210, y: appeared ? -70 : -20)
            Circle()
                .fill(.white.opacity(0.10))
                .frame(width: 120, height: 120)
                .offset(x: 150, y: appeared ? 30 : 70)
            Image(systemName: city.symbol)
                .font(.system(size: 84, weight: .bold))
                .foregroundStyle(.white.opacity(0.9))
                .rotationEffect(.degrees(appeared ? -8 : 12))
                .scaleEffect(appeared ? 1 : 0.6)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)
                .padding(.trailing, 28)
                .symbolEffect(.bounce, value: appeared)

            VStack(alignment: .leading, spacing: 4) {
                Label("Featured", systemImage: "star.fill")
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(.white.opacity(0.22), in: Capsule())
                Text(city.name)
                    .font(.system(.largeTitle, design: .rounded, weight: .heavy))
                Text("\(city.country)  ·  \(city.millions.formatted(.number.precision(.fractionLength(1)))) M people")
                    .font(.subheadline.weight(.medium))
                    .opacity(0.9)
            }
            .foregroundStyle(.white)
            .padding(18)
        }
        .frame(height: 170)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .onAppear {
            withAnimation(.spring(duration: 0.9, bounce: 0.45)) { appeared = true }
        }
    }
}

private struct CityPreview: View {
    let city: City

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack {
                city.gradient
                Image(systemName: city.symbol)
                    .font(.system(size: 76, weight: .bold))
                    .foregroundStyle(.white)
            }
            .frame(height: 170)
            VStack(alignment: .leading, spacing: 6) {
                Text(city.name).font(.title2.bold())
                Text(city.country).font(.subheadline).foregroundStyle(city.color)
                Text(city.blurb).font(.callout).foregroundStyle(.secondary)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .frame(width: 320)
        .background(Color(.secondarySystemBackground))
    }
}

// MARK: - Detail

private struct CityDetail: View {
    let city: City
    let siblings: [City]
    @Binding var isPinned: Bool
    @Binding var isFavorite: Bool
    let onDelete: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var showPlanner = false
    @State private var showDialog = false
    @State private var appeared = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                hero
                stats
                Text(city.blurb)
                    .font(.title3.weight(.medium))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)

                VStack(spacing: 12) {
                    Button {
                        showPlanner = true
                    } label: {
                        Label("Plan a visit", systemImage: "calendar.badge.plus")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                    }
                    .buttonStyle(.glassProminent)
                    .tint(city.color)

                    Button {
                        showDialog = true
                    } label: {
                        Label("More options", systemImage: "ellipsis.circle")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                    }
                    .buttonStyle(.glass)
                }
                .padding(.horizontal, 20)

                if !siblings.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Also in \(city.region.rawValue)")
                            .font(.headline)
                            .padding(.horizontal, 20)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(siblings) { other in
                                    NavigationLink(value: other) {
                                        VStack(spacing: 8) {
                                            CityIcon(city: other, size: 64)
                                            Text(other.name)
                                                .font(.caption.weight(.semibold))
                                                .foregroundStyle(.primary)
                                                .lineLimit(1)
                                        }
                                        .frame(width: 92)
                                        .scrollTransition { content, phase in
                                            content
                                                .scaleEffect(phase.isIdentity ? 1 : 0.8)
                                                .opacity(phase.isIdentity ? 1 : 0.5)
                                        }
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .scrollTargetLayout()
                            .padding(.horizontal, 16)
                        }
                        .scrollTargetBehavior(.viewAligned)
                    }
                }
            }
            .padding(.bottom, 32)
        }
        .background(
            LinearGradient(colors: [city.color.opacity(0.18), .clear], startPoint: .top, endPoint: .center)
                .ignoresSafeArea()
        )
        .navigationTitle(city.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isFavorite.toggle()
                } label: {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .foregroundStyle(isFavorite ? .pink : .primary)
                        .symbolEffect(.bounce, value: isFavorite)
                        .contentTransition(.symbolEffect(.replace))
                }
            }
        }
        .sheet(isPresented: $showPlanner) {
            PlannerSheet(city: city)
                .presentationDetents([.medium, .large])
                .presentationBackground(.thinMaterial)
                .presentationDragIndicator(.visible)
        }
        .confirmationDialog("What about \(city.name)?", isPresented: $showDialog, titleVisibility: .visible) {
            Button(isPinned ? "Unpin from top" : "Pin to top") { isPinned.toggle() }
            Button(isFavorite ? "Remove favorite" : "Add to favorites") { isFavorite.toggle() }
            Button("Delete \(city.name)", role: .destructive) {
                dismiss()
                onDelete()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Changes show up in the list right away.")
        }
        .onAppear {
            withAnimation(.spring(duration: 0.9, bounce: 0.4).delay(0.1)) { appeared = true }
        }
    }

    private var hero: some View {
        ZStack {
            city.gradient
            Circle()
                .fill(.white.opacity(0.13))
                .frame(width: 240, height: 240)
                .offset(x: appeared ? -110 : -170, y: -60)
            Circle()
                .fill(.white.opacity(0.10))
                .frame(width: 170, height: 170)
                .offset(x: appeared ? 130 : 190, y: 70)
            VStack(spacing: 10) {
                Image(systemName: city.symbol)
                    .font(.system(size: 88, weight: .bold))
                    .symbolEffect(.bounce, value: appeared)
                    .scaleEffect(appeared ? 1 : 0.5)
                Text(city.name)
                    .font(.system(size: 38, weight: .heavy, design: .rounded))
                HStack(spacing: 8) {
                    Label(city.country, systemImage: "mappin.and.ellipse")
                    if isPinned {
                        Label("Pinned", systemImage: "pin.fill")
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(.white.opacity(0.2), in: Capsule())
            }
            .foregroundStyle(.white)
        }
        .frame(height: 290)
        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
        .shadow(color: city.color.opacity(0.4), radius: 18, y: 10)
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    private var stats: some View {
        HStack(spacing: 12) {
            StatTile(title: "People", value: "\(city.millions.formatted(.number.precision(.fractionLength(1)))) M",
                     symbol: "person.3.fill", color: city.color)
            StatTile(title: "Region", value: city.region.short,
                     symbol: city.region.symbol, color: city.color)
            StatTile(title: "Vibe", value: "\(60 + abs(city.name.hashValue) % 40)%",
                     symbol: "waveform", color: city.color)
        }
        .padding(.horizontal, 16)
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 24)
    }
}

private struct StatTile: View {
    let title: String
    let value: String
    let symbol: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(color)
            Text(value)
                .font(.headline)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

// MARK: - Planner sheet

private struct PlannerSheet: View {
    let city: City

    @Environment(\.dismiss) private var dismiss
    @State private var days = 3
    @State private var transport = "Train"
    @State private var guide = true
    @State private var saved = false

    private let transports = ["Train", "Flight", "Bike"]

    private var budget: Double { min(1, Double(days) / 14 + (guide ? 0.15 : 0)) }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 14) {
                CityIcon(city: city, size: 56)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Visit \(city.name)").font(.title2.bold())
                    Text(city.country).font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer()
                Gauge(value: budget) {
                    Text("Budget")
                } currentValueLabel: {
                    Text("\(Int(budget * 100))")
                        .contentTransition(.numericText())
                }
                .gaugeStyle(.accessoryCircularCapacity)
                .tint(city.color)
                .animation(.spring(duration: 0.5, bounce: 0.3), value: budget)
            }

            Stepper(value: $days, in: 1...14) {
                Label {
                    Text("\(days) \(days == 1 ? "day" : "days")")
                        .contentTransition(.numericText(value: Double(days)))
                        .animation(.snappy, value: days)
                } icon: {
                    Image(systemName: "calendar").foregroundStyle(city.color)
                }
            }

            Picker("Transport", selection: $transport) {
                ForEach(transports, id: \.self) { Text($0) }
            }
            .pickerStyle(.segmented)

            Toggle(isOn: $guide) {
                Label {
                    Text("Local guide")
                } icon: {
                    Image(systemName: "figure.walk").foregroundStyle(city.color)
                }
            }
            .tint(city.color)

            Button {
                withAnimation(.spring(duration: 0.5, bounce: 0.4)) { saved = true }
                Task {
                    try? await Task.sleep(for: .seconds(0.9))
                    dismiss()
                }
            } label: {
                Label(saved ? "Saved" : "Save trip", systemImage: saved ? "checkmark.circle.fill" : "paperplane.fill")
                    .font(.headline)
                    .contentTransition(.symbolEffect(.replace))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
            }
            .buttonStyle(.glassProminent)
            .tint(saved ? .green : city.color)
            .sensoryFeedback(.success, trigger: saved)

            Spacer(minLength: 0)
        }
        .padding(22)
        .padding(.top, 8)
    }
}
