//
//  HomePageView.swift
//  FinalProject
//
//  Created by Mykola Zabrotskyi on 19.11.2025.
//

import SwiftUI

struct HomePageView: View {
    
    @ObservedObject var espViewModel: EspViewModel
    @ObservedObject var historyViewModel: HistoryViewModel
    @ObservedObject var viewModel: HomePageViewModel
    
    var body: some View {
        Spacer()
        VStack() {
            TemperatureCardView(espViewModel: espViewModel)
            HumidityCardView(espViewModel: espViewModel)

            Picker("", selection: $viewModel.selectedChart) {
                ForEach(ChartMode.allCases) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .frame(width: 340)
            .padding(.horizontal)

            chartSection
        }
    }

    @ViewBuilder
    private var chartSection: some View {
        switch viewModel.selectedChart {
        case .temperature:
            TemperatureChartView(historyViewModel: historyViewModel)

        case .humidity:
            HumidityChartView(historyViewModel: historyViewModel)
        }
    }
}

#Preview {
    HomePageView(
        espViewModel: EspViewModel(),
        historyViewModel: HistoryViewModel(),
        viewModel: HomePageViewModel()
    )
}
