//
//  TemperatureChartView.swift
//  FinalProject
//
//  Created by Mykola Zabrotskyi on 26.11.2025.
//

import SwiftUI
import Charts

struct TemperatureChartView: View {

    @ObservedObject var historyViewModel: HistoryViewModel

    var body: some View {
        VStack(alignment: .leading) {
            Chart(historyViewModel.items) { point in
                LineMark(
                    x: .value("Час", point.timestamp),
                    y: .value("Температура", point.temperature)
                )
                .foregroundStyle(.blue)
                .interpolationMethod(.catmullRom)
            }
            .frame(height: 260)
            .padding(.horizontal)
            .chartYAxis {
                AxisMarks(position: .leading)
            }
            .chartXAxis {
                AxisMarks(values: .automatic) {
                    AxisGridLine()
                    AxisValueLabel(format: .dateTime.hour().minute())
                }
            }
        } // VStack
        .frame(width: 340, height: 300)
        .background(
            RoundedRectangle(cornerRadius: 15)
                .foregroundStyle(.white)
        )
    }
}

#Preview {
    TemperatureChartView(historyViewModel: HistoryViewModel())
        .frame(height: 350)
        .border(.black)
}
