import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            ExpenseListView()
                .tabItem {
                    Label("Mis Gastos", systemImage: "creditcard.fill")
                }
                .tag(0)
            
            DebtorsListView()
                .tabItem {
                    Label("Morosos", systemImage: "person.2.fill")
                }
                .tag(1)
        }
        .tint(AppColors.accent)
    }
}
