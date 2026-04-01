//
//  HumidityCardView.swift
//  FinalProject
//
//  Created by Mykola Zabrotskyi on 18.11.2025.
//

import SwiftUI

struct HumidityCardView: View {
    
    @ObservedObject var espViewModel: EspViewModel
    
    var body: some View {
        VStack {
            Spacer()
            HStack() {
                Image(systemName: "humidity")
                    .foregroundStyle(.cyan)
                    .font(Font.system(size: 60))
                    .padding(.leading, 20)
                Spacer()
                VStack {
                    Text(espViewModel.formattedHum)
                        .fontWeight(.bold)
                        .font(.title)
                    Text(espViewModel.humidityProperties.description)
                        .font(Font.system(size: 15))
                        .fontWeight(.semibold)
                        .opacity(0.5)
                } // VStack
                Spacer()
            } // HStack
            Spacer()
            Gauge(value: espViewModel.humidity, in: 0.0...100.0) { }
                .frame(width: 340)
                .tint(
                    LinearGradient(
                        colors: [.white, .blue],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
        } // VStack
        .frame(width: 350, height: 125)
        .background(
            RoundedRectangle(cornerRadius: 15)
                .foregroundStyle(Color.white)
        )
    }
}

#Preview {
    HumidityCardView(espViewModel: EspViewModel())
        .border(
            Color.black
        )
}
