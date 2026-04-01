//
//  NavigationMenuViewModel.swift
//  FinalProject
//
//  Created by Mykola Zabrotskyi on 19.11.2025.
//

import SwiftUI
import Combine

class NavigationMenuViewModel: ObservableObject {
    
    @Published var currentView: Int

    init(currentView: Int = 1) {
        self.currentView = currentView
    }

    var homeImage: String {
        currentView == 1 ? "house.circle.fill" : "house.circle"
    }
    var homeImageColor: Color {
        currentView == 1 ? .blue : .gray
    }
    
    var messageImage: String {
        currentView == 2 ? "timer.circle.fill" : "timer.circle"
    }
    var messageImageColor: Color {
        currentView == 2 ? .blue : .gray
    }
    
    var gearshapeImage: String {
        currentView == 3 ? "gearshape.circle.fill" : "gearshape.circle"
    }
    var gearshapeImageColor: Color {
        currentView == 3 ? .blue : .gray
    }
}
