import SwiftUI
import UniformTypeIdentifiers

private enum KertoCardsPalette {
    static let background = Color(red: 0.035, green: 0.032, blue: 0.025)
    static let panel = Color(red: 0.09, green: 0.08, blue: 0.06)
    static let gold = Color(red: 0.83, green: 0.68, blue: 0.22)
    static let muted = Color.white.opacity(0.62)
}

private struct KertoCardProject: Codable, Identifiable, Equatable {
    var id: UUID
    var name: String
    var style: Int
    var createdAt: Date

    static func make(name: String, style: Int = 0) -> KertoCardProject {
        .init(id: UUID(), name: name, style: style, createdAt: .now)
    }
}

private struct KertoProjectsDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var projects: [KertoCardProject]

    init(projects: [KertoCardProject]) { self.projects = projects }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents, data.count <= 2_000_000 else {
            throw CocoaError(.fileReadCorruptFile)
        }
        let decoded = try JSONDecoder().decode([KertoCardProject].self, from: data)
        guard decoded.count <= 500,
              decoded.allSatisfy({ !$0.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }) else {
            throw CocoaError(.fileReadCorruptFile)
        }
        projects = decoded
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return FileWrapper(regularFileWithContents: try encoder.encode(projects))
    }
}

struct KertoCardsView: View {
    @AppStorage("kerto_card_projects_v2") private var storedProjects = ""
    @State private var projects: [KertoCardProject] = []
    @State private var selectedID: UUID?
    @State private var searchText = ""
    @State private var showingNewProject = false
    @State private var newName = ""
    @State private var showingRename = false
    @State private var renameName = ""
    @State private var renameID: UUID?
    @State private var showingExporter = false
    @State private var showingImporter = false
    @State private var showingDeleteConfirmation = false
    @State private var deleteID: UUID?
    @State private var showBack = false
    @State private var zoom = 1.0
    @State private var statusMessage: String?

    private var selected: KertoCardProject? { projects.first { $0.id == selectedID } }
    private var filteredProjects: [KertoCardProject] {
        let sorted = projects.sorted { $0.createdAt > $1.createdAt }
        guard !searchText.isEmpty else { return sorted }
        return sorted.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                searchField
                actionBar
                if let statusMessage {
                    Label(statusMessage, systemImage: "info.circle")
                        .font(.caption)
                        .foregroundStyle(KertoCardsPalette.gold)
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(KertoCardsPalette.panel, in: RoundedRectangle(cornerRadius: 10))
                }
                if filteredProjects.isEmpty {
                    emptyState
                } else {
                    LazyVStack(spacing: 11) {
                        ForEach(filteredProjects) { project in
                            projectRow(project)
                        }
                    }
                }
                if let selected {
                    detailPanel(selected)
                }
                Text("Ukladanie: lokálne v tomto iPhone. JSON export/import umožňuje preniesť zoznam projektov medzi zariadeniami.")
                    .font(.caption2)
                    .foregroundStyle(KertoCardsPalette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(16)
        }
        .background(KertoCardsPalette.background.ignoresSafeArea())
        .navigationTitle("Moje karty")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: loadProjects)
        .onChange(of: projects) { _, value in persist(value) }
        .fileExporter(isPresented: $showingExporter,
                      document: KertoProjectsDocument(projects: projects),
                      contentType: .json,
                      defaultFilename: "kerto-card-projects") { result in
            statusMessage = result.isSuccess ? "Export projektov je dokončený." : "Export sa nepodaril."
        }
        .fileImporter(isPresented: $showingImporter, allowedContentTypes: [.json], allowsMultipleSelection: false) { result in
            importProjects(result)
        }
        .alert("Nový projekt", isPresented: $showingNewProject) {
            TextField("Názov projektu", text: $newName)
            Button("Zrušiť", role: .cancel) { }
            Button("Vytvoriť") { createProject() }
        } message: {
            Text("Pomenuj nový projekt karty.")
        }
        .alert("Premenovať kartu", isPresented: $showingRename) {
            TextField("Názov projektu", text: $renameName)
            Button("Zrušiť", role: .cancel) { renameID = nil }
            Button("Uložiť") { renameProject() }
        }
        .confirmationDialog("Vymazať tento projekt?", isPresented: $showingDeleteConfirmation, titleVisibility: .visible) {
            Button("Vymazať projekt", role: .destructive) { confirmDelete() }
            Button("Zrušiť", role: .cancel) { deleteID = nil }
        }
        .tint(KertoCardsPalette.gold)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text("KERTO CARD / WORKSPACE")
                .font(.caption2.weight(.bold))
                .tracking(2)
                .foregroundStyle(KertoCardsPalette.gold)
            Text("Moje karty")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)
            Text("Vytváraj a spravuj svoje kartové projekty. Vyber projekt a prezri si prednú aj zadnú stranu.")
                .font(.subheadline)
                .foregroundStyle(KertoCardsPalette.muted)
        }
        .padding(.vertical, 5)
    }

    private var searchField: some View {
        HStack(spacing: 9) {
            Image(systemName: "magnifyingglass").foregroundStyle(KertoCardsPalette.muted)
            TextField("Hľadať projekty", text: $searchText)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .foregroundStyle(.white)
        }
        .padding(12)
        .background(KertoCardsPalette.panel, in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(.white.opacity(0.09), lineWidth: 1))
    }

    private var actionBar: some View {
        HStack(spacing: 8) {
            Label("\(projects.count)", systemImage: "square.stack.3d.up")
                .font(.caption.weight(.semibold))
                .foregroundStyle(KertoCardsPalette.muted)
            Spacer(minLength: 4)
            Button { showingImporter = true } label: {
                Image(systemName: "square.and.arrow.down")
            }
            .accessibilityLabel("Importovať projekty")
            .buttonStyle(.bordered)
            Button { showingExporter = true } label: {
                Image(systemName: "square.and.arrow.up")
            }
            .accessibilityLabel("Exportovať projekty")
            .buttonStyle(.bordered)
            Button {
                newName = ""
                showingNewProject = true
            } label: {
                Label("Nový", systemImage: "plus").font(.caption.weight(.bold))
            }
            .buttonStyle(.borderedProminent)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "rectangle.stack.badge.plus")
                .font(.system(size: 38))
                .foregroundStyle(KertoCardsPalette.gold)
            Text(searchText.isEmpty ? "Zatiaľ nemáš žiadne karty" : "Nenašli sa žiadne projekty")
                .font(.headline)
                .foregroundStyle(.white)
            Text(searchText.isEmpty ? "Vytvor prvý projekt a ulož si ho do svojej knižnice." : "Skús zmeniť hľadaný názov.")
                .font(.caption)
                .foregroundStyle(KertoCardsPalette.muted)
                .multilineTextAlignment(.center)
            if searchText.isEmpty {
                Button("Vytvoriť prvú kartu") { newName = ""; showingNewProject = true }
                    .buttonStyle(.borderedProminent)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 36)
        .padding(.horizontal, 18)
        .background(KertoCardsPalette.panel, in: RoundedRectangle(cornerRadius: 18))
    }

    private func projectRow(_ project: KertoCardProject) -> some View {
        Button {
            selectedID = project.id
            showBack = false
            zoom = 1
        } label: {
            VStack(alignment: .leading, spacing: 9) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(project.name)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                        Text(project.createdAt.formatted(date: .abbreviated, time: .omitted))
                            .font(.caption2)
                            .foregroundStyle(KertoCardsPalette.muted)
                    }
                    Spacer()
                    Image(systemName: selectedID == project.id ? "checkmark.circle.fill" : "chevron.right")
                        .foregroundStyle(KertoCardsPalette.gold)
                }
                KertoCardArtwork(project: project, isBack: false)
                    .aspectRatio(1.586, contentMode: .fit)
            }
            .padding(12)
            .background(KertoCardsPalette.panel, in: RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(selectedID == project.id ? KertoCardsPalette.gold : .white.opacity(0.09), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button { duplicate(project) } label: { Label("Duplikovať", systemImage: "plus.square.on.square") }
            Button {
                renameID = project.id
                renameName = project.name
                showingRename = true
            } label: { Label("Premenovať", systemImage: "pencil") }
            Button(role: .destructive) {
                deleteID = project.id
                showingDeleteConfirmation = true
            } label: { Label("Vymazať", systemImage: "trash") }
        }
    }

    private func detailPanel(_ project: KertoCardProject) -> some View {
        VStack(alignment: .leading, spacing: 13) {
            Text("NÁHĽAD PROJEKTU")
                .font(.caption.weight(.bold))
                .tracking(1.5)
                .foregroundStyle(KertoCardsPalette.gold)
            Picker("Strana karty", selection: $showBack) {
                Text("Predná").tag(false)
                Text("Zadná").tag(true)
            }
            .pickerStyle(.segmented)
            KertoCardArtwork(project: project, isBack: showBack)
                .scaleEffect(zoom)
                .frame(height: 210)
                .clipped()
                .background(.black, in: RoundedRectangle(cornerRadius: 15))
            HStack {
                Text("Priblíženie")
                    .font(.caption)
                    .foregroundStyle(KertoCardsPalette.muted)
                Spacer()
                Text("\(zoom, specifier: "%.1f")×")
                    .font(.caption.monospacedDigit().bold())
                    .foregroundStyle(KertoCardsPalette.gold)
            }
            Slider(value: $zoom, in: 0.7...2.5, step: 0.1)
            HStack {
                Button { duplicate(project) } label: { Label("Duplikovať", systemImage: "plus.square.on.square") }
                Spacer()
                Button(role: .destructive) {
                    deleteID = project.id
                    showingDeleteConfirmation = true
                } label: { Label("Vymazať", systemImage: "trash") }
            }
            .font(.caption.weight(.semibold))
        }
        .padding(15)
        .background(KertoCardsPalette.panel, in: RoundedRectangle(cornerRadius: 17))
    }

    private func loadProjects() {
        guard !storedProjects.isEmpty,
              let data = storedProjects.data(using: .utf8),
              let decoded = try? JSONDecoder().decode([KertoCardProject].self, from: data) else { return }
        projects = Array(decoded.prefix(500))
        if selectedID == nil { selectedID = projects.first?.id }
    }

    private func persist(_ value: [KertoCardProject]) {
        guard let data = try? JSONEncoder().encode(value),
              let string = String(data: data, encoding: .utf8) else { return }
        storedProjects = string
    }

    private func createProject() {
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, projects.count < 500 else {
            statusMessage = projects.count >= 500 ? "Dosiahol si limit 500 projektov." : "Zadaj názov projektu."
            return
        }
        let project = KertoCardProject.make(name: String(trimmed.prefix(80)), style: projects.count % 3)
        projects.insert(project, at: 0)
        selectedID = project.id
        statusMessage = "Projekt bol vytvorený."
    }

    private func renameProject() {
        guard let id = renameID,
              let index = projects.firstIndex(where: { $0.id == id }) else { return }
        let trimmed = renameName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { statusMessage = "Názov nemôže byť prázdny."; return }
        projects[index].name = String(trimmed.prefix(80))
        renameID = nil
        statusMessage = "Názov projektu bol zmenený."
    }

    private func duplicate(_ project: KertoCardProject) {
        guard projects.count < 500 else { statusMessage = "Dosiahol si limit 500 projektov."; return }
        var copy = KertoCardProject.make(name: String((project.name + " – kópia").prefix(80)), style: project.style)
        copy.createdAt = .now
        projects.insert(copy, at: 0)
        selectedID = copy.id
        statusMessage = "Projekt bol duplikovaný."
    }

    private func delete(_ project: KertoCardProject) {
        deleteID = project.id
        showingDeleteConfirmation = true
    }

    private func confirmDelete() {
        guard let id = deleteID else { return }
        projects.removeAll { $0.id == id }
        if selectedID == id { selectedID = projects.first?.id }
        deleteID = nil
        statusMessage = "Projekt bol vymazaný."
    }

    private func importProjects(_ result: Result<[URL], Error>) {
        do {
            guard let url = try result.get().first else { return }
            let hasAccess = url.startAccessingSecurityScopedResource()
            defer { if hasAccess { url.stopAccessingSecurityScopedResource() } }
            let data = try Data(contentsOf: url)
            guard data.count <= 2_000_000 else { statusMessage = "Súbor prekračuje limit 2 MB."; return }
            let incoming = try JSONDecoder().decode([KertoCardProject].self, from: data)
            guard !incoming.isEmpty, incoming.count <= 500,
                  incoming.allSatisfy({ !$0.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }) else {
                statusMessage = "Súbor neobsahuje platné KERTO projekty."
                return
            }
            var ids = Set(projects.map(\.id))
            let safe = incoming.prefix(max(0, 500 - projects.count)).map { item -> KertoCardProject in
                var copy = item
                if ids.contains(copy.id) { copy.id = UUID() }
                ids.insert(copy.id)
                copy.name = String(copy.name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
                copy.style = min(max(copy.style, 0), 2)
                return copy
            }
            projects.insert(contentsOf: safe, at: 0)
            selectedID = safe.first?.id ?? selectedID
            statusMessage = "Importovaných projektov: \(safe.count)."
        } catch {
            statusMessage = "Import sa nepodaril. Skontroluj JSON súbor."
        }
    }
}

private struct KertoCardArtwork: View {
    let project: KertoCardProject
    let isBack: Bool

    private var palettes: [[Color]] {
        [
            [Color(red: 0.08, green: 0.07, blue: 0.05), Color(red: 0.42, green: 0.29, blue: 0.10), Color(red: 0.08, green: 0.08, blue: 0.07)],
            [Color(red: 0.05, green: 0.13, blue: 0.15), Color(red: 0.10, green: 0.35, blue: 0.34), Color(red: 0.03, green: 0.08, blue: 0.09)],
            [Color(red: 0.15, green: 0.10, blue: 0.20), Color(red: 0.38, green: 0.24, blue: 0.42), Color(red: 0.07, green: 0.05, blue: 0.10)]
        ]
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                LinearGradient(colors: palettes[project.style % palettes.count], startPoint: .topLeading, endPoint: .bottomTrailing)
                Circle()
                    .fill(KertoCardsPalette.gold.opacity(0.18))
                    .frame(width: geometry.size.width * 0.48)
                    .blur(radius: 18)
                    .offset(x: geometry.size.width * 0.35, y: -geometry.size.height * 0.35)
                RoundedRectangle(cornerRadius: 12)
                    .stroke(LinearGradient(colors: [KertoCardsPalette.gold.opacity(0.85), .white.opacity(0.15), KertoCardsPalette.gold.opacity(0.45)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
                    .padding(5)
                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Text("KERTO")
                            .font(.system(size: max(8, geometry.size.width * 0.035), weight: .black, design: .rounded))
                            .tracking(2)
                        Spacer()
                        Image(systemName: "sparkle")
                            .font(.system(size: max(9, geometry.size.width * 0.04)))
                    }
                    Spacer()
                    if isBack {
                        Text("ČLENSKÁ KARTA")
                            .font(.system(size: max(8, geometry.size.width * 0.027), weight: .bold))
                            .tracking(1.5)
                        Text("ID  ••••  ••••")
                            .font(.system(size: max(7, geometry.size.width * 0.022), design: .monospaced))
                            .foregroundStyle(.white.opacity(0.72))
                            .padding(.top, 4)
                    } else {
                        Text(project.name.uppercased())
                            .font(.system(size: max(10, geometry.size.width * 0.045), weight: .bold, design: .rounded))
                            .lineLimit(1)
                            .minimumScaleFactor(0.55)
                        Text("MEMBERSHIP  /  PREMIUM")
                            .font(.system(size: max(6, geometry.size.width * 0.018), weight: .medium))
                            .tracking(1.4)
                            .foregroundStyle(.white.opacity(0.65))
                            .padding(.top, 4)
                    }
                    Spacer()
                    HStack {
                        Text(isBack ? "WWW.KERTO.CARD" : "K")
                            .font(.system(size: max(7, geometry.size.width * 0.022), weight: .bold))
                        Spacer()
                        Text("CR80  •  85.6 × 54 MM")
                            .font(.system(size: max(6, geometry.size.width * 0.016), weight: .medium, design: .monospaced))
                            .foregroundStyle(.white.opacity(0.55))
                    }
                }
                .foregroundStyle(Color.white.opacity(0.94))
                .padding(geometry.size.width * 0.055)
            }
            .clipShape(RoundedRectangle(cornerRadius: 13))
            .shadow(color: .black.opacity(0.4), radius: 12, y: 7)
        }
        .clipShape(RoundedRectangle(cornerRadius: 13))
        .accessibilityLabel("\(project.name), \(isBack ? "zadná" : "predná") strana karty")
    }
}

private extension Result where Success == Void {
    var isSuccess: Bool {
        if case .success = self { return true }
        return false
    }
}
