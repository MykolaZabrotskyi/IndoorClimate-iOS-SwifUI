//
//  HistoryViewModel.swift
//  FinalProject
//
//  Created by Mykola Zabrotskyi on 26.11.2025.
//

import SwiftUI
import SwiftData
import Combine

@MainActor
final class HistoryViewModel: ObservableObject {

    @Published var items: [HistoryPoint] = []

    private let repo = HistoryRepository()

    init() {
        load()
    }

    func load() {
        items = repo.loadAll()
    }

    func addPoint(temperature: Double, humidity: Double) {
        repo.addPoint(temperature: temperature, humidity: humidity)
        load()
    }

    func clear() {
        repo.clearAll()
        load()
    }
}
