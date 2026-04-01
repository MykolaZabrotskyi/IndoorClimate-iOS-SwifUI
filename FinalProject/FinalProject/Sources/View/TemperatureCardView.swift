//
//  TemperatureCardView.swift
//  FinalProject
//
//  Created by Mykola Zabrotskyi on 18.11.2025.
//

import SwiftUI

struct TemperatureCardView: View {
    
    @ObservedObject var espViewModel: EspViewModel
    
    var body: some View {
        VStack {
            Spacer()
            HStack() {
                Image(systemName: espViewModel.thermometerImage.image)
                    .foregroundStyle(espViewModel.temperatureProperties.color)
                    .font(Font.system(size: 60))
                    .padding(.leading, 30)
                Spacer()
                VStack {
                    Text(espViewModel.formattedTemp)
                        .foregroundStyle(espViewModel.temperatureProperties.color)
                        .fontWeight(.bold)
                        .font(.title)
                    Text(espViewModel.temperatureProperties.description)
                        .font(Font.system(size: 15))
                        .fontWeight(.semibold)
                        .foregroundStyle(espViewModel.temperatureProperties.color)
                        .opacity(0.5)
                } // VStack
                Spacer()
            } // HStack
            Spacer()
            Gauge(value: espViewModel.temperature, in: -40.0...80.0) {
            }
            .tint(
                LinearGradient(
                    colors: [.white, espViewModel.temperatureProperties.color],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .animation(.easeInOut(duration: 1.0), value: espViewModel.temperatureProperties.color)
            .frame(width: 340)
        } // VStack
        .frame(width: 350, height: 125)
        .background(
            RoundedRectangle(cornerRadius: 15)
                .foregroundStyle(Color.white)
        )
        
    }
}

#Preview {
    TemperatureCardView(espViewModel: EspViewModel())
        .border(
            Color.black
        )
}
