
import SwiftUI
import Charts
import CoreData

struct DashboardView: View {
    @StateObject private var vm = DashboardViewModel()
    @Environment(\.managedObjectContext) private var context
    @FetchRequest(sortDescriptors: [NSSortDescriptor(keyPath: \WO.date, ascending: false)])
    private var wos: FetchedResults<WO>
    @FetchRequest(sortDescriptors: [NSSortDescriptor(keyPath: \WNSC.startDate, ascending: false)])
    private var wnscs: FetchedResults<WNSC>
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Oman Oil parallax cards
                Group {
                    Text("chart.completedOverTime").font(.headline)
                        .frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal)
                    ParallaxCard {
                        Chart {
                            ForEach(monthlyCompletedCounts(), id: \.0) { item in
                                BarMark(x: .value("Month", item.0), y: .value("Completed", item.1))
                            }
                        }.frame(height: 160)
                    }
                    Text("chart.avgDuration").font(.headline)
                        .frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal)
                    ParallaxCard {
                        Chart {
                            let durations = wnscs.compactMap { $0.durationDays }
                            let avg = durations.isEmpty ? 0 : Double(durations.reduce(0, +)) / Double(durations.count)
                            BarMark(x: .value("Metric", "Avg"), y: .value("Days", avg))
                        }.frame(height: 160)
                    }
                    Text("chart.byCompany").font(.headline)
                        .frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal)
                    ParallaxCard {
                        Chart {
                            BarMark(x: .value("Company", "Oman Oil"), y: .value("Count", wos.count))
                            BarMark(x: .value("Company", "NAMA"), y: .value("Count", wnscs.count))
                        }.frame(height: 160)
                    }
                }
            }.padding(.vertical, 10)
        }
        .navigationTitle(Text("nav.dashboard"))
    }
    
    private func monthlyCompletedCounts() -> [(String, Int)] {
        let cal = Calendar.current
        let grouped = Dictionary(grouping: wos.filter { $0.status == .Completed }) { (wo) -> String in
            let comps = cal.dateComponents([.year, .month], from: wo.date)
            return String(format: "%04d-%02d", comps.year ?? 0, comps.month ?? 0)
        }
        return grouped.map { ($0.key, $0.value.count) }.sorted { $0.0 < $1.0 }
    }
}
