
import SwiftUI
import CoreData

struct WNSCListView: View {
    @Environment(\.managedObjectContext) private var context
    @State private var showCreate = false
    @State private var search = ""
    
    @FetchRequest(sortDescriptors: [NSSortDescriptor(keyPath: \WNSC.startDate, ascending: false)])
    private var items: FetchedResults<WNSC>
    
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
                    .accessibilityIdentifier("addWNSCButton")
                }.padding(.horizontal)
                
                List {
                    ForEach(items.filter { search.isEmpty ? true : ($0.wnscNumber.localizedCaseInsensitiveContains(search)) }) { e in
                        NavigationLink {
                            ThemeSwitchingView(theme: .nama) {
                                WNSCDetailView(item: e)
                            }
                        } label: {
                            VStack(alignment: .leading) {
                                Text(e.wnscNumber).font(.headline)
                                Text(e.derivedStatus).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                    .onDelete { idx in idx.map { items[$0] }.forEach(context.delete); try? context.save() }
                }
            }
            .navigationTitle(Text("nav.wnsc"))
            .sheet(isPresented: $showCreate) { ThemeSwitchingView(theme: .nama) { WNSCCreateSheet(isPresented: $showCreate) } }
        }
        .environment(\.appTheme, .nama)
    }
}

struct WNSCCreateSheet: View {
    @Environment(\.managedObjectContext) private var context
    @Environment(\.dismiss) private var dismiss
    @StateObject private var vm = WNSCViewModel()
    @State private var errorMsg: String?
    
    var body: some View {
        NavigationStack {
            Form {
                TextField("field.wnscNumber", text: $vm.wnscNumber)
                DatePicker("field.startDate", selection: $vm.startDate, displayedComponents: .date)
                DatePicker("field.endDate", selection: Binding($vm.endDate, Date()), displayedComponents: .date)
            }
            if let errorMsg { Text(errorMsg).foregroundStyle(.red).padding() }
            .navigationTitle(Text("btn.add"))
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    ConcaveBevelButton {
                        do { _ = try vm.create(in: context); try context.save(); dismiss() }
                        catch { errorMsg = error.localizedDescription }
                    } content: { Text("btn.save") }
                }
            }
        }
    }
}

struct WNSCDetailView: View {
    @Environment(\.managedObjectContext) private var context
    @ObservedObject var item: WNSC
    @StateObject private var vm = WNSCViewModel()
    @State private var errorMsg: String?
    
    var body: some View {
        Form {
            TextField("field.wnscNumber", text: $vm.wnscNumber)
            DatePicker("field.startDate", selection: $vm.startDate, displayedComponents: .date)
            DatePicker("field.endDate", selection: Binding($vm.endDate, Date()), displayedComponents: .date)
            if let d = item.durationDays {
                Text("Duration (days): \(d)")
            }
            if let errorMsg { Text(errorMsg).foregroundStyle(.red) }
        }
        .onAppear { vm.load(item) }
        .onDisappear {
            do { try vm.apply(to: item, context: context); try context.save() }
            catch { errorMsg = error.localizedDescription }
        }
        .navigationTitle(Text(item.wnscNumber))
        .environment(\.appTheme, .nama)
    }
}
