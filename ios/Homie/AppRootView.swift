import SwiftUI

struct AppRootView: View {
    @EnvironmentObject private var store: AppStore
    @AppStorage("homie.hasCompletedOnboarding") private var hasCompletedOnboarding = false

    var body: some View {
        Group {
            if hasCompletedOnboarding {
                MainTabView()
                    .task { await store.sync() }
            } else {
                OnboardingFlowView {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        hasCompletedOnboarding = true
                    }
                }
            }
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        TabView(selection: $store.selectedTab) {
            HomeView()
                .tabItem { Label("Главная", systemImage: "house.fill") }
                .tag(0)

            ChatListView()
                .tabItem { Label("Чаты и Хоуми", systemImage: "bubble.left.and.bubble.right.fill") }
                .tag(1)

            StatisticsView()
                .tabItem { Label("Статистика", systemImage: "chart.bar.fill") }
                .tag(2)
        }
        .tint(.homieText)
        .toolbarBackground(.visible, for: .tabBar)
    }
}

