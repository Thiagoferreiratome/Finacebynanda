import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("Início", systemImage: "house.fill")
                }

            ExpensesView()
                .tabItem {
                    Label("Gastos", systemImage: "list.bullet.rectangle")
                }

            SimulationView()
                .tabItem {
                    Label("Simulação", systemImage: "chart.line.uptrend.xyaxis")
                }

            SettingsView()
                .tabItem {
                    Label("Ajustes", systemImage: "gearshape.fill")
                }
        }
        .tint(.primaryPink)
    }
}
