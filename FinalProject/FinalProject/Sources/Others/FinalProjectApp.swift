//
//  FinalProjectApp.swift
//  FinalProject
//
//  Created by Mykola Zabrotskyi on 16.11.2025.
//

import SwiftUI

@main
struct FinalProjectApp: App {
    @StateObject var coordinator = Coordinator()
    @StateObject var navigationMenuViewModel = NavigationMenuViewModel()

    var body: some Scene {
        WindowGroup {
            coordinator.rootView(navigationMenuViewModel: navigationMenuViewModel)
        }
    }
}

//@main
//struct FinalProjectApp: App {
//    
//    @StateObject var coordinator = Coordinator()
//    @StateObject var espViewModel = EspViewModel()
//    @StateObject var navigationMenuViewModel = NavigationMenuViewModel()
//    @StateObject var messageViewModel = MessageViewModel()
//    
//    init() {
//        espViewModel.messageViewModel = messageViewModel
//    }
//
//    var body: some Scene {
//        WindowGroup {
//            coordinator.rootView(
//                navigationMenuViewModel: navigationMenuViewModel,
//                espViewModel: espViewModel,
//                messageViewModel: messageViewModel
//            )
//            .frame(maxWidth: .infinity, maxHeight: .infinity)
//            .background(Color.gray.opacity(0.5))
//            .ignoresSafeArea()
//        }
//    }
//}
