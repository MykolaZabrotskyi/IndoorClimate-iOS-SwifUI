//
//  MessageDataModel.swift
//  FinalProject
//
//  Created by Mykola Zabrotskyi on 26.11.2025.
//
//
import SwiftData
import Foundation

@Model
class MessageDataModel {
    @Attribute(.unique) var id: UUID
    var date: Date
    var text: String

    init(text: String, date: Date = .now) {
        self.id = UUID()
           self.text = text
        self.date = date
    }
}
