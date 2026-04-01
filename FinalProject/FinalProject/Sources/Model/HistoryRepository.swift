//
//  HistoryRepository.swift
//  FinalProject
//
//  Created by Mykola Zabrotskyi on 26.11.2025.
//

import SwiftData
import Foundation

@MainActor
final class HistoryRepository {

    let container: ModelContainer

    init() {
        self.container = try! ModelContainer(for: HistoryPoint.self)
    }

    var context: ModelContext {
        container.mainContext
    }

    func addPoint(temperature: Double, humidity: Double) {
        let point = HistoryPoint(temperature: temperature, humidity: humidity)
        context.insert(point)
        try? context.save()
    }

    func loadAll() -> [HistoryPoint] {
        let descriptor = FetchDescriptor<HistoryPoint>(
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        return (try? context.fetch(descriptor)) ?? []
    }

    func clearAll() {
        if let results = try? context.fetch(FetchDescriptor<HistoryPoint>()) {
            for item in results { context.delete(item) }
            try? context.save()
        }
    }
}
