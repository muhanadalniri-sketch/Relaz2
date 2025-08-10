
import SwiftUI
import CoreData
import PhotosUI

struct WOListView: View {
    @Environment(\.managedObjectContext) private var context
    @Environment(\.appTheme) private var appTheme
    @State private var showCreate = false
    @State private var search = ""
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    @FetchRequest(sortDescriptors: [NSSortDescriptor(keyPath: \WO.date, ascending: false)])
    private var items: FetchedResults<WO>
    
    var body: some View {
        NavigationStack {
            VStack {
                HStack {
                    TextField(NSLocalizedString("filter.search", comment: ""), text: $search)
                        .textFieldStyle(.roundedBorder)
                    ConcaveBevelButton {
                        showCreate = true
                    } content: {
                        Label("btn.add", systemImage: "plus")
                    }
                    .accessibilityIdentifier("addWOButton")
                }.padding(.horizontal)
                
                List {
                    ForEach(items.filter { search.isEmpty ? true : ($0.woNumber.localizedCaseInsensitiveContains(search) || ($0.descText ?? "").localizedCaseInsensitiveContains(search)) }) { wo in
                        NavigationLink {
                            ThemeSwitchingView(theme: .omanOil) {
                                WODetailView(wo: wo)
                            }
                        } label: {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(wo.woNumber).font(.headline)
                                    if let d = wo.descText { Text(d).font(.subheadline).foregroundStyle(.secondary) }
                                }
                                Spacer()
                                StatusChip(text: wo.status.localizedKey, color: wo.status.color)
                            }
                        }
                        .listRowBackground(ThemedGradient(angle: .degrees( reduceMotion ? 0 : 14 )).opacity(0.08))
                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                        .transition(.scale.combined(with: .opacity).combined(with: .slide))
                    }
                    .onDelete { idx in
                        idx.map { items[$0] }.forEach(context.delete)
                        try? context.save()
                    }
                }
                .animation(.spring(response: 0.5, dampingFraction: 0.9), value: items.count)
            }
            .navigationTitle(Text("nav.wo"))
            .sheet(isPresented: $showCreate) {
                ThemeSwitchingView(theme: .omanOil) { WOCreateSheet(isPresented: $showCreate) }
                    .presentationDetents([.medium, .large])
            }
        }
        .environment(\.appTheme, .omanOil)
    }
}

struct WOCreateSheet: View {
    @Environment(\.managedObjectContext) private var context
    @Environment(\.dismiss) private var dismiss
    @StateObject private var vm = WOsViewModel()
    @StateObject private var photos = PhotoService()
    @State private var errorMsg: String?
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("field.woNumber", text: $vm.woNumber)
                    TextField("field.description", text: $vm.descText, axis: .vertical)
                    DatePicker("field.date", selection: $vm.date, displayedComponents: .date)
                    Picker("status", selection: $vm.status) {
                        ForEach(WOStatus.allCases) { s in
                            Text(s.localizedKey).tag(s)
                        }
                    }
                }
                Section(header: Text("photos.beforeAfter")) {
                    PhotosPicker(selection: $photos.pickerItems, matching: .images) {
                        Label("إضافة صور", systemImage: "photo")
                    }
                    .onChange(of: photos.pickerItems) { _ in photos.loadSelected() }
                    ScrollView(.horizontal) {
                        HStack {
                            ForEach(photos.imagesData, id: \.self) { data in
                                if let ui = UIImage(data: data) {
                                    Image(uiImage: ui).resizable().scaledToFill().frame(width: 80, height: 80).clipShape(RoundedRectangle(cornerRadius: 8))
                                }
                            }
                        }
                    }
                }
                if let errorMsg {
                    Text(errorMsg).foregroundStyle(.red)
                }
            }
            .navigationTitle(Text("btn.add"))
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    ConcaveBevelButton {
                        do {
                            let obj = try vm.create(in: context)
                            obj.photos = photos.imagesData
                            try context.save()
                            dismiss()
                        } catch {
                            errorMsg = error.localizedDescription
                        }
                    } content: { Text("btn.save") }
                    .accessibilityIdentifier("saveWOSheet")
                }
            }
        }
    }
}

struct WODetailView: View {
    @Environment(\.managedObjectContext) private var context
    @ObservedObject var wo: WO
    @StateObject private var vm = WOsViewModel()
    @State private var errorMsg: String?
    
    var body: some View {
        Form {
            Section {
                TextField("field.woNumber", text: $vm.woNumber)
                    .textInputAutocapitalization(.characters)
                TextField("field.description", text: $vm.descText, axis: .vertical)
                DatePicker("field.date", selection: $vm.date, displayedComponents: .date)
                Picker("status", selection: $vm.status) {
                    ForEach(WOStatus.allCases) { s in
                        Text(s.localizedKey).tag(s)
                    }
                }
            }
            Section(header: Text("Actions")) {
                ConcaveBevelButton {
                    wo.advance(defaultFlow: true)
                    try? context.save()
                } content: { Text("Advance Flow") }
                ConcaveBevelButton {
                    wo.advance(defaultFlow: false)
                    try? context.save()
                } content: { Text("Open → Approved Shortcut") }
            }
            if let errorMsg {
                Text(errorMsg).foregroundStyle(.red)
            }
        }
        .onAppear { vm.load(wo) }
        .onDisappear {
            do { try vm.apply(to: wo, context: context); try context.save() }
            catch { errorMsg = error.localizedDescription }
        }
        .navigationTitle(Text(wo.woNumber))
        .environment(\.appTheme, .omanOil)
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Button {
                    let cal = Calendar.current
                    let comps = cal.dateComponents([.month, .year], from: Date())
                    let urlCSV = try? ExportService.exportCSV(month: comps.month ?? 1, year: comps.year ?? 2025, context: context)
                    if let u = urlCSV { share(url: u) }
                } label: { Text("btn.export.csv") }
                Button {
                    let cal = Calendar.current
                    let comps = cal.dateComponents([.month, .year], from: Date())
                    let urlPDF = try? ExportService.exportMonthlyPDF(month: comps.month ?? 1, year: comps.year ?? 2025, context: context)
                    if let u = urlPDF { share(url: u) }
                } label: { Text("btn.export.pdf") }
            }
        }
    }
    
    private func share(url: URL) {
        let av = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.keyWindow }
            .first?.rootViewController?.present(av, animated: true)
    }
}
