//
//  SettingsViewModel.swift
//  FinalProject
//
//  Created by Mykola Zabrotskyi on 25.11.2025.
//

import SwiftUI
import Combine

class SettingsViewModel: ObservableObject {
    
    var settingsModel = SettingsModel()
    
    func changeLocation(location: String) {
        self.settingsModel.location = location
    }
}
