import SwiftUI

struct ContentView: View {
    @StateObject private var shoppingVM = ShoppingListViewModel()
    @State private var selectedTab: Tab = .discover

    enum Tab: Int {
        case discover = 0
        case recipes  = 1
        case shopping = 2
    }

    var body: some View {
        TabView(selection: $selectedTab) {

            IngredientsView()
                .tabItem {
                    Label("Discover", systemImage: selectedTab == .discover ? "sparkles" : "sparkles")
                }
                .tag(Tab.discover)

            RecipesView()
                .environmentObject(shoppingVM)
                .tabItem {
                    Label("Recipes", systemImage: selectedTab == .recipes ? "book.fill" : "book")
                }
                .tag(Tab.recipes)

            ShoppingListView()
                .environmentObject(shoppingVM)
                .tabItem {
                    Label("Shopping", systemImage: selectedTab == .shopping ? "cart.fill" : "cart")
                }
                .tag(Tab.shopping)
        }
        .tint(MaterialTheme.Colors.primary)
        .onAppear { styleTabBar() }
    }

    private func styleTabBar() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor.white
        appearance.shadowColor      = UIColor.black.withAlphaComponent(0.08)

        UITabBar.appearance().standardAppearance   = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}
