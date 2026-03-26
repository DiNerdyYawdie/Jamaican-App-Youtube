import SwiftUI
import MapKit

// MARK: - Category Style

enum CategoryStyle {
    case culture        // Editorial / magazine
    case music          // Dark concert poster
    case entertainment  // Bold sports card
}

// MARK: - Data Models

struct JamaicaItem: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let icon: String
    let fact: String
    let details: [String]
}

struct JamaicaCategory: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let secondaryColor: Color
    let style: CategoryStyle
    let items: [JamaicaItem]
}

struct JamaicaStat: Identifiable {
    let id = UUID()
    let label: String
    let value: String
    let icon: String
}

struct SelectedCard: Identifiable {
    var id: UUID { item.id }
    let item: JamaicaItem
    let accentColor: Color
    let gradientEnd: Color
    let categoryTitle: String
    let style: CategoryStyle
}

// MARK: - iTunes Models  (no MusicKit — uses the free iTunes Search REST API)

struct iTunesSong: Identifiable, Decodable {
    var id: String { "\(artistName)-\(trackName)" }
    let trackName: String
    let artistName: String
    let artworkUrl100: String?
    let primaryGenreName: String?
    let trackViewUrl: String?
}

struct iTunesResponse: Decodable {
    let results: [iTunesSong]
}

// MARK: - Palette

private extension Color {
    static let jGreen      = Color(red: 0/255,   green: 162/255, blue:  72/255)
    static let jGreenDark  = Color(red: 0/255,   green:  85/255, blue:  38/255)
    static let jGold       = Color(red: 230/255, green: 160/255, blue:   0/255)
    static let jGoldDark   = Color(red: 150/255, green: 100/255, blue:   0/255)
    static let jInk        = Color(red:  32/255, green:  32/255, blue:  50/255)
    static let jInkDark    = Color(red:  14/255, green:  14/255, blue:  26/255)
    // Music card dark backgrounds
    static let jVinyl      = Color(red:  22/255, green:  18/255, blue:  12/255)
    static let jVinylMid   = Color(red:  34/255, green:  28/255, blue:  18/255)
}

// MARK: - App Data

private let jamaicaStats: [JamaicaStat] = [
    JamaicaStat(label: "Capital",      value: "Kingston",   icon: "building.2.fill"),
    JamaicaStat(label: "Population",   value: "2.9M",       icon: "person.2.fill"),
    JamaicaStat(label: "Independence", value: "1962",       icon: "flag.fill"),
    JamaicaStat(label: "Language",     value: "Patois",     icon: "character.bubble.fill"),
    JamaicaStat(label: "Currency",     value: "JMD",        icon: "dollarsign.circle.fill"),
    JamaicaStat(label: "Area",         value: "10,990 km²", icon: "map.fill"),
]

private let jamaicaCategories: [JamaicaCategory] = [
    JamaicaCategory(
        title: "Culture", subtitle: "Rich heritage & traditions",
        icon: "person.3.fill", color: .jGreen, secondaryColor: .jGreenDark,
        style: .culture,
        items: [
            JamaicaItem(title: "National Motto",
                description: "\"Out of Many, One People\" — African, European, Asian, and Indigenous roots woven into one proud nation with a single beating heart.",
                icon: "flag.fill", fact: "Jamaica gained independence from Britain on August 6, 1962.",
                details: [
                    "August 6th is celebrated as Independence Day with street parties, fireworks, and grand galas across the island.",
                    "Jamaica was the first Caribbean territory to gain independence from Britain, inspiring other islands to follow.",
                    "The motto reflects over 20 distinct ethnic groups living together under one flag.",
                ]),
            JamaicaItem(title: "Jamaican Patois",
                description: "Patois (Patwa) is a creole language blending English with African influences. It is the heartbeat of Jamaican identity and everyday life.",
                icon: "bubble.left.and.bubble.right.fill", fact: "\"Wah gwaan\" means \"What's going on?\" in Patois.",
                details: [
                    "An estimated 94% of Jamaicans speak Patois as their primary language in everyday conversation.",
                    "Patois has its own distinct grammar rules — verb tenses and negation work differently from standard English.",
                    "UNESCO has classified Jamaican Patois as a distinct creole language, not merely a dialect of English.",
                ]),
            JamaicaItem(title: "Rastafarian Movement",
                description: "Originating in Jamaica in the 1930s, Rastafari is a spiritual movement celebrating African heritage, freedom, and resistance — carried worldwide by reggae.",
                icon: "sun.max.fill", fact: "Rastafari was inspired by Marcus Garvey's Pan-African movement.",
                details: [
                    "Rastafari has approximately 1 million followers across 50+ countries worldwide.",
                    "The colours red, gold, and green represent the blood of martyrs, the wealth of Africa, and the homeland.",
                    "Bob Marley remains the most iconic global ambassador of Rastafarian philosophy and way of life.",
                ]),
            JamaicaItem(title: "Traditional Cuisine",
                description: "Jerk chicken, ackee and saltfish (national dish), curry goat, rice and peas, and festival bread define Jamaica's bold and unmistakable culinary identity.",
                icon: "fork.knife", fact: "Ackee was brought to Jamaica from West Africa in the 18th century.",
                details: [
                    "Jerk seasoning was originally developed by the Maroons — escaped enslaved Africans — who smoked meat in the Blue Mountains.",
                    "Ackee must be fully ripe before eating; unripe ackee is toxic and can cause serious illness.",
                    "Scotch bonnet peppers, one of the world's hottest chilies, are central to authentic Jamaican cooking.",
                ]),
            JamaicaItem(title: "Festivals & Carnival",
                description: "Jonkanoo, Emancipation Jubilee, and Jamaica's own Carnival fill the island's calendar with colour, rhythm, and joyful noise throughout the year.",
                icon: "sparkles", fact: "Jonkanoo is one of the oldest African cultural traditions surviving in the Caribbean.",
                details: [
                    "Jonkanoo originated as a way for enslaved Africans to maintain cultural traditions during the Christmas season.",
                    "Jamaica's Carnival features elaborate sequined costumes and draws thousands of international revellers each spring.",
                    "Emancipation Day on August 1st commemorates the abolition of slavery in Jamaica in 1838.",
                ]),
        ]
    ),
    JamaicaCategory(
        title: "Music", subtitle: "The rhythm of the island",
        icon: "music.quarternote.3", color: .jGold, secondaryColor: .jGoldDark,
        style: .music,
        items: [
            JamaicaItem(title: "Reggae",
                description: "Born in Jamaica in the late 1960s, reggae's laid-back riddims and socially conscious lyrics spread a universal message of love, unity, and resistance.",
                icon: "music.note", fact: "UNESCO recognised reggae as an Intangible Cultural Heritage in 2018.",
                details: [
                    "Reggae evolved from ska and rocksteady, largely developed in Kingston's legendary Studio One recording studio.",
                    "The signature reggae rhythm features a heavily syncopated offbeat guitar 'skank' — unlike most Western pop music.",
                    "Reggae's influence now spans hip-hop, punk, pop, Afrobeats, and electronic music around the world.",
                ]),
            JamaicaItem(title: "Bob Marley",
                description: "The King of Reggae brought Jamaican music to every corner of the world. Anthems like \"One Love\", \"Redemption Song\", and \"No Woman No Cry\" are eternally beloved.",
                icon: "star.fill", fact: "Bob Marley's 'Legend' album has sold over 28 million copies worldwide.",
                details: [
                    "Robert Nesta Marley was born on February 6, 1945, in Nine Mile, Saint Ann Parish, Jamaica.",
                    "He passed away on May 11, 1981, at just 36 years old, following a battle with cancer.",
                    "His home at 56 Hope Road in Kingston is now a museum and pilgrimage site for fans worldwide.",
                ]),
            JamaicaItem(title: "Dancehall",
                description: "Emerging in the late 1970s, dancehall is a faster, digital evolution of reggae. Sean Paul, Beenie Man, and Vybz Kartel made it a true global genre.",
                icon: "waveform", fact: "Dancehall gets its name from the outdoor venues where dances were held in Kingston.",
                details: [
                    "Unlike reggae's live bands, dancehall pioneered the use of purely digital riddims produced in studio.",
                    "Sean Paul's 2003 album 'Dutty Rock' became the first Jamaican dancehall album to debut at #1 on the US Billboard 200.",
                    "Dancehall directly influenced the rise of global pop stars including Rihanna, Drake, and Ed Sheeran.",
                ]),
            JamaicaItem(title: "Sound System Culture",
                description: "Massive outdoor speaker setups competing in Kingston's streets — Jamaica's sound system culture directly shaped hip-hop, UK garage, and EDM worldwide.",
                icon: "speaker.wave.3.fill", fact: "Kingston's sound system scene began in the 1950s with legends Duke Reid and Coxsone Dodd.",
                details: [
                    "Sound system operators would play exclusive 'dub plates' — custom recordings never released commercially — to win crowd battles.",
                    "Jamaican immigrants transplanted the sound system tradition to New York and London, laying the groundwork for hip-hop DJing.",
                    "Today, sound system events are still held weekly in Kingston and are considered a living cultural institution.",
                ]),
            JamaicaItem(title: "Ska Origins",
                description: "Ska was the upbeat, jazzy precursor to reggae born in Kingston in the late 1950s. It later ignited the UK ska revival and influenced punk rock.",
                icon: "guitars.fill", fact: "The Skatalites, formed in 1964, are considered the definitive ska band.",
                details: [
                    "Ska was born around 1959–1960 as Kingston musicians blended American R&B with Jamaican mento folk rhythms.",
                    "British bands like Madness, The Specials, and The Beat created a massive ska revival in the UK in the late 1970s–80s.",
                    "Ska's characteristic offbeat guitar strum directly evolved into the reggae 'skank' and later dancehall productions.",
                ]),
        ]
    ),
    JamaicaCategory(
        title: "Entertainment", subtitle: "Sports, nature & attractions",
        icon: "trophy.fill", color: .jInk, secondaryColor: .jInkDark,
        style: .entertainment,
        items: [
            JamaicaItem(title: "Usain Bolt",
                description: "Jamaica's living legend and the fastest human ever recorded. Bolt holds world records in the 100m (9.58s) and 200m (19.19s), earning 8 Olympic gold medals.",
                icon: "figure.run", fact: "Usain Bolt was nicknamed \"Lightning Bolt\" for his extraordinary speed.",
                details: [
                    "Bolt was born on August 21, 1986, in Sherwood Content, Trelawny, a small rural parish in Jamaica.",
                    "He set his 100m world record of 9.58 seconds at the 2009 World Athletics Championships in Berlin.",
                    "Jamaica has produced more world-class sprinters per capita than any other country in athletic history.",
                ]),
            JamaicaItem(title: "Seven Mile Beach",
                description: "Negril's Seven Mile Beach is one of the world's most stunning — crystal turquoise water, fine white sand, and legendary Caribbean sunsets at Rick's Café.",
                icon: "sun.horizon.fill", fact: "Rick's Café in Negril is famous for its sunset cliff diving tradition.",
                details: [
                    "Seven Mile Beach actually stretches 11.3 km (7 miles) of uninterrupted white sand along Jamaica's west coast.",
                    "The water clarity at Negril is exceptional — snorkelers can see over 30 metres in ideal conditions.",
                    "Rick's Café has been welcoming cliff divers and sunset watchers since 1974 and is now a bucket-list destination.",
                ]),
            JamaicaItem(title: "Blue Mountains",
                description: "A lush, mist-covered range rising to 2,256m. Home to world-famous Blue Mountain Coffee, spectacular hiking trails, and sweeping island panoramas.",
                icon: "leaf.fill", fact: "Blue Mountain Coffee is one of the most expensive coffees in the world.",
                details: [
                    "The Blue Mountains are named for the blue mist that visibly blankets them when viewed from Kingston's coast.",
                    "The range stretches 45 km across eastern Jamaica, with Blue Mountain Peak rising to 2,256m at its highest.",
                    "Blue Mountain coffee beans are hand-picked and slow-dried — the full production process takes up to six months.",
                ]),
            JamaicaItem(title: "Reggae Sumfest",
                description: "Held annually in Montego Bay, Reggae Sumfest is the world's greatest reggae festival — a week of live music, culture, and celebration drawing fans globally.",
                icon: "music.mic.fill", fact: "Reggae Sumfest attracts over 30,000 visitors to Montego Bay each year.",
                details: [
                    "Reggae Sumfest was first held in 1992 and has grown into the Caribbean's premier music festival event.",
                    "The festival spans a full week including beach parties, Dancehall Night, Reggae Night, and International Night.",
                    "Past headliners include Beenie Man, Buju Banton, Wyclef Jean, Tarrus Riley, and Chronixx.",
                ]),
            JamaicaItem(title: "Dunn's River Falls",
                description: "A terraced 55m waterfall near Ocho Rios where visitors climb slippery limestone rocks hand-in-hand. One of the Caribbean's most iconic natural wonders.",
                icon: "drop.fill", fact: "Dunn's River Falls is visited by over 1 million tourists every year.",
                details: [
                    "The falls flow directly into the Caribbean Sea — the only falls in Jamaica that do so naturally.",
                    "The terraced limestone steps are self-regenerating; the rock formation constantly rebuilds itself over time.",
                    "Climbing the falls in a hand-in-hand human chain, guided by local experts, is a signature Jamaican experience.",
                ]),
        ]
    ),
]

// MARK: - Wave Clip Shape

private struct WaveBottomShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: .zero)
        p.addLine(to: CGPoint(x: 0, y: rect.height - 32))
        p.addQuadCurve(
            to: CGPoint(x: rect.width, y: rect.height - 32),
            control: CGPoint(x: rect.width * 0.5, y: rect.height + 22)
        )
        p.addLine(to: CGPoint(x: rect.width, y: 0))
        p.closeSubpath()
        return p
    }
}

// MARK: - Card Button Style

private struct CardButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.22, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

// MARK: - Content View

struct ContentView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("Home", systemImage: "house.fill") }
        }
        .tint(.jGreen)
    }
}

// MARK: - Home View

struct HomeView: View {
    @State private var selectedCard: SelectedCard?

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                HeroHeaderView()

                VStack(spacing: 36) {
                    StatsRowView()
                    ForEach(jamaicaCategories) { category in
                        CategorySectionView(category: category, selectedCard: $selectedCard)
                    }
                }
                .padding(.vertical, 30)
                .padding(.bottom, 12)
            }
        }
        .ignoresSafeArea(edges: .top)
        .background {
            LinearGradient(
                colors: [
                    Color(red: 248/255, green: 253/255, blue: 250/255),
                    Color(red: 253/255, green: 250/255, blue: 240/255),
                ],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()
        }
        .sheet(item: $selectedCard) { card in
            DetailView(card: card)
        }
    }
}

// MARK: - Hero Header

struct HeroHeaderView: View {
    @State private var appear    = false
    @State private var floatY:   CGFloat = 0
    @State private var titleY:   CGFloat = 26
    @State private var mottoY:   CGFloat = 18
    @State private var flagScale: CGFloat = 0.15

    private let jamaicaPosition = MapCameraPosition.region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 18.15, longitude: -77.35),
            span: MKCoordinateSpan(latitudeDelta: 2.9, longitudeDelta: 4.0)
        )
    )

    var body: some View {
        ZStack {
            Map(initialPosition: jamaicaPosition, interactionModes: []) {
                Marker("Kingston", systemImage: "building.2.fill",
                       coordinate: CLLocationCoordinate2D(latitude: 17.9970, longitude: -76.7936))
                    .tint(Color.jGreen)
            }
            .mapStyle(.hybrid(elevation: .flat))
            .mapControls { }

            LinearGradient(
                colors: [.black.opacity(0.42), .black.opacity(0.08), .black.opacity(0.55)],
                startPoint: .top, endPoint: .bottom
            )

            VStack {
                HStack {
                    Text("🌴").font(.system(size: 36)).offset(y: floatY)
                    Spacer()
                    Text("☀️").font(.system(size: 28)).offset(y: -floatY * 0.7)
                }
                .padding(.horizontal, 22).padding(.top, 72)
                Spacer()
                HStack {
                    Text("🌊").font(.system(size: 26)).offset(y: -floatY * 0.5)
                    Spacer()
                    Text("🎵").font(.system(size: 24)).offset(y: floatY * 0.65)
                }
                .padding(.horizontal, 30).padding(.bottom, 88)
            }
            .opacity(appear ? 0.85 : 0)

            VStack(spacing: 11) {
                Text("🇯🇲")
                    .font(.system(size: 70))
                    .scaleEffect(flagScale)
                    .opacity(appear ? 1 : 0)
                    .shadow(color: .black.opacity(0.3), radius: 8, y: 4)
                Text("Jamaica")
                    .font(.system(size: 46, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .opacity(appear ? 1 : 0)
                    .offset(y: titleY)
                    .shadow(color: .black.opacity(0.5), radius: 6, y: 3)
                Text("OUT OF MANY, ONE PEOPLE")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.white.opacity(0.82))
                    .tracking(2.8)
                    .opacity(appear ? 1 : 0)
                    .offset(y: mottoY)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .padding(.bottom, 58)
        }
        .frame(height: 420)
        .clipShape(WaveBottomShape())
        .onAppear {
            withAnimation(.spring(response: 0.72, dampingFraction: 0.60).delay(0.05)) {
                flagScale = 1.0; appear = true
            }
            withAnimation(.spring(response: 0.52, dampingFraction: 0.72).delay(0.22)) { titleY = 0 }
            withAnimation(.spring(response: 0.52, dampingFraction: 0.72).delay(0.34)) { mottoY = 0 }
            withAnimation(.easeInOut(duration: 2.8).repeatForever(autoreverses: true).delay(0.6)) {
                floatY = 14
            }
        }
    }
}

// MARK: - Stats Row

private let statGradients: [[Color]] = [
    [.jInk,   .jInkDark],
    [.jGreen, .jGreenDark],
    [.jGold,  .jGoldDark],
    [Color(red: 0/255, green: 130/255, blue: 90/255), Color(red: 0/255, green: 80/255, blue: 55/255)],
    [.jGold,  .jGoldDark],
    [.jInk,   .jInkDark],
]

struct StatsRowView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Custom header — no icon badge, more editorial
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Jamaica at a Glance")
                        .font(.title2.bold())
                    Text("The island by the numbers")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text("🇯🇲")
                    .font(.title2)
            }
            .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Array(jamaicaStats.enumerated()), id: \.element.id) { i, stat in
                        StatCard(stat: stat, index: i,
                                 gradient: statGradients[i % statGradients.count])
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 6)
            }
        }
    }
}

private struct StatCard: View {
    let stat: JamaicaStat
    let index: Int
    let gradient: [Color]
    @State private var appeared = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Image(systemName: stat.icon)
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(.white.opacity(0.9))
                .frame(width: 40, height: 40)
                .background(Color.white.opacity(0.18))
                .clipShape(RoundedRectangle(cornerRadius: 11))

            Spacer()

            VStack(alignment: .leading, spacing: 3) {
                Text(stat.value)
                    .font(.system(size: 18, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                Text(stat.label)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.white.opacity(0.72))
            }
        }
        .padding(13)
        .frame(width: 112, height: 112)
        .background(
            LinearGradient(colors: gradient,
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: gradient[0].opacity(0.38), radius: 10, x: 0, y: 5)
        .scaleEffect(appeared ? 1 : 0.6).opacity(appeared ? 1 : 0)
        .onAppear {
            withAnimation(.spring(response: 0.42, dampingFraction: 0.6).delay(Double(index) * 0.08)) {
                appeared = true
            }
        }
    }
}

// MARK: - Category Section

struct CategorySectionView: View {
    let category: JamaicaCategory
    @Binding var selectedCard: SelectedCard?
    @State private var headerAppeared = false

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {

            // Colored category type pill
            HStack(spacing: 8) {
                Capsule()
                    .fill(category.color)
                    .frame(width: 28, height: 4)
                Text(category.title.uppercased())
                    .font(.system(size: 10, weight: .bold))
                    .tracking(2.2)
                    .foregroundStyle(category.color)
            }
            .padding(.horizontal, 20)
            .opacity(headerAppeared ? 1 : 0)
            .offset(x: headerAppeared ? 0 : -20)

            SectionHeader(icon: category.icon, title: category.title,
                          subtitle: category.subtitle,
                          color: category.color, colorDark: category.secondaryColor)
                .opacity(headerAppeared ? 1 : 0)
                .offset(x: headerAppeared ? 0 : -30)
                .onAppear {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.74)) {
                        headerAppeared = true
                    }
                }

            if category.style == .music {
                TopTracksView(accentColor: category.color)
                    .padding(.bottom, 6)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(Array(category.items.enumerated()), id: \.element.id) { i, item in
                            ItemCard(
                                item: item,
                                accentColor: category.color,
                                gradientEnd: category.secondaryColor,
                                style: category.style,
                                index: i
                            ) {
                                selectedCard = SelectedCard(
                                    item: item,
                                    accentColor: category.color,
                                    gradientEnd: category.secondaryColor,
                                    categoryTitle: category.title,
                                    style: category.style
                                )
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 6)
                }
            }
        }
    }
}

// MARK: - Top Tracks (iTunes Search API)

struct TopTracksView: View {
    let accentColor: Color
    @State private var songs: [iTunesSong] = []
    @State private var isLoading = true
    @State private var loadFailed = false

    private let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            // Header row
            HStack {
                Image(systemName: "chart.bar.fill")
                    .font(.subheadline.bold())
                    .foregroundStyle(accentColor)
                Text("Top Tracks")
                    .font(.subheadline.bold())
                    .foregroundStyle(accentColor)
                Spacer()
                Text("via iTunes")
                    .font(.system(size: 10))
                    .foregroundStyle(.white.opacity(0.3))
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 14)

            if isLoading {
                HStack(spacing: 12) {
                    ProgressView().tint(accentColor)
                    Text("Loading tracks…")
                        .font(.subheadline).foregroundStyle(.white.opacity(0.45))
                }
                .frame(maxWidth: .infinity).frame(height: 120)
            } else if loadFailed {
                VStack(spacing: 8) {
                    Image(systemName: "wifi.exclamationmark")
                        .font(.title2).foregroundStyle(.white.opacity(0.35))
                    Text("Couldn't load tracks")
                        .font(.subheadline).foregroundStyle(.white.opacity(0.35))
                }
                .frame(maxWidth: .infinity).frame(height: 120)
            } else {
                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(Array(songs.enumerated()), id: \.element.id) { i, song in
                        SongGridCard(song: song, accentColor: accentColor, index: i)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 16)
            }
        }
        .background(
            LinearGradient(colors: [.jVinyl, .jVinylMid],
                           startPoint: .top, endPoint: .bottom)
        )
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .shadow(color: accentColor.opacity(0.32), radius: 16, x: 0, y: 8)
        .padding(.horizontal, 20)
        .task { await fetchTracks() }
    }

    @MainActor
    private func fetchTracks() async {
        let query = "reggae+dancehall+jamaica"
        guard let url = URL(string:
            "https://itunes.apple.com/search?term=\(query)&media=music&entity=song&limit=25&country=US"
        ) else { isLoading = false; loadFailed = true; return }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let resp = try JSONDecoder().decode(iTunesResponse.self, from: data)
            songs = resp.results
                .filter { song in
                    guard let genre = song.primaryGenreName?.lowercased() else { return false }
                    return genre.contains("reggae") || genre.contains("dancehall")
                }
                .filter { $0.artworkUrl100 != nil }
                .prefix(6)
                .map { $0 }
        } catch {
            loadFailed = true
        }
        isLoading = false
    }
}

private struct SongGridCard: View {
    let song: iTunesSong
    let accentColor: Color
    let index: Int
    @State private var appeared = false
    @Environment(\.openURL) private var openURL

    private var artworkURL: URL? {
        guard let raw = song.artworkUrl100 else { return nil }
        return URL(string: raw.replacingOccurrences(of: "100x100bb", with: "300x300bb"))
    }

    var body: some View {
        Button {
            if let str = song.trackViewUrl, let url = URL(string: str) {
                openURL(url)
            }
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                // Square album artwork
                AsyncImage(url: artworkURL) { phase in
                    switch phase {
                    case .success(let img):
                        img.resizable().aspectRatio(contentMode: .fill)
                    case .failure:
                        Rectangle()
                            .fill(Color.white.opacity(0.08))
                            .overlay(Image(systemName: "music.note")
                                .font(.title2)
                                .foregroundStyle(.white.opacity(0.3)))
                    default:
                        Rectangle()
                            .fill(Color.white.opacity(0.08))
                            .overlay(ProgressView().tint(accentColor))
                    }
                }
                .aspectRatio(1, contentMode: .fit)
                .clipped()

                // Track info
                VStack(alignment: .leading, spacing: 4) {
                    Text(song.trackName)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    Text(song.artistName)
                        .font(.system(size: 10))
                        .foregroundStyle(.white.opacity(0.55))
                        .lineLimit(1)
                    if let genre = song.primaryGenreName {
                        Text(genre.uppercased())
                            .font(.system(size: 7, weight: .bold))
                            .tracking(0.8)
                            .foregroundStyle(accentColor.opacity(0.9))
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
            }
            .background(Color.white.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.3), radius: 6, y: 3)
        }
        .buttonStyle(.plain)
        .opacity(appeared ? 1 : 0)
        .scaleEffect(appeared ? 1 : 0.88)
        .onAppear {
            withAnimation(.spring(response: 0.48, dampingFraction: 0.74).delay(Double(index) * 0.08)) {
                appeared = true
            }
        }
    }
}

// MARK: - Section Header

private struct SectionHeader: View {
    let icon: String; let title: String; let subtitle: String
    let color: Color; let colorDark: Color

    var body: some View {
        HStack(spacing: 13) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 46, height: 46)
                .background(LinearGradient(colors: [color, colorDark],
                                           startPoint: .topLeading, endPoint: .bottomTrailing))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .shadow(color: color.opacity(0.4), radius: 6, y: 3)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.title2.bold())
                Text(subtitle).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(.horizontal, 20)
    }
}

// MARK: - Item Card (router)

private struct ItemCard: View {
    let item: JamaicaItem
    let accentColor: Color
    let gradientEnd: Color
    let style: CategoryStyle
    let index: Int
    let onTap: () -> Void

    @State private var appeared = false

    var body: some View {
        Button(action: onTap) {
            switch style {
            case .culture:       CultureCard(item: item, accentColor: accentColor)
            case .music:         MusicCard(item: item, accentColor: accentColor, gradientEnd: gradientEnd)
            case .entertainment: EntertainmentCard(item: item, accentColor: accentColor)
            }
        }
        .buttonStyle(CardButtonStyle())
        .scaleEffect(appeared ? 1 : 0.86)
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 24)
        .onAppear {
            withAnimation(.spring(response: 0.52, dampingFraction: 0.72).delay(Double(index) * 0.09)) {
                appeared = true
            }
        }
    }
}

// MARK: - Culture Card  (Editorial — white, colored left strip)

private struct CultureCard: View {
    let item: JamaicaItem
    let accentColor: Color

    var body: some View {
        HStack(spacing: 0) {
            // Colored left accent strip
            LinearGradient(colors: [accentColor, accentColor.opacity(0.5)],
                           startPoint: .top, endPoint: .bottom)
                .frame(width: 5)

            VStack(alignment: .leading, spacing: 12) {
                // Icon + title
                HStack(spacing: 10) {
                    Image(systemName: item.icon)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 34, height: 34)
                        .background(accentColor)
                        .clipShape(RoundedRectangle(cornerRadius: 9))
                    Text(item.title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }

                // Description
                Text(item.description)
                    .font(.subheadline).foregroundStyle(.secondary)
                    .lineSpacing(3).lineLimit(4)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 0)

                // Fact — green-tinted chip
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "lightbulb.fill")
                        .font(.caption2).foregroundStyle(accentColor).padding(.top, 1)
                    Text(item.fact)
                        .font(.caption).foregroundStyle(accentColor.opacity(0.8))
                        .italic().lineSpacing(2)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(accentColor.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .padding(14)
        }
        .frame(width: 262)
        .background(accentColor.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .shadow(color: accentColor.opacity(0.16), radius: 10, x: 0, y: 5)
    }
}

// MARK: - Music Card  (Concert poster — dark warm background, gold accents)

private let waveHeights: [CGFloat] = [0.35, 0.65, 1.0, 0.5, 0.8, 0.4, 0.9, 0.6, 0.3, 0.75, 1.0, 0.45, 0.7, 0.55, 0.85]

private struct MusicCard: View {
    let item: JamaicaItem
    let accentColor: Color
    let gradientEnd: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            // Dark header with gold ring icon + waveform bars
            ZStack(alignment: .bottomLeading) {
                LinearGradient(colors: [.jVinyl, .jVinylMid],
                               startPoint: .topLeading, endPoint: .bottomTrailing)

                // Waveform decoration (right side)
                HStack(alignment: .center, spacing: 3) {
                    ForEach(Array(waveHeights.enumerated()), id: \.offset) { _, h in
                        Capsule()
                            .fill(accentColor.opacity(0.25))
                            .frame(width: 3, height: 32 * h)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)
                .padding(.trailing, 14)

                // Gold ring icon + title
                VStack(alignment: .leading, spacing: 10) {
                    ZStack {
                        Circle()
                            .stroke(accentColor, lineWidth: 2.5)
                            .frame(width: 52, height: 52)
                        Image(systemName: item.icon)
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundStyle(accentColor)
                    }
                    Text(item.title)
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(16)
            }
            .frame(height: 136)
            .clipped()

            // Dark body
            VStack(alignment: .leading, spacing: 10) {
                Text(item.description)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.65))
                    .lineSpacing(3).lineLimit(4)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "lightbulb.fill")
                        .font(.caption).foregroundStyle(accentColor).padding(.top, 1)
                    Text(item.fact)
                        .font(.caption).foregroundStyle(.white.opacity(0.5))
                        .italic().lineSpacing(2)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white.opacity(0.07))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .padding(16)
            .background(Color.jVinyl)
        }
        .frame(width: 262)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .shadow(color: accentColor.opacity(0.35), radius: 14, x: 0, y: 7)
    }
}

// MARK: - Entertainment Card  (Sports bold — watermark icon, ink accents)

private struct EntertainmentCard: View {
    let item: JamaicaItem
    let accentColor: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            ZStack(alignment: .topLeading) {
                // Giant watermark icon
                Image(systemName: item.icon)
                    .font(.system(size: 88, weight: .black))
                    .foregroundStyle(accentColor.opacity(0.07))
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .offset(x: 6, y: -6)

                // Circle badge + title
                VStack(alignment: .leading, spacing: 8) {
                    Image(systemName: item.icon)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 42, height: 42)
                        .background(
                            LinearGradient(colors: [accentColor, accentColor.opacity(0.7)],
                                           startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .clipShape(Circle())

                    Text(item.title)
                        .font(.title3.bold())
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            // Thin accent divider
            Rectangle()
                .fill(accentColor.opacity(0.25))
                .frame(height: 1.5)
                .clipShape(Capsule())

            Text(item.description)
                .font(.subheadline).foregroundStyle(.secondary)
                .lineSpacing(3).lineLimit(4)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)

            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "lightbulb.fill")
                    .font(.caption).foregroundStyle(Color.jGold).padding(.top, 1)
                Text(item.fact)
                    .font(.caption).foregroundStyle(.secondary)
                    .italic().lineSpacing(2)
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .padding(16)
        .frame(width: 262)
        .background(accentColor.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .shadow(color: accentColor.opacity(0.18), radius: 10, x: 0, y: 5)
    }
}

// MARK: - Detail View (router)

struct DetailView: View {
    let card: SelectedCard

    var body: some View {
        switch card.style {
        case .culture:       CultureDetailView(card: card)
        case .music:         MusicDetailView(card: card).preferredColorScheme(.dark)
        case .entertainment: EntertainmentDetailView(card: card)
        }
    }
}

// MARK: - Culture Detail  (Magazine / editorial)

private struct CultureDetailView: View {
    let card: SelectedCard
    @Environment(\.dismiss) private var dismiss
    @State private var appeared = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {

                // Header
                ZStack(alignment: .bottomLeading) {
                    LinearGradient(colors: [card.accentColor, card.gradientEnd],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                    Circle().fill(Color.white.opacity(0.07)).frame(width: 220).offset(x: 200, y: -60)
                    Circle().fill(Color.white.opacity(0.05)).frame(width: 120).offset(x: 260, y: 60)

                    VStack(alignment: .leading, spacing: 14) {
                        Text(card.categoryTitle.uppercased())
                            .font(.system(size: 11, weight: .bold)).tracking(2.2)
                            .foregroundStyle(.white.opacity(0.75))
                            .padding(.horizontal, 12).padding(.vertical, 6)
                            .background(Color.white.opacity(0.18)).clipShape(Capsule())

                        Image(systemName: card.item.icon)
                            .font(.system(size: 44, weight: .semibold)).foregroundStyle(.white)
                            .frame(width: 78, height: 78)
                            .background(Color.white.opacity(0.18))
                            .clipShape(RoundedRectangle(cornerRadius: 22))

                        Text(card.item.title)
                            .font(.system(size: 30, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                    }
                    .padding(24).padding(.bottom, 28)
                }
                .frame(maxWidth: .infinity).frame(height: 280)

                // Body
                VStack(alignment: .leading, spacing: 28) {
                    // Editorial "about" with large text
                    VStack(alignment: .leading, spacing: 12) {
                        Label("About", systemImage: "text.alignleft")
                            .font(.headline).foregroundStyle(card.accentColor)
                        Text(card.item.description)
                            .font(.body).lineSpacing(6)
                            .foregroundStyle(.primary.opacity(0.85))
                    }

                    Divider()

                    VStack(alignment: .leading, spacing: 14) {
                        Label("Key Details", systemImage: "list.bullet")
                            .font(.headline).foregroundStyle(card.accentColor)
                        ForEach(card.item.details, id: \.self) { detail in
                            HStack(alignment: .top, spacing: 12) {
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(card.accentColor)
                                    .frame(width: 3, height: 14)
                                    .padding(.top, 4)
                                Text(detail).font(.subheadline)
                                    .foregroundStyle(.secondary).lineSpacing(3)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }

                    Divider()

                    HStack(alignment: .top, spacing: 14) {
                        Image(systemName: "lightbulb.fill").font(.title2).foregroundStyle(Color.jGold)
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Did You Know?").font(.headline)
                            Text(card.item.fact).font(.subheadline).foregroundStyle(.secondary)
                                .italic().lineSpacing(3)
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(card.accentColor.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(24)
                .opacity(appeared ? 1 : 0).offset(y: appeared ? 0 : 20)
                .onAppear {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.75).delay(0.15)) {
                        appeared = true
                    }
                }
            }
        }
        .ignoresSafeArea(edges: .top)
        .presentationDragIndicator(.visible)
        .overlay(alignment: .topTrailing) {
            Button { dismiss() } label: {
                Image(systemName: "xmark.circle.fill").font(.system(size: 30))
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(Color.white, Color.black.opacity(0.35))
            }
            .padding(.top, 16).padding(.trailing, 18)
        }
    }
}

// MARK: - Music Detail  (Dark concert poster — uses .preferredColorScheme(.dark))

private struct MusicDetailView: View {
    let card: SelectedCard
    @Environment(\.dismiss) private var dismiss
    @State private var appeared = false
    @State private var barsAnimate = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {

                // Dark header
                ZStack(alignment: .bottomLeading) {
                    LinearGradient(colors: [.jVinyl, .jVinylMid, card.accentColor.opacity(0.35)],
                                   startPoint: .top, endPoint: .bottomTrailing)

                    // Animated waveform bars
                    HStack(alignment: .center, spacing: 4) {
                        ForEach(Array(waveHeights.enumerated()), id: \.offset) { i, h in
                            Capsule()
                                .fill(card.accentColor.opacity(0.4))
                                .frame(width: 4,
                                       height: (barsAnimate ? 40 : 20) * h)
                                .animation(
                                    .easeInOut(duration: 0.5 + Double(i) * 0.06)
                                    .repeatForever(autoreverses: true),
                                    value: barsAnimate
                                )
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)
                    .padding(.trailing, 20)

                    VStack(alignment: .leading, spacing: 16) {
                        Text(card.categoryTitle.uppercased())
                            .font(.system(size: 11, weight: .bold)).tracking(2.2)
                            .foregroundStyle(card.accentColor.opacity(0.8))
                            .padding(.horizontal, 12).padding(.vertical, 6)
                            .background(card.accentColor.opacity(0.15)).clipShape(Capsule())

                        ZStack {
                            Circle().stroke(card.accentColor, lineWidth: 3).frame(width: 76, height: 76)
                            Image(systemName: card.item.icon)
                                .font(.system(size: 34, weight: .semibold))
                                .foregroundStyle(card.accentColor)
                        }

                        Text(card.item.title)
                            .font(.system(size: 30, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                    }
                    .padding(24).padding(.bottom, 28)
                }
                .frame(maxWidth: .infinity).frame(height: 300)
                .onAppear { barsAnimate = true }

                // Body (dark bg via .preferredColorScheme(.dark))
                VStack(alignment: .leading, spacing: 28) {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("About", systemImage: "music.quarternote.3")
                            .font(.headline).foregroundStyle(card.accentColor)
                        Text(card.item.description)
                            .font(.body).lineSpacing(6).foregroundStyle(.primary.opacity(0.85))
                    }

                    Divider().overlay(card.accentColor.opacity(0.3))

                    VStack(alignment: .leading, spacing: 14) {
                        Label("Track Notes", systemImage: "list.bullet")
                            .font(.headline).foregroundStyle(card.accentColor)
                        ForEach(Array(card.item.details.enumerated()), id: \.element) { i, detail in
                            HStack(alignment: .top, spacing: 14) {
                                Text("\(i + 1)")
                                    .font(.system(size: 13, weight: .black, design: .rounded))
                                    .foregroundStyle(card.accentColor)
                                    .frame(width: 26, height: 26)
                                    .background(card.accentColor.opacity(0.15))
                                    .clipShape(Circle())
                                Text(detail).font(.subheadline)
                                    .foregroundStyle(.secondary).lineSpacing(3)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }

                    Divider().overlay(card.accentColor.opacity(0.3))

                    HStack(alignment: .top, spacing: 14) {
                        Image(systemName: "lightbulb.fill").font(.title2).foregroundStyle(card.accentColor)
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Did You Know?").font(.headline).foregroundStyle(card.accentColor)
                            Text(card.item.fact).font(.subheadline)
                                .foregroundStyle(.secondary).italic().lineSpacing(3)
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(card.accentColor.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(24)
                .opacity(appeared ? 1 : 0).offset(y: appeared ? 0 : 20)
                .onAppear {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.75).delay(0.15)) {
                        appeared = true
                    }
                }
            }
        }
        .ignoresSafeArea(edges: .top)
        .presentationDragIndicator(.visible)
        .overlay(alignment: .topTrailing) {
            Button { dismiss() } label: {
                Image(systemName: "xmark.circle.fill").font(.system(size: 30))
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(card.accentColor, Color.white.opacity(0.12))
            }
            .padding(.top, 16).padding(.trailing, 18)
        }
    }
}

// MARK: - Entertainment Detail  (Sports bold — numbered stats, big watermark)

private struct EntertainmentDetailView: View {
    let card: SelectedCard
    @Environment(\.dismiss) private var dismiss
    @State private var appeared = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {

                // Header — bold with giant watermark icon
                ZStack(alignment: .bottomLeading) {
                    LinearGradient(colors: [card.accentColor, card.gradientEnd],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)

                    // Giant watermark
                    Image(systemName: card.item.icon)
                        .font(.system(size: 180, weight: .black))
                        .foregroundStyle(Color.white.opacity(0.07))
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)
                        .offset(x: 40, y: 20)

                    VStack(alignment: .leading, spacing: 14) {
                        Text(card.categoryTitle.uppercased())
                            .font(.system(size: 11, weight: .bold)).tracking(2.2)
                            .foregroundStyle(.white.opacity(0.75))
                            .padding(.horizontal, 12).padding(.vertical, 6)
                            .background(Color.white.opacity(0.18)).clipShape(Capsule())

                        Image(systemName: card.item.icon)
                            .font(.system(size: 44, weight: .semibold)).foregroundStyle(.white)
                            .frame(width: 78, height: 78)
                            .background(Color.white.opacity(0.18))
                            .clipShape(Circle())

                        Text(card.item.title)
                            .font(.system(size: 30, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                    }
                    .padding(24).padding(.bottom, 28)
                }
                .frame(maxWidth: .infinity).frame(height: 300)
                .clipped()

                // Body
                VStack(alignment: .leading, spacing: 28) {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("About", systemImage: "text.alignleft")
                            .font(.headline).foregroundStyle(card.accentColor)
                        Text(card.item.description)
                            .font(.body).lineSpacing(6).foregroundStyle(.primary.opacity(0.85))
                    }

                    Divider()

                    // Stats-style numbered list
                    VStack(alignment: .leading, spacing: 16) {
                        Label("Key Stats", systemImage: "chart.bar.fill")
                            .font(.headline).foregroundStyle(card.accentColor)
                        ForEach(Array(card.item.details.enumerated()), id: \.element) { i, detail in
                            HStack(alignment: .top, spacing: 0) {
                                Text("\(i + 1)")
                                    .font(.system(size: 22, weight: .black, design: .rounded))
                                    .foregroundStyle(card.accentColor.opacity(0.25))
                                    .frame(width: 36)
                                VStack(alignment: .leading, spacing: 2) {
                                    Rectangle()
                                        .fill(card.accentColor.opacity(0.35))
                                        .frame(height: 1.5).clipShape(Capsule())
                                    Text(detail).font(.subheadline)
                                        .foregroundStyle(.secondary).lineSpacing(3)
                                        .fixedSize(horizontal: false, vertical: true)
                                        .padding(.top, 6)
                                }
                            }
                        }
                    }

                    Divider()

                    HStack(alignment: .top, spacing: 14) {
                        Image(systemName: "lightbulb.fill").font(.title2).foregroundStyle(Color.jGold)
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Did You Know?").font(.headline)
                            Text(card.item.fact).font(.subheadline).foregroundStyle(.secondary)
                                .italic().lineSpacing(3)
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(24)
                .opacity(appeared ? 1 : 0).offset(y: appeared ? 0 : 20)
                .onAppear {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.75).delay(0.15)) {
                        appeared = true
                    }
                }
            }
        }
        .ignoresSafeArea(edges: .top)
        .presentationDragIndicator(.visible)
        .overlay(alignment: .topTrailing) {
            Button { dismiss() } label: {
                Image(systemName: "xmark.circle.fill").font(.system(size: 30))
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(Color.white, Color.black.opacity(0.35))
            }
            .padding(.top, 16).padding(.trailing, 18)
        }
    }
}

// MARK: - Previews

#Preview("Home") { ContentView() }

#Preview("Culture Detail") {
    DetailView(card: SelectedCard(
        item: jamaicaCategories[0].items[2],
        accentColor: .jGreen, gradientEnd: .jGreenDark,
        categoryTitle: "Culture", style: .culture
    ))
}

#Preview("Music Detail") {
    DetailView(card: SelectedCard(
        item: jamaicaCategories[1].items[1],
        accentColor: .jGold, gradientEnd: .jGoldDark,
        categoryTitle: "Music", style: .music
    ))
}

#Preview("Entertainment Detail") {
    DetailView(card: SelectedCard(
        item: jamaicaCategories[2].items[0],
        accentColor: .jInk, gradientEnd: .jInkDark,
        categoryTitle: "Entertainment", style: .entertainment
    ))
}
