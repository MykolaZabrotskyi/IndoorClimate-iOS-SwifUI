//
//  MessageRepository.swift
//  FinalProject
//
//  Created by Mykola Zabrotskyi on 26.11.2025.
//

import SwiftData
import SwiftUI

@MainActor
class MessageRepository {

    let container: ModelContainer

    init() {
        self.container = try! ModelContainer(for: MessageDataModel.self)
    }

    var context: ModelContext {
        container.mainContext
    }

    func loadAllMessages() throws -> [MessageDataModel] {
        let descriptor = FetchDescriptor<MessageDataModel>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }

    func saveMessage(text: String) {
        let message = MessageDataModel(text: text)
        context.insert(message)

        do {
            try context.save()
        } catch {
            print("Error saving message: \(error)")
        }
    }
}
