import SwiftUI

enum MainTab: Int, CaseIterable, Hashable {
    case generate
    case history
    case settings

    var title: String {
        switch self {
        case .generate: return "Generate"
        case .history: return "History"
        case .settings: return "Settings"
        }
    }

    var icon: String {
        switch self {
        case .generate: return "wand.and.stars"
        case .history: return "photo.stack"
        case .settings: return "gearshape"
        }
    }
}

struct MainTabView: View {
    @State private var selectedTab: MainTab = .generate
    @State private var generateViewModel = GenerateViewModel()

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch selectedTab {
                case .generate:
                    GenerateView(viewModel: generateViewModel)
                case .history:
                    HistoryView()
                case .settings:
                    SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.bottom, 72)

            customTabBar
        }
        .background(Color.gvBackground.ignoresSafeArea())
    }

    private var customTabBar: some View {
        GlassMorphismView {
            HStack {
                ForEach(MainTab.allCases, id: \.self) { tab in
                    Button {
                        selectedTab = tab
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: tab.icon)
                                .font(.system(size: 20))
                            Text(tab.title)
                                .font(.caption2)
                        }
                        .foregroundStyle(selectedTab == tab ? Color.gvAccentPrimary : Color.gvTextSecondary)
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 10)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }
}
