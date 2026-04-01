//
//  HomePageViewModel.swift
//  FinalProject
//
//  Created by Mykola Zabrotskyi on 26.11.2025.
//

import SwiftUI
import Combine

@MainActor
class HomePageViewModel: ObservableObject {

    @Published var selectedChart: ChartMode = .temperature

    func changeChart(_ mode: ChartMode) {
        selectedChart = mode
    }
}
