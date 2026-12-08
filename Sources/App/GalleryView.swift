import SwiftUI
import UniformTypeIdentifiers

/// Main window: the widget collection laid out like a curated desktop, plus a
/// "make it yours" inspector for the data the widgets show.
struct GalleryView: View {
    @AppStorage("themeID", store: MoodStore.defaults) private var themeID = MoodTheme.latte.id
    @State private var data = BoardData()
    @State private var showInspector = true

    private var theme: MoodTheme { MoodTheme.named(themeID) }

    var body: some View {
        ScrollView([.vertical, .horizontal]) {
            VStack(alignment: .leading, spacing: 30) {
                header
                BoardLayout(theme: theme, data: data)
                footer
            }
            .padding(.horizontal, 48)
            .padding(.top, 44)
            .padding(.bottom, 40)
        }
        .background(Wallpaper(theme: theme).ignoresSafeArea())
        .preferredColorScheme(theme.isDark ? .dark : .light)
        .animation(.easeInOut(duration: 0.35), value: themeID)
        .inspector(isPresented: $showInspector) {
            InspectorView(theme: theme, onChange: reload)
                .inspectorColumnWidth(min: 260, ideal: 290, max: 340)
        }
        .toolbar {
            ToolbarItem {
                Button { showInspector.toggle() } label: { Label("Make it yours", systemImage: "slider.horizontal.3") }
            }
        }
        .task { await refreshWeather() }
        .onReceive(NotificationCenter.default.publisher(for: UserDefaults.didChangeNotification)) { _ in
            reload()
        }
        .onChange(of: themeID) { MoodStore.reloadWidgets() }
    }

    private var header: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Moodboard")
                    .font(MoodFont.serif(40, weight: .light))
                    .foregroundStyle(theme.ink)
                Text("little widgets for a softer desktop")
                    .font(MoodFont.hand(18))
                    .foregroundStyle(theme.accent)
            }
            Spacer(minLength: 40)
            HStack(spacing: 14) {
                ForEach(MoodTheme.all) { t in
                    ThemeChip(theme: t, selected: t.id == themeID) { themeID = t.id }
                }
            }
        }
        .frame(width: 364 * 3 + 22 * 2)
    }

    private var footer: some View {
        HStack(spacing: 8) {
            Sparkle().fill(theme.accent).frame(width: 10, height: 10)
            Text("Right-click your desktop → Edit Widgets… → Moodboard to add these. Each widget can have its own mood.")
                .font(MoodFont.label(12))
                .foregroundStyle(theme.inkSoft)
        }
    }

    private func reload() {
        let weather = data.weather
        data = BoardData()
        data.weather = weather
    }

    private func refreshWeather() async {
        data.weather = await WeatherService.fetch(MoodStore.place)
    }
}

struct ThemeChip: View {
    let theme: MoodTheme
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                ZStack {
                    Circle().fill(LinearGradient(colors: [theme.paper, theme.accentSoft], startPoint: .top, endPoint: .bottom))
                    Circle().fill(theme.accent).frame(width: 14, height: 14).offset(x: 8, y: 8)
                }
                .frame(width: 40, height: 40)
                .overlay(Circle().strokeBorder(selected ? theme.accent : Color.black.opacity(0.08), lineWidth: selected ? 2 : 0.5).padding(-4))
                .shadow(color: .black.opacity(0.1), radius: 4, y: 2)
                Text(theme.name.lowercased())
                    .font(MoodFont.label(10.5, weight: selected ? .semibold : .regular))
                    .foregroundStyle(Color.primary.opacity(selected ? 0.85 : 0.55))
            }
            .padding(.horizontal, 4)
        }
        .buttonStyle(.plain)
        .help(theme.blurb)
    }
}

// MARK: - Inspector

struct InspectorView: View {
    let theme: MoodTheme
    let onChange: () -> Void

    @State private var todos = MoodStore.todos
    @State private var newTodo = ""
    @State private var countdown = MoodStore.countdown
    @State private var city = MoodStore.place.name
    @State private var cityStatus = ""
    @State private var photoCount = PhotoStore.photoURLs().count

    var body: some View {
        Form {
            Section("Memories") {
                LabeledContent("Photos", value: photoCount == 0 ? "using dreamy placeholders" : "\(photoCount) added")
                HStack {
                    Button("Add photos…", action: addPhotos)
                    if photoCount > 0 {
                        Button("Clear", role: .destructive) {
                            PhotoStore.removeAll(); photoCount = 0; changed()
                        }
                    }
                }
            }

            Section("Today's little things") {
                ForEach($todos) { $item in
                    HStack {
                        Toggle("", isOn: $item.done).labelsHidden().toggleStyle(.checkbox)
                        TextField("", text: $item.title).textFieldStyle(.plain)
                        Button { todos.removeAll { $0.id == item.id } } label: {
                            Image(systemName: "minus.circle")
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(.secondary)
                    }
                }
                TextField("add a little thing…", text: $newTodo)
                    .onSubmit {
                        let t = newTodo.trimmingCharacters(in: .whitespaces)
                        guard !t.isEmpty else { return }
                        todos.append(TodoItem(title: t)); newTodo = ""
                    }
            }
            .onChange(of: todos) { MoodStore.todos = todos; changed() }

            Section("Looking forward to") {
                TextField("Title", text: $countdown.title)
                DatePicker("Date", selection: $countdown.date, displayedComponents: .date)
                TextField("Emoji", text: $countdown.emoji)
            }
            .onChange(of: countdown) { MoodStore.countdown = countdown; changed() }

            Section("Cloud diary") {
                HStack {
                    TextField("City", text: $city).onSubmit(searchCity)
                    Button("Set", action: searchCity)
                }
                if !cityStatus.isEmpty {
                    Text(cityStatus).font(.caption).foregroundStyle(.secondary)
                }
            }

            Section {
                Button("Reset today's rituals") {
                    MoodStore.waterGlasses = 0
                    for r in Ritual.allCases where MoodStore.ritualDone(r) { MoodStore.toggleRitual(r) }
                    changed()
                }
            }
        }
        .formStyle(.grouped)
    }

    private func changed() {
        MoodStore.reloadWidgets()
        onChange()
    }

    private func addPhotos() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = false
        panel.allowedContentTypes = [.image]
        panel.message = "Pick a few favourite photos for your polaroids"
        guard panel.runModal() == .OK else { return }
        for url in panel.urls { PhotoStore.add(from: url) }
        photoCount = PhotoStore.photoURLs().count
        changed()
    }

    private func searchCity() {
        let query = city
        cityStatus = "looking…"
        Task {
            if let place = await WeatherService.search(query) {
                MoodStore.place = place
                city = place.name
                cityStatus = "set to \(place.name)"
                changed()
            } else {
                cityStatus = "couldn't find that city"
            }
        }
    }
}
