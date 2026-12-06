import SwiftUI
import PhotosUI

private enum HoloPalette {
    static let gold = Color(red: 0.88, green: 0.72, blue: 0.31)
    static let dark = Color(red: 0.035, green: 0.032, blue: 0.025)
    static let panel = Color(red: 0.10, green: 0.09, blue: 0.07)
    static let muted = Color.white.opacity(0.62)
}

private enum HoloTool: String, CaseIterable, Identifiable {
    case inspect = "Detail"
    case brush = "Štetec"
    case lasso = "Laso"
    case mask = "Maska"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .inspect: return "viewfinder"
        case .brush: return "paintbrush.pointed"
        case .lasso: return "lasso"
        case .mask: return "circle.lefthalf.filled"
        }
    }
}

private struct HoloSelectionPoint: Codable, Equatable { var x: Double; var y: Double }
private struct HoloSelection: Codable, Identifiable, Equatable {
    var id = UUID()
    var points: [HoloSelectionPoint]
    var isClosed: Bool
}
private struct HoloLayer: Identifiable {
    let id: Int
    let name: String
    let detail: String
    let symbol: String
    var isVisible: Bool
}

struct HolographicStudioView: View {
    @State private var zoom: CGFloat = 1
    @State private var gestureZoom: CGFloat = 1
    @State private var offset: CGSize = .zero
    @State private var dragStart: CGSize = .zero
    @State private var selectedTool: HoloTool = .inspect
    @State private var selectedLayer = 2
    @State private var showChip = true
    @State private var showHologram = true
    @State private var showMicroPattern = true
    @State private var showFoil = true
    @State private var showGrid = false
    @State private var status = "Pripravené na detailnú úpravu"
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var importedImage: UIImage?
    @State private var hologramOpacity: Double = 1
    @State private var chipOpacity: Double = 1
    @State private var patternOpacity: Double = 1
    @State private var foilOpacity: Double = 1
    @State private var selections: [HoloSelection] = []
    @State private var redoSelections: [[HoloSelection]] = []
    @State private var activePoints: [HoloSelectionPoint] = []
    @State private var brushWidth: Double = 0.025
    @State private var clipEffectsToSelection = false
    @AppStorage("kerto_holo_selection_v1") private var savedSelections = "[]"

    private var effectiveZoom: CGFloat { min(max(zoom * gestureZoom, 1), 12) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                editorHeader
                zoomCanvas
                zoomControls
                layerPanel
                toolPanel
                selectedLayerControls
                detailStatus
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
        .background(HoloPalette.dark.ignoresSafeArea())
        .navigationTitle("Holographic Studio")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                PhotosPicker(selection: $selectedPhoto, matching: .images) {
                    Image(systemName: "photo.badge.plus").foregroundStyle(HoloPalette.gold)
                }
                .accessibilityLabel("Importovať obrázok")
                ShareLink(item: exportPreview, preview: SharePreview("KERTO – grafický návrh")) {
                    Image(systemName: "square.and.arrow.up").foregroundStyle(HoloPalette.gold)
                }
                .accessibilityLabel("Exportovať náhľad")
            }
        }
        .onChange(of: selectedPhoto) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    await MainActor.run {
                        importedImage = image
                        status = "Obrázok bol importovaný do grafického náhľadu"
                    }
                } else {
                    await MainActor.run { status = "Import obrázka sa nepodaril" }
                }
            }
        }
        .onAppear(perform: restoreSelections)
        .onChange(of: selections) { _, value in persistSelections(value) }
        .tint(HoloPalette.gold)
        .preferredColorScheme(.dark)
    }

    private var exportPreview: Image {
        let renderer = ImageRenderer(content:
            CardArtwork(
                showChip: showChip,
                showHologram: showHologram,
                showMicroPattern: showMicroPattern,
                showFoil: showFoil,
                importedImage: importedImage,
                hologramOpacity: hologramOpacity,
                chipOpacity: chipOpacity,
                patternOpacity: patternOpacity,
                foilOpacity: foilOpacity,
                selections: selections,
                clipEffectsToSelection: clipEffectsToSelection
            )
            .frame(width: 1011, height: 638)
        )
        renderer.scale = 1
        return Image(uiImage: renderer.uiImage ?? UIImage())
    }

    private var editorHeader: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 8) {
                Image(systemName: "rectangle.on.rectangle.angled")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(HoloPalette.gold)
                VStack(alignment: .leading, spacing: 1) {
                    Text("KERTO CARD")
                        .font(.caption.weight(.black))
                        .tracking(1.8)
                        .foregroundStyle(HoloPalette.gold)
                    Text("PRECISION CREATIVE WORKSPACE")
                        .font(.system(size: 8, weight: .bold))
                        .tracking(1.2)
                        .foregroundStyle(HoloPalette.muted)
                }
            }
            Text("Preskúmaj každý detail")
                .font(.title2.bold())
                .foregroundStyle(.white)
            Text("Priblíženie, posúvanie a samostatné grafické vrstvy")
                .font(.footnote)
                .foregroundStyle(HoloPalette.muted)
        }
    }

    private var zoomCanvas: some View {
        GeometryReader { proxy in
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.black)
                if showGrid {
                    Canvas { context, size in
                        let step: CGFloat = 20
                        var path = Path()
                        stride(from: CGFloat.zero, through: size.width, by: step).forEach { x in
                            path.move(to: CGPoint(x: x, y: 0))
                            path.addLine(to: CGPoint(x: x, y: size.height))
                        }
                        stride(from: CGFloat.zero, through: size.height, by: step).forEach { y in
                            path.move(to: CGPoint(x: 0, y: y))
                            path.addLine(to: CGPoint(x: size.width, y: y))
                        }
                        context.stroke(path, with: .color(.white.opacity(0.08)), lineWidth: 0.5)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                }

                CardArtwork(showChip: showChip,
                            showHologram: showHologram,
                            showMicroPattern: showMicroPattern,
                            showFoil: showFoil,
                            importedImage: importedImage,
                            hologramOpacity: hologramOpacity,
                            chipOpacity: chipOpacity,
                            patternOpacity: patternOpacity,
                            foilOpacity: foilOpacity,
                            selections: selections,
                            clipEffectsToSelection: clipEffectsToSelection)
                    .frame(width: proxy.size.width * 0.88, height: proxy.size.height * 0.62)
                    .overlay { selectionCanvas }
                    .scaleEffect(effectiveZoom)
                    .offset(offset)
                    .gesture(
                        MagnificationGesture()
                            .onChanged { value in gestureZoom = value }
                            .onEnded { value in
                                zoom = min(max(zoom * value, 1), 12)
                                gestureZoom = 1
                                status = "Priblíženie: \(Int(zoom * 100)) %"
                            }
                    )
                    .simultaneousGesture(
                        DragGesture()
                            .onChanged { value in
                                guard selectedTool == .inspect else { return }
                                offset = CGSize(width: dragStart.width + value.translation.width,
                                                height: dragStart.height + value.translation.height)
                            }
                            .onEnded { _ in
                                guard selectedTool == .inspect else { return }
                                dragStart = offset
                            }
                    )
                    .accessibilityLabel("Náhľad grafickej karty. Použi gesto dvoch prstov na priblíženie a potiahnutie na posun.")
            }
            .overlay(alignment: .topLeading) {
                Text("NÁHĽAD • \(Int(effectiveZoom * 100)) %")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .tracking(1)
                    .foregroundStyle(HoloPalette.gold)
                    .padding(10)
            }
            .overlay(alignment: .bottomTrailing) {
                Text("PINCH TO ZOOM")
                    .font(.system(size: 8, weight: .bold))
                    .tracking(1.2)
                    .foregroundStyle(.white.opacity(0.55))
                    .padding(10)
            }
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(HoloPalette.gold.opacity(0.3), lineWidth: 1))
        }
        .frame(height: 300)
    }

    private var zoomControls: some View {
        VStack(spacing: 10) {
            HStack {
                Label("Priblíženie", systemImage: "plus.magnifyingglass")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                Spacer()
                Text("\(zoom, specifier: "%.1f")×")
                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                    .foregroundStyle(HoloPalette.gold)
                    .monospacedDigit()
            }
            Slider(value: Binding(get: { Double(zoom) }, set: { zoom = CGFloat($0) }), in: 1...12)
                .tint(HoloPalette.gold)
            HStack {
                Button("Celá karta") { resetView() }
                Spacer()
                Text("1× – 12×")
                    .font(.caption)
                    .foregroundStyle(HoloPalette.muted)
                Spacer()
                Button("Mikrodetail") { zoom = 12 }
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(HoloPalette.gold)
        }
        .padding(14)
        .background(HoloPalette.panel, in: RoundedRectangle(cornerRadius: 15))
    }

    private var layerPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("SAMOSTATNÉ VRSTVY")
                    .font(.caption.weight(.bold))
                    .tracking(1.3)
                    .foregroundStyle(HoloPalette.gold)
                Spacer()
                Text("Nedestruktívne")
                    .font(.caption2)
                    .foregroundStyle(HoloPalette.muted)
            }
            layerRow(name: "Holografická fólia", detail: "Dúhový difrakčný efekt", symbol: "sparkles", isOn: $showHologram, index: 0)
            layerRow(name: "Čip – grafický prvok", detail: "Samostatná vrstva", symbol: "cpu", isOn: $showChip, index: 1)
            layerRow(name: "Mikročiary a vzor", detail: "Jemná textúra", symbol: "line.3.horizontal", isOn: $showMicroPattern, index: 2)
            layerRow(name: "Metalická fólia", detail: "Reflexná farebná vrstva", symbol: "circle.lefthalf.filled", isOn: $showFoil, index: 3)
        }
        .padding(15)
        .background(HoloPalette.panel, in: RoundedRectangle(cornerRadius: 17))
    }

    private func layerRow(name: String, detail: String, symbol: String, isOn: Binding<Bool>, index: Int) -> some View {
        HStack(spacing: 11) {
            Image(systemName: symbol)
                .font(.system(size: 17))
                .foregroundStyle(HoloPalette.gold)
                .frame(width: 30)
            VStack(alignment: .leading, spacing: 3) {
                Text(name).font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                Text(detail).font(.caption2).foregroundStyle(HoloPalette.muted)
            }
            Spacer()
            Toggle(name, isOn: isOn).labelsHidden().tint(HoloPalette.gold)
        }
        .padding(9)
        .background(selectedLayer == index ? HoloPalette.gold.opacity(0.10) : .clear, in: RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(selectedLayer == index ? HoloPalette.gold.opacity(0.45) : .clear, lineWidth: 1))
        .contentShape(RoundedRectangle(cornerRadius: 10))
        .onTapGesture {
            selectedLayer = index
            status = "Vybraná vrstva: \(name)"
        }
    }

    private var toolPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("NÁSTROJE")
                .font(.caption.weight(.bold))
                .tracking(1.3)
                .foregroundStyle(HoloPalette.gold)
            HStack(spacing: 8) {
                ForEach(HoloTool.allCases) { tool in
                    Button {
                        selectedTool = tool
                        status = "Aktívny nástroj: \(tool.rawValue)"
                    } label: {
                        VStack(spacing: 7) {
                            Image(systemName: tool.symbol).font(.system(size: 18))
                            Text(tool.rawValue).font(.caption2.weight(.semibold))
                        }
                        .foregroundStyle(selectedTool == tool ? .black : .white.opacity(0.8))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(selectedTool == tool ? HoloPalette.gold : HoloPalette.panel, in: RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                }
            }
            Toggle("Zobraziť pomocnú mriežku", isOn: $showGrid)
                .font(.footnote)
                .tint(HoloPalette.gold)
            if selectedTool != .inspect {
                HStack(spacing: 12) {
                    Text("Veľkosť nástroja").font(.caption).foregroundStyle(.white)
                    Slider(value: $brushWidth, in: 0.005...0.09).tint(HoloPalette.gold)
                }
                Text(selectedTool == .brush ? "Kresli prstom po karte." : "Potiahni prstom a vytvor uzavretú oblasť.")
                    .font(.caption2).foregroundStyle(HoloPalette.muted)
                Toggle("Obmedziť efekty na výber", isOn: $clipEffectsToSelection)
                    .font(.caption)
                    .tint(HoloPalette.gold)
                    .disabled(!selections.contains(where: \.isClosed))
                HStack {
                    Button { undoSelection() } label: { Label("Späť", systemImage: "arrow.uturn.backward") }
                        .disabled(selections.isEmpty)
                    Button { redoSelection() } label: { Label("Znova", systemImage: "arrow.uturn.forward") }
                        .disabled(redoSelections.isEmpty)
                    Spacer()
                    Button("Vymazať výber", role: .destructive) {
                        guard !selections.isEmpty else { return }
                        redoSelections.append(selections); selections.removeAll()
                    }.disabled(selections.isEmpty)
                }.font(.caption.weight(.semibold)).tint(HoloPalette.gold)
            }
        }
        .padding(15)
        .background(HoloPalette.panel, in: RoundedRectangle(cornerRadius: 17))
    }

    private var selectionCanvas: some View {
        GeometryReader { proxy in
            Canvas { context, size in
                for item in selections {
                    let path = makePath(item, size: size)
                    if item.isClosed { context.fill(path, with: .color(HoloPalette.gold.opacity(0.20))) }
                    context.stroke(path, with: .color(HoloPalette.gold.opacity(0.95)),
                        style: StrokeStyle(lineWidth: max(1.5, size.width * brushWidth * 0.45), lineCap: .round, lineJoin: .round))
                }
                if !activePoints.isEmpty {
                    let active = HoloSelection(points: activePoints, isClosed: selectedTool != .brush)
                    let path = makePath(active, size: size)
                    if active.isClosed { context.fill(path, with: .color(HoloPalette.gold.opacity(0.18))) }
                    context.stroke(path, with: .color(HoloPalette.gold),
                        style: StrokeStyle(lineWidth: max(1.5, size.width * brushWidth * 0.45), lineCap: .round, lineJoin: .round))
                }
            }
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0)
                .onChanged { value in
                    let point = HoloSelectionPoint(
                        x: min(max(value.location.x / max(proxy.size.width, 1), 0), 1),
                        y: min(max(value.location.y / max(proxy.size.height, 1), 0), 1))
                    if activePoints.isEmpty { activePoints = [point] } else { activePoints.append(point) }
                }
                .onEnded { _ in
                    guard activePoints.count > 1 else { activePoints = []; return }
                    redoSelections.removeAll()
                    selections.append(HoloSelection(points: activePoints, isClosed: selectedTool != .brush))
                    activePoints = []
                    status = selectedTool == .brush ? "Výber štetcom uložený" : "Oblasť výberu uložená"
                })
            .allowsHitTesting(selectedTool != .inspect)
        }
    }

    private func makePath(_ item: HoloSelection, size: CGSize) -> Path {
        var path = Path()
        guard let first = item.points.first else { return path }
        path.move(to: CGPoint(x: first.x * size.width, y: first.y * size.height))
        for point in item.points.dropFirst() {
            path.addLine(to: CGPoint(x: point.x * size.width, y: point.y * size.height))
        }
        if item.isClosed { path.closeSubpath() }
        return path
    }

    private func undoSelection() {
        guard !selections.isEmpty else { return }
        redoSelections.append(selections); selections.removeLast()
        status = "Posledný výber vrátený späť"
    }

    private func redoSelection() {
        guard let previous = redoSelections.popLast() else { return }
        selections = previous; status = "Výber obnovený"
    }

    private func restoreSelections() {
        guard let data = savedSelections.data(using: .utf8),
              let decoded = try? JSONDecoder().decode([HoloSelection].self, from: data) else { return }
        selections = decoded
    }

    private func persistSelections(_ value: [HoloSelection]) {
        guard let data = try? JSONEncoder().encode(value),
              let json = String(data: data, encoding: .utf8) else { return }
        savedSelections = json
    }

    private var selectedLayerOpacity: Binding<Double> {
        switch selectedLayer {
        case 0: return $hologramOpacity
        case 1: return $chipOpacity
        case 2: return $patternOpacity
        case 3: return $foilOpacity
        default: return .constant(1)
        }
    }

    private var selectedLayerControls: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("VLASTNOSTI VYBRANEJ VRSTVY")
                    .font(.caption.weight(.bold))
                    .tracking(1.1)
                    .foregroundStyle(HoloPalette.gold)
                Spacer()
                Text("\(Int(selectedLayerOpacity.wrappedValue * 100)) %")
                    .font(.caption.monospacedDigit().bold())
                    .foregroundStyle(HoloPalette.gold)
            }
            Slider(value: selectedLayerOpacity, in: 0...1)
                .tint(HoloPalette.gold)
            Text("Krytie vybratej grafickej vrstvy")
                .font(.caption2)
                .foregroundStyle(HoloPalette.muted)
        }
        .padding(14)
        .background(HoloPalette.panel, in: RoundedRectangle(cornerRadius: 15))
    }

    private var detailStatus: some View {
        Label(status, systemImage: "info.circle")
            .font(.caption)
            .foregroundStyle(HoloPalette.muted)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func resetView() {
        zoom = 1
        gestureZoom = 1
        offset = .zero
        dragStart = .zero
        status = "Zobrazená celá karta"
    }
}

private struct CardArtwork: View {
    let showChip: Bool
    let showHologram: Bool
    let showMicroPattern: Bool
    let showFoil: Bool
    let importedImage: UIImage?
    let hologramOpacity: Double
    let chipOpacity: Double
    let patternOpacity: Double
    let foilOpacity: Double
    let selections: [HoloSelection]
    let clipEffectsToSelection: Bool

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                RoundedRectangle(cornerRadius: size.height * 0.09)
                    .fill(LinearGradient(colors: [Color(red: 0.12, green: 0.095, blue: 0.045), Color(red: 0.025, green: 0.023, blue: 0.018), Color(red: 0.20, green: 0.15, blue: 0.065)], startPoint: .topLeading, endPoint: .bottomTrailing))
                if let importedImage {
                    Image(uiImage: importedImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: size.width, height: size.height)
                        .clipped()
                        .opacity(0.62)
                }
                if showMicroPattern {
                    MicroLinePattern()
                        .stroke(HoloPalette.gold.opacity(0.38), lineWidth: 0.55)
                        .opacity(patternOpacity)
                        .clipShape(RoundedRectangle(cornerRadius: size.height * 0.09))
                        .modifier(SelectionEffectClip(selections: selections, enabled: clipEffectsToSelection))
                }
                if showHologram {
                    HologramPatch()
                        .fill(AngularGradient(colors: [Color(red: 0.32, green: 0.22, blue: 0.08), HoloPalette.gold, Color.white.opacity(0.9), Color(red: 0.58, green: 0.42, blue: 0.16), Color(red: 0.12, green: 0.10, blue: 0.06), HoloPalette.gold], center: .center))
                        .overlay(HologramPatch().stroke(HoloPalette.gold.opacity(0.85), lineWidth: 0.7))
                        .frame(width: size.width * 0.29, height: size.height * 0.56)
                        .rotationEffect(.degrees(-8))
                        .position(x: size.width * 0.79, y: size.height * 0.52)
                        .opacity(hologramOpacity)
                        .modifier(SelectionEffectClip(selections: selections, enabled: clipEffectsToSelection))
                }
                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Text("KERTO CARD")
                            .font(.system(size: size.height * 0.055, weight: .bold, design: .rounded))
                            .tracking(1.3)
                        Spacer()
                        Image(systemName: "circle.hexagongrid.fill")
                            .font(.system(size: size.height * 0.13))
                    }
                    .foregroundStyle(.white.opacity(0.9))
                    Spacer()
                    HStack(alignment: .bottom) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("PRECISION ARTWORK")
                                .font(.system(size: size.height * 0.055, weight: .bold))
                                .foregroundStyle(HoloPalette.gold)
                            Text("BLACK • GOLD • HOLOGRAPHIC")
                                .font(.system(size: size.height * 0.042, weight: .medium, design: .monospaced))
                                .foregroundStyle(.white.opacity(0.72))
                        }
                        Spacer()
                        if showChip { ChipArtwork().frame(width: size.width * 0.19, height: size.height * 0.25).opacity(chipOpacity) }
                    }
                }
                .padding(size.height * 0.09)
                if showFoil {
                    RoundedRectangle(cornerRadius: size.height * 0.09)
                        .stroke(LinearGradient(colors: [.white.opacity(0.8), .clear, HoloPalette.gold.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1.1)
                        .opacity(foilOpacity)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: size.height * 0.09))
            .overlay(RoundedRectangle(cornerRadius: size.height * 0.09).stroke(.white.opacity(0.2), lineWidth: 1))
            .shadow(color: HoloPalette.gold.opacity(0.12), radius: 16)
        }
    }
}

private struct SelectionMaskShape: Shape {
    let selections: [HoloSelection]

    func path(in rect: CGRect) -> Path {
        var result = Path()
        for selection in selections where selection.isClosed {
            guard let first = selection.points.first else { continue }
            var path = Path()
            path.move(to: CGPoint(x: first.x * rect.width, y: first.y * rect.height))
            for point in selection.points.dropFirst() {
                path.addLine(to: CGPoint(x: point.x * rect.width, y: point.y * rect.height))
            }
            path.closeSubpath()
            result.addPath(path)
        }
        return result
    }
}

private struct SelectionEffectClip: ViewModifier {
    let selections: [HoloSelection]
    let enabled: Bool

    func body(content: Content) -> some View {
        if enabled && selections.contains(where: \.isClosed) {
            content.clipShape(SelectionMaskShape(selections: selections))
        } else {
            content
        }
    }
}

private struct ChipArtwork: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 7)
                .fill(LinearGradient(colors: [Color(red: 0.95, green: 0.78, blue: 0.35), Color(red: 0.55, green: 0.36, blue: 0.12)], startPoint: .topLeading, endPoint: .bottomTrailing))
            RoundedRectangle(cornerRadius: 5)
                .stroke(Color.black.opacity(0.65), lineWidth: 1.2)
                .padding(4)
            Path { path in
                path.move(to: CGPoint(x: 0.5, y: 0.25)); path.addLine(to: CGPoint(x: 0.5, y: 0.75))
                path.move(to: CGPoint(x: 0.25, y: 0.5)); path.addLine(to: CGPoint(x: 0.75, y: 0.5))
                path.move(to: CGPoint(x: 0.25, y: 0.25)); path.addLine(to: CGPoint(x: 0.75, y: 0.25))
                path.move(to: CGPoint(x: 0.25, y: 0.75)); path.addLine(to: CGPoint(x: 0.75, y: 0.75))
            }
            .stroke(Color.black.opacity(0.75), lineWidth: 1)
            .padding(7)
        }
    }
}

private struct HologramPatch: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.width * 0.18, y: 0))
        path.addLine(to: CGPoint(x: rect.width * 0.82, y: rect.height * 0.04))
        path.addLine(to: CGPoint(x: rect.width, y: rect.height * 0.48))
        path.addLine(to: CGPoint(x: rect.width * 0.77, y: rect.height))
        path.addLine(to: CGPoint(x: rect.width * 0.08, y: rect.height * 0.92))
        path.addLine(to: CGPoint(x: 0, y: rect.height * 0.42))
        path.closeSubpath()
        return path
    }
}

private struct MicroLinePattern: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        for index in 0..<42 {
            let y = CGFloat(index) * rect.height / 41
            path.move(to: CGPoint(x: 0, y: y))
            path.addCurve(to: CGPoint(x: rect.width, y: y + 10),
                          control1: CGPoint(x: rect.width * 0.32, y: y - 22),
                          control2: CGPoint(x: rect.width * 0.68, y: y + 28))
        }
        for index in 0..<22 {
            let x = CGFloat(index) * rect.width / 21
            path.move(to: CGPoint(x: x, y: 0))
            path.addLine(to: CGPoint(x: x + rect.width * 0.16, y: rect.height))
        }
        return path
    }
}
