//
//  MessagePageView.swift
//  FinalProject
//
//  Created by Mykola Zabrotskyi on 19.11.2025.
//

import SwiftUI

struct MessagePageView: View {

    @ObservedObject var historyViewModel: HistoryViewModel

    var body: some View {
        Spacer()
        VStack {
            Text("Історія")
                .padding(.top, 30)
                .font(.largeTitle)
                .fontWeight(.bold)
            List(historyViewModel.items) { point in
                VStack(alignment: .leading) {
                    Text("Температура: \(Int(point.temperature))°C Вологість: \(Int(point.humidity))%")
                        .font(.headline)
                    Text(point.timestamp.formatted(date: .numeric, time: .shortened))
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 15))
            .scrollContentBackground(.hidden)
            .frame(width: 330)
        }
        .frame(width: 340, height: 550)
        .background(
            RoundedRectangle(cornerRadius: 15)
                .foregroundStyle(.white)
        )
    }
}

#Preview {
    MessagePageView(historyViewModel: HistoryViewModel())
        .border(.black)
}
