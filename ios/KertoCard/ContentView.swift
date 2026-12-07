import SwiftUI
import UIKit
import WebKit
import UniformTypeIdentifiers

private enum KertoPalette {
    static let background = Color(red: 0.035, green: 0.032, blue: 0.025)
    static let panel = Color(red: 0.09, green: 0.08, blue: 0.06)
    static let gold = Color(red: 0.83, green: 0.68, blue: 0.22)
    static let muted = Color.white.opacity(0.62)
}

private struct KertoBrandMark: View {
    var compact = false

    var body: some View {
        HStack(spacing: compact ? 7 : 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 4)
                    .stroke(KertoPalette.gold.opacity(0.55), lineWidth: 1.2)
                    .frame(width: compact ? 17 : 23, height: compact ? 22 : 29)
                    .rotationEffect(.degrees(-12))
                    .offset(x: -3, y: 1)
                RoundedRectangle(cornerRadius: 4)
                    .fill(LinearGradient(colors: [KertoPalette.gold, Color(red: 0.48, green: 0.34, blue: 0.12)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: compact ? 17 : 23, height: compact ? 22 : 29)
                    .overlay {
                        Image(systemName: "sparkle")
                            .font(.system(size: compact ? 7 : 9, weight: .bold))
                            .foregroundStyle(.black)
                    }
                    .rotationEffect(.degrees(8))
                    .offset(x: 3, y: -1)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text("KERTO")
                    .font(.system(size: compact ? 12 : 16, weight: .black, design: .rounded))
                    .tracking(compact ? 1.3 : 2)
                Text("CARD")
                    .font(.system(size: compact ? 6 : 8, weight: .bold, design: .rounded))
                    .tracking(compact ? 2.2 : 3)
            }
            .foregroundStyle(KertoPalette.gold)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("KERTO CARD")
    }
}

private enum KertoModule: String, CaseIterable, Identifiable {
    case cards = "Moje karty"
    case hologram = "Holographic Studio"
    case printer = "Zebra Printer"
    case assistant = "KERTO AI"
    case library = "Library"
    case security = "Security"
    case settings = "Nastavenia"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .cards: return "creditcard"
        case .hologram: return "sparkles"
        case .printer: return "printer"
        case .assistant: return "waveform"
        case .library: return "square.grid.2x2"
        case .security: return "lock.shield"
        case .settings: return "gearshape"
        }
    }

    var subtitle: String {
        switch self {
        case .cards: return "Profily, členské a klubové karty"
        case .hologram: return "Vrstvy, fólie, masky a efekty"
        case .printer: return "Tlačové profily a Zebra ZC300"
        case .assistant: return "Textový a hlasový pomocník"
        case .library: return "Šablóny, projekty a materiály"
        case .security: return "Face ID a ochrana aplikácie"
        case .settings: return "Nastavenie pracovného priestoru"
        }
    }
}

struct ContentView: View {
    @EnvironmentObject private var security: AppSecurity
    @State private var showingNFCReader = false

    var body: some View {
        ZStack {
            KertoPalette.background.ignoresSafeArea()
            NavigationStack {
                KertoHomeView(showingNFCReader: $showingNFCReader)
            }
            .tint(KertoPalette.gold)

            if security.isLocked {
                lockView
                    .transition(.opacity)
                    .zIndex(10)
            }
        }
        .sheet(isPresented: $showingNFCReader) {
            NFCReaderView()
        }
        .animation(.easeInOut(duration: 0.2), value: security.isLocked)
        .preferredColorScheme(.dark)
    }

    private var lockView: some View {
        VStack(spacing: 18) {
            Text("KERTO CARD")
                .font(.system(size: 27, weight: .black, design: .rounded))
                .tracking(2)
                .foregroundStyle(KertoPalette.gold)
            Image(systemName: "lock.fill")
                .font(.system(size: 34))
                .foregroundStyle(KertoPalette.gold)
            Text("Aplikácia je zamknutá")
                .foregroundStyle(.white.opacity(0.75))
            Button("Odomknúť pomocou Face ID alebo kódu") {
                Task { await security.authenticate() }
            }
            .buttonStyle(.borderedProminent)
            .tint(KertoPalette.gold)
            if let message = security.message {
                Text(message).font(.footnote).foregroundStyle(.red)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.black.opacity(0.98))
    }
}

private struct KertoHomeView: View {
    @Binding var showingNFCReader: Bool

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 9), count: 3)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                header
                studioEntry
                Text("PRACOVNÝ PRIESTOR")
                    .font(.caption.weight(.bold))
                    .tracking(1.8)
                    .foregroundStyle(KertoPalette.gold)
                LazyVGrid(columns: columns, spacing: 10) {
                    NavigationLink { KertoStudioView() } label: {
                        ModuleTile(title: "KERTO Studio", subtitle: "Editor kariet", symbol: "pencil.tip.crop.circle")
                    }.buttonStyle(.plain)

                    NavigationLink { KertoModuleView(module: .cards) } label: {
                        ModuleTile(title: "Moje karty", subtitle: "Správa a projekty", symbol: "rectangle.stack")
                    }.buttonStyle(.plain)

                    Button { showingNFCReader = true } label: {
                        ModuleTile(title: "Scan & NFC", subtitle: "Čítanie čipov", symbol: "wave.3.right")
                    }.buttonStyle(.plain)

                    ForEach([KertoModule.hologram, .printer, .assistant, .library, .security, .settings]) { module in
                        NavigationLink { KertoModuleView(module: module) } label: {
                            ModuleTile(title: module.rawValue, subtitle: module.subtitle, symbol: module.symbol)
                        }.buttonStyle(.plain)
                    }
                }
                footer
            }
            .padding(.horizontal, 18)
            .padding(.top, 14)
            .padding(.bottom, 28)
        }
        .background(KertoPalette.background)
        .toolbar(.hidden, for: .navigationBar)
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 7) {
                KertoBrandMark()
                Text("BLACK & GOLD CREATIVE WORKSPACE")
                    .font(.system(size: 8, weight: .bold))
                    .tracking(1.5)
                    .foregroundStyle(KertoPalette.muted)
            }
            Spacer()
            Image(systemName: "circle.hexagongrid.fill")
                .font(.system(size: 27))
                .foregroundStyle(KertoPalette.gold)
                .padding(12)
                .background(KertoPalette.panel, in: Circle())
                .overlay(Circle().stroke(KertoPalette.gold.opacity(0.35), lineWidth: 1))
        }
        .padding(.vertical, 8)
    }

    private var studioEntry: some View {
        NavigationLink {
            KertoStudioView()
        } label: {
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 22)
                    .fill(LinearGradient(colors: [Color(red: 0.24, green: 0.19, blue: 0.08), KertoPalette.panel, .black], startPoint: .topLeading, endPoint: .bottomTrailing))
                VStack(alignment: .leading, spacing: 9) {
                    KertoBrandMark()
                    .padding(.bottom, 3)
                    Text("OTVORIŤ GRAFICKÉ ŠTÚDIO")
                        .font(.caption.weight(.bold))
                        .tracking(1.3)
                        .foregroundStyle(KertoPalette.gold)
                    Text("Navrhuj. Upravuj. Vytváraj.")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.white)
                    Text("Pokračuj v existujúcom KERTO editore")
                        .font(.footnote)
                        .foregroundStyle(KertoPalette.muted)
                }
                .padding(20)
                Image(systemName: "arrow.up.right")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(KertoPalette.gold)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .padding(20)
            }
            .frame(height: 184)
            .overlay(RoundedRectangle(cornerRadius: 22).stroke(KertoPalette.gold.opacity(0.38), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 6) {
            KertoBrandMark(compact: true)
            Text("Natívny základ aplikácie. Niektoré moduly sa budú pripájať postupne; ich stav je označený priamo v aplikácii.")
                .font(.caption)
                .foregroundStyle(KertoPalette.muted)
        }
        .padding(.top, 5)
    }
}

private struct ModuleTile: View {
    let title: String
    let subtitle: String
    let symbol: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 23, weight: .medium))
                .foregroundStyle(KertoPalette.gold)
                .frame(height: 28)
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(subtitle)
                .font(.caption)
                .foregroundStyle(KertoPalette.muted)
                .multilineTextAlignment(.leading)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, minHeight: 108, alignment: .leading)
        .padding(9)
        .background(LinearGradient(colors: [Color(red: 0.12, green: 0.10, blue: 0.065), KertoPalette.panel, .black], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 17))
        .overlay(RoundedRectangle(cornerRadius: 17).stroke(KertoPalette.gold.opacity(0.20), lineWidth: 0.8))
        .contentShape(RoundedRectangle(cornerRadius: 17))
    }
}

private struct KertoStudioView: View {
    private var appURL: URL? {
        guard let raw = Bundle.main.object(forInfoDictionaryKey: "KERTO_WEB_APP_URL") as? String,
              let url = URL(string: raw), url.scheme == "https", url.host != nil else { return nil }
        return url
    }

    var body: some View {
        Group {
            if let appURL {
                StudioWebView(url: appURL)
                    .ignoresSafeArea(edges: .bottom)
            } else {
                ContentUnavailableView("Štúdio nie je nakonfigurované", systemImage: "globe", description: Text("Nastav HTTPS adresu existujúceho KERTO webového štúdia v KERTO_WEB_APP_URL."))
            }
        }
        .background(KertoPalette.background)
        .navigationTitle("KERTO Studio")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct KertoModuleView: View {
    let module: KertoModule

    var body: some View {
        Group {
            if module == .hologram {
                HolographicStudioView()
            } else if module == .cards {
                KertoCardsView()
            } else if module == .printer {
                ZebraPrinterView()
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        Image(systemName: module.symbol)
                            .font(.system(size: 42))
                            .foregroundStyle(KertoPalette.gold)
                        Text(module.rawValue)
                            .font(.largeTitle.bold())
                            .foregroundStyle(.white)
                        Text(module.subtitle)
                            .font(.headline)
                            .foregroundStyle(KertoPalette.muted)
                        Text(description)
                            .font(.body)
                            .foregroundStyle(.white.opacity(0.82))
                        Label("Modul je zaradený do natívnej architektúry. Funkcie sa budú dopĺňať a testovať po jednotlivých krokoch.", systemImage: "hammer")
                            .font(.footnote)
                            .foregroundStyle(KertoPalette.gold)
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(KertoPalette.panel, in: RoundedRectangle(cornerRadius: 14))
                    }
                    .padding(20)
                }
                .background(KertoPalette.background)
            }
        }
        .navigationTitle(module.rawValue)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var description: String {
        switch module {
        case .cards:
            return "Miesto pre správu vlastných návrhov a členských kariet, ich náhľady, údaje, verzie a exporty. Ďalší krok bude lokálny katalóg projektov a kariet."
        case .hologram:
            return "Samostatné vrstvy fólií a vizuálnych holografických efektov s maskami, transformáciami a nedestruktívnou úpravou. Digitálny efekt sám osebe nie je fyzickým bezpečnostným hologramom."
        case .printer:
            return "Príprava tlačových úloh, rozmerov PVC kariet a profilov tlačiarne. Sieťová tlač na Zebra ZC300 sa doplní po overení konkrétneho modelu, konfigurácie a podporovaného protokolu."
        case .assistant:
            return "Jedno KERTO AI rozhranie pre text a hlas. Produkčné AI pripojenie, rozpoznávanie reči a hlasový most do natívnej aplikácie ešte treba implementovať."
        case .library:
            return "Knižnica šablón, grafických prvkov, materiálov a uložených projektov. Zachováme kompatibilitu s existujúcim webovým štúdiom."
        case .security:
            return "Natívne zamknutie aplikácie používa systémové overenie Face ID alebo kód zariadenia. Opätovné overenie sa vyžaduje po piatich minútach na pozadí."
        case .settings:
            return "Nastavenia pracovného priestoru, vzhľadu, importu a exportu. Ďalšie nastavenia sa sprístupnia po implementácii jednotlivých modulov."
        }
    }
}

private struct KertoCardProject: Codable, Identifiable, Equatable {
    var id: UUID
    var name: String
    var variant: Int
    var createdAt: Date

    static func sample(_ name: String, variant: Int) -> KertoCardProject {
        KertoCardProject(id: UUID(), name: name, variant: variant, createdAt: .now)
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
        projects = try JSONDecoder().decode([KertoCardProject].self, from: data)
        guard projects.count <= 500,
              projects.allSatisfy({ !$0.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }) else {
            throw CocoaError(.fileReadCorruptFile)
        }
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return FileWrapper(regularFileWithContents: try encoder.encode(projects))
    }
}

private struct KertoCardsView: View {
    @AppStorage("kerto_card_projects_v1") private var savedProjects = ""
    @State private var projects: [KertoCardProject] = []
    @State private var selectedProjectID: UUID?
    @State private var showBack = false
    @State private var zoom: Double = 1
    @State private var showNewProject = false
    @State private var newProjectName = ""
    @State private var showRenameProject = false
    @State private var renameProjectName = ""
    @State private var editingProjectID: UUID?
    @State private var showProjectExporter = false
    @State private var showProjectImporter = false
    @State private var projectTransferMessage: String?

    private var selectedProject: KertoCardProject? {
        projects.first { $0.id == selectedProjectID }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 17) {
                header
                HStack {
                    Label("\(projects.count) projektov", systemImage: "square.stack.3d.up")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(KertoPalette.muted)
                    Spacer()
                    Button { showProjectImporter = true } label: {
                        Image(systemName: "square.and.arrow.down")
                    }
                    .accessibilityLabel("Importovať projekty")
                    .buttonStyle(.bordered)
                    .tint(KertoPalette.gold)
                    Button { showProjectExporter = true } label: {
                        Image(systemName: "square.and.arrow.up")
                    }
                    .accessibilityLabel("Exportovať projekty")
                    .buttonStyle(.bordered)
                    .tint(KertoPalette.gold)
                    Button { newProjectName = ""; showNewProject = true } label: {
                        Label("Nový", systemImage: "plus")
                            .font(.caption.weight(.bold))
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(KertoPalette.gold)
                }

                if let projectTransferMessage {
                    Text(projectTransferMessage)
                        .font(.caption)
                        .foregroundStyle(KertoPalette.gold)
                }

                if projects.isEmpty {
                    ContentUnavailableView("Zatiaľ žiadne projekty", systemImage: "rectangle.stack",
                        description: Text("Vytvor nový návrh alebo obnov ukážkové projekty."))
                    Button("Pridať ukážkové projekty") { restoreSamples() }
                        .buttonStyle(.bordered)
                        .tint(KertoPalette.gold)
                } else {
                    ForEach(projects) { project in
                        projectRow(project, index: projects.firstIndex(where: { $0.id == project.id }) ?? 0)
                    }
                }

                if let selectedProject {
                    selectedProjectPanel(selectedProject)
                }
                Text("Projekty sa ukladajú lokálne v tomto zariadení. Zatiaľ nejde o synchronizáciu medzi zariadeniami.")
                    .font(.caption2)
                    .foregroundStyle(KertoPalette.muted)
            }
            .padding(16)
        }
        .background(KertoPalette.background)
        .navigationTitle("Moje karty")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: loadProjects)
        .onChange(of: projects) { _, value in saveProjects(value) }
        .fileExporter(
            isPresented: $showProjectExporter,
            document: KertoProjectsDocument(projects: projects),
            contentType: .json,
            defaultFilename: "kerto-card-projects"
        ) { result in
            switch result {
            case .success:
                projectTransferMessage = "Projekty boli exportované do JSON súboru."
            case .failure:
                projectTransferMessage = "Export sa nepodaril."
            }
        }
        .fileImporter(
            isPresented: $showProjectImporter,
            allowedContentTypes: [.json],
            allowsMultipleSelection: false
        ) { result in
            importProjects(result)
        }
        .alert("Nový projekt", isPresented: $showNewProject) {
            TextField("Názov projektu", text: $newProjectName)
            Button("Zrušiť", role: .cancel) {}
            Button("Vytvoriť") { createProject() }
        } message: {
            Text("Vytvor lokálny návrhový projekt.")
        }
        .alert("Premenovať projekt", isPresented: $showRenameProject) {
            TextField("Názov projektu", text: $renameProjectName)
            Button("Zrušiť", role: .cancel) { editingProjectID = nil }
            Button("Uložiť") { renameProject() }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("MOJE KARTY")
                .font(.caption.weight(.bold)).tracking(1.5)
                .foregroundStyle(KertoPalette.gold)
            Text("Karty a projekty")
                .font(.title2.bold()).foregroundStyle(.white)
            Text("Spravuj vlastné návrhy, vytváraj projekty a prezri si obe strany karty.")
                .font(.footnote).foregroundStyle(KertoPalette.muted)
        }
    }

    private func projectRow(_ project: KertoCardProject, index: Int) -> some View {
        Button {
            selectedProjectID = project.id
            showBack = false
        } label: {
            VStack(alignment: .leading, spacing: 9) {
                HStack {
                    Text(String(format: "%02d", index + 1))
                        .font(.system(.caption, design: .monospaced).bold())
                        .foregroundStyle(KertoPalette.gold)
                    Text(project.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                    Spacer()
                    Image(systemName: selectedProjectID == project.id ? "checkmark.circle.fill" : "chevron.right")
                        .foregroundStyle(KertoPalette.gold)
                }
                KertoSampleCard(back: selectedProjectID == project.id && showBack, variant: project.variant)
                    .aspectRatio(1.586, contentMode: .fit)
            }
            .padding(11)
            .background(KertoPalette.panel, in: RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(selectedProjectID == project.id ? KertoPalette.gold.opacity(0.8) : .white.opacity(0.1), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button { duplicate(project) } label: { Label("Duplikovať", systemImage: "plus.square.on.square") }
            Button {
                editingProjectID = project.id
                renameProjectName = project.name
                showRenameProject = true
            } label: { Label("Premenovať", systemImage: "pencil") }
            Button(role: .destructive) { delete(project) } label: { Label("Vymazať", systemImage: "trash") }
        }
    }

    private func selectedProjectPanel(_ project: KertoCardProject) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("DETAIL VYBRANEJ KARTY")
                .font(.caption.weight(.bold)).tracking(1.3)
                .foregroundStyle(KertoPalette.gold)
            Picker("Strana karty", selection: $showBack) {
                Text("Predná strana").tag(false)
                Text("Zadná strana").tag(true)
            }
            .pickerStyle(.segmented)
            KertoSampleCard(back: showBack, variant: project.variant)
                .scaleEffect(zoom)
                .frame(height: 210)
                .clipped()
                .background(.black, in: RoundedRectangle(cornerRadius: 14))
            HStack {
                Text("Priblíženie").font(.caption).foregroundStyle(.white)
                Spacer()
                Text("\(zoom, specifier: "%.1f")×")
                    .font(.caption.monospacedDigit().bold())
                    .foregroundStyle(KertoPalette.gold)
            }
            Slider(value: $zoom, in: 0.5...3.2, step: 0.1).tint(KertoPalette.gold)
            Text("Náhľad do 320 %. Detail a ostrosť pri exporte závisia od zdrojového obrázka.")
                .font(.caption2).foregroundStyle(KertoPalette.muted)
            HStack {
                Button { duplicate(project) } label: { Label("Duplikovať", systemImage: "plus.square.on.square") }
                Spacer()
                Button(role: .destructive) { delete(project) } label: { Label("Vymazať", systemImage: "trash") }
            }
            .font(.caption.weight(.semibold))
            .tint(KertoPalette.gold)
        }
        .padding(14)
        .background(KertoPalette.panel, in: RoundedRectangle(cornerRadius: 16))
    }

    private func importProjects(_ result: Result<[URL], Error>) {
        do {
            let urls = try result.get()
            guard let url = urls.first else { return }
            let hasAccess = url.startAccessingSecurityScopedResource()
            defer {
                if hasAccess { url.stopAccessingSecurityScopedResource() }
            }
            let data = try Data(contentsOf: url)
            guard data.count <= 2_000_000 else {
                projectTransferMessage = "Súbor je príliš veľký (limit 2 MB)."
                return
            }
            let imported = try JSONDecoder().decode([KertoCardProject].self, from: data)
            guard !imported.isEmpty, imported.count <= 500,
                  imported.allSatisfy({ !$0.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }) else {
                projectTransferMessage = "Súbor neobsahuje platné KERTO projekty."
                return
            }
            var knownIDs = Set(projects.map(\.id))
            let safeProjects = imported.map { item -> KertoCardProject in
                var copy = item
                if knownIDs.contains(copy.id) { copy.id = UUID() }
                knownIDs.insert(copy.id)
                copy.name = String(copy.name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
                copy.variant = max(0, min(copy.variant, 2))
                return copy
            }
            projects.insert(contentsOf: safeProjects, at: 0)
            selectedProjectID = safeProjects.first?.id
            showBack = false
            projectTransferMessage = "Importovaných projektov: \(safeProjects.count)."
        } catch {
            projectTransferMessage = "Import sa nepodaril. Skontroluj JSON súbor."
        }
    }

    private func loadProjects() {
        if let data = savedProjects.data(using: .utf8),
           let decoded = try? JSONDecoder().decode([KertoCardProject].self, from: data) {
            projects = decoded
        } else {
            restoreSamples()
        }
        if selectedProjectID == nil { selectedProjectID = projects.first?.id }
    }

    private func saveProjects(_ value: [KertoCardProject]) {
        guard let data = try? JSONEncoder().encode(value),
              let json = String(data: data, encoding: .utf8) else { return }
        savedProjects = json
    }

    private func restoreSamples() {
        projects = [
            .sample("KERTO Member", variant: 0),
            .sample("KERTO Club", variant: 1),
            .sample("KERTO Studio Pass", variant: 2)
        ]
        selectedProjectID = projects.first?.id
    }

    private func createProject() {
        let cleanName = newProjectName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanName.isEmpty else { return }
        let project = KertoCardProject.sample(cleanName, variant: projects.count % 3)
        projects.insert(project, at: 0)
        selectedProjectID = project.id
        showBack = false
    }

    private func duplicate(_ project: KertoCardProject) {
        var copy = KertoCardProject.sample("\(project.name) – kópia", variant: project.variant)
        copy.createdAt = .now
        projects.insert(copy, at: 0)
        selectedProjectID = copy.id
    }

    private func renameProject() {
        guard let id = editingProjectID,
              let index = projects.firstIndex(where: { $0.id == id }) else { return }
        let cleanName = renameProjectName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanName.isEmpty else { return }
        projects[index].name = cleanName
        editingProjectID = nil
    }

    private func delete(_ project: KertoCardProject) {
        projects.removeAll { $0.id == project.id }
        if selectedProjectID == project.id {
            selectedProjectID = projects.first?.id
            showBack = false
        }
    }
}

private struct KertoSampleCard: View {
    let back: Bool
    let variant: Int

    private var accent: Color {
        [KertoPalette.gold, Color(red: 0.72, green: 0.58, blue: 0.30), Color(red: 0.93, green: 0.82, blue: 0.56)][variant % 3]
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                RoundedRectangle(cornerRadius: 13)
                    .fill(LinearGradient(colors: [.black, Color(red: 0.055, green: 0.05, blue: 0.035), accent.opacity(0.25)], startPoint: .topLeading, endPoint: .bottomTrailing))
                CardHoloTexture().stroke(accent.opacity(0.65), lineWidth: 0.6)
                    .clipShape(RoundedRectangle(cornerRadius: 13))
                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Text("KERTO CARD")
                            .font(.system(size: proxy.size.width * 0.045, weight: .black, design: .rounded))
                            .tracking(1.4)
                        Spacer()
                        Image(systemName: "circle.hexagongrid.fill")
                            .font(.system(size: proxy.size.width * 0.06))
                    }
                    .foregroundStyle(accent)
                    Spacer()
                    if back {
                        Text("KERTO CARD  •  DESIGNED WITH KERTO")
                            .font(.system(size: proxy.size.width * 0.035, weight: .bold, design: .monospaced))
                            .foregroundStyle(.white.opacity(0.85))
                        Text("PROJECT \(variant + 1)  •  SAMPLE ARTWORK")
                            .font(.system(size: proxy.size.width * 0.025, weight: .medium, design: .monospaced))
                            .foregroundStyle(.white.opacity(0.6))
                        Text("www.kertokart.com")
                            .font(.system(size: proxy.size.width * 0.029, weight: .bold, design: .monospaced))
                            .foregroundStyle(accent)
                    } else {
                        Text(["MEMBER CARD", "CLUB CARD", "STUDIO PASS"][variant % 3])
                            .font(.system(size: proxy.size.width * 0.055, weight: .bold))
                            .foregroundStyle(.white)
                        Text("PREDNÁ STRANA  •  NÁVRH")
                            .font(.system(size: proxy.size.width * 0.026, weight: .medium, design: .monospaced))
                            .foregroundStyle(.white.opacity(0.65))
                        Text("www.kertokart.com")
                            .font(.system(size: proxy.size.width * 0.029, weight: .bold, design: .monospaced))
                            .foregroundStyle(accent)
                    }
                }
                .padding(proxy.size.width * 0.07)
                RoundedRectangle(cornerRadius: 8)
                    .stroke(LinearGradient(colors: [.white.opacity(0.8), accent.opacity(0.8), .clear], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
                    .padding(1)
            }
        }
    }
}

private struct CardHoloTexture: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        for i in 0..<18 {
            let y = CGFloat(i) * rect.height / 17
            path.move(to: CGPoint(x: 0, y: y))
            path.addCurve(to: CGPoint(x: rect.width, y: rect.height - y),
                          control1: CGPoint(x: rect.width * 0.28, y: y - 25),
                          control2: CGPoint(x: rect.width * 0.72, y: rect.height - y + 25))
        }
        return path
    }
}

private struct StudioWebView: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .default()
        configuration.allowsInlineMediaPlayback = true

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.isOpaque = false
        webView.backgroundColor = UIColor(red: 0.035, green: 0.032, blue: 0.025, alpha: 1)
        webView.scrollView.backgroundColor = webView.backgroundColor
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.allowsBackForwardNavigationGestures = true
        webView.load(URLRequest(url: url, cachePolicy: .useProtocolCachePolicy, timeoutInterval: 30))
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        guard webView.url == nil else { return }
        webView.load(URLRequest(url: url, timeoutInterval: 30))
    }
}
