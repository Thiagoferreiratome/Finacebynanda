import SwiftUI

@main
struct FinacebynandaApp: App {
    @State private var viewModel = FinanceViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(viewModel)
        }
    }
}
