//
//  SettingsPageView.swift
//  FinalProject
//
//  Created by Mykola Zabrotskyi on 19.11.2025.
//

import SwiftUI

struct SettingsPageView: View {
    
    @ObservedObject var espViewModel: EspViewModel
    @StateObject var settingsViewModel: SettingsViewModel
    
    var body: some View {
        Spacer()
        VStack {
            Text("Налаштування")
                .padding(.top, 30)
                .font(.largeTitle)
                .fontWeight(.bold)
            List {
                HStack{
                    Text("Локація")
                    Spacer()
                    TextField("Місце", text: $settingsViewModel.settingsModel.location)
                        .multilineTextAlignment(.trailing)
                }
                HStack{
                    Text("Формат")
                    Spacer()

                    Picker("", selection: $espViewModel.temperatureUnit) {
                        ForEach(SettingsModel.TemperatureUnit.allCases) { unit in
                            Text(unit.title).tag(unit)
                        }
                    }

                }
            } // List
            .padding(.top, -40)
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
    SettingsPageView(espViewModel: EspViewModel(), settingsViewModel: SettingsViewModel())
        .border(.black)
}
