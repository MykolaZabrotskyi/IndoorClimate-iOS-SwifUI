//
//  ChartEnum.swift
//  FinalProject
//
//  Created by Mykola Zabrotskyi on 26.11.2025.
//

enum ChartMode: String, CaseIterable, Identifiable {
    case temperature = "Температура"
    case humidity = "Вологість"

    var id: String { rawValue }
}
