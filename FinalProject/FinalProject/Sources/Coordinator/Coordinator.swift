//
//  Coordinator.swift
//  FinalProject
//
//  Created by Mykola Zabrotskyi on 25.11.2025.
//

import SwiftUI
import Combine
import SwiftData

@MainActor
class Coordinator: ObservableObject { // Не використовувати Published у координаторі
    
    @Published var espViewModel: EspViewModel
    @Published var historyViewModel: HistoryViewModel
    @Published var settingsViewModel: SettingsViewModel
    @Published var homePageViewModel = HomePageViewModel()
    
    init() {
        self.espViewModel = EspViewModel()
        self.settingsViewModel = SettingsViewModel()
        self.historyViewModel = HistoryViewModel()
        
        espViewModel.historyViewModel = historyViewModel
    }
    
    func rootView(navigationMenuViewModel: NavigationMenuViewModel) -> some View {
        VStack {
            Spacer()
            currentView(navigationMenuViewModel: navigationMenuViewModel)
            Spacer()
            NavigationMenuView(
                navigationMenuViewModel: navigationMenuViewModel
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.gray.opacity(0.5))
        .ignoresSafeArea()
    }
    
    @ViewBuilder
    private func currentView(navigationMenuViewModel: NavigationMenuViewModel) -> some View {
        switch navigationMenuViewModel.currentView {
        case 1:
            HomePageView(
                espViewModel: espViewModel,
                historyViewModel: historyViewModel,
                viewModel: homePageViewModel
            )
        case 2:
            MessagePageView(historyViewModel: historyViewModel)
        case 3:
            SettingsPageView(
                espViewModel: espViewModel,
                settingsViewModel: self.settingsViewModel
            )
        default:
            HomePageView(
                espViewModel: espViewModel,
                historyViewModel: historyViewModel,
                viewModel: homePageViewModel
            )
            
        }
    }
}







//
//import SwiftUI
//import Combine
//import SwiftData
//
//class Coordinator: ObservableObject {
//
//    func rootView(
//        navigationMenuViewModel: NavigationMenuViewModel,
//        espViewModel: EspViewModel,
//        messageViewModel: MessageViewModel
//    ) -> some View {
//
//        VStack {
//            Spacer()
//            currentView(
//                navigationMenuViewModel: navigationMenuViewModel,
//                espViewModel: espViewModel,
//                messageViewModel: messageViewModel
//            )
//
//            Spacer()
//            NavigationMenuView(
//                navigationMenuViewModel: navigationMenuViewModel
//            )
//        }
//    }
//
//    @ViewBuilder
//    private func currentView(
//        navigationMenuViewModel: NavigationMenuViewModel,
//        espViewModel: EspViewModel,
//        messageViewModel: MessageViewModel
//    ) -> some View {
//        switch navigationMenuViewModel.currentView {
//        case 1:
//            HomePageView(espViewModel: espViewModel)
//        case 2:
//            MessagePageView(messageViewModel: messageViewModel)
//        case 3:
//            SettingsPageView(
//                espViewModel: espViewModel,
//                settingsViewModel: SettingsViewModel()
//            )
//        default:
//            HomePageView(espViewModel: espViewModel)
//        }
//    }
//}
