//
//  User.swift
//  StillHeart
//
//  SwiftData model for app users.
//

import Foundation
import SwiftData

@Model
final class User {
    // A stable identifier is synthesized automatically by SwiftData,
    // but if you want an explicit UUID you can keep this property too.
    var id: UUID
    var firstName: String
    var lastName: String
    var email: String
    var password: String

    init(firstName: String, lastName: String, email: String, password: String) {
        self.id = UUID()
        self.firstName = firstName
        self.lastName = lastName
        self.email = email.lowercased()
        self.password = password
    }
}
