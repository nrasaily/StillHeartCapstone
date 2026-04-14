//
//  Color.swift
//  StillHeart
//
//  Created by Nar Rasaily on 4/11/26.
//
import SwiftUI
import UIKit
extension Color {

    init(hex: String) {

        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)

        var int: UInt64 = 0

        Scanner(string: hex).scanHexInt64(&int)

        let a, r, g, b: UInt64

        switch hex.count {

        case 3: // RGB (12-bit)

            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)

        case 6: // RGB (24-bit)

            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)

        case 8: // ARGB (32-bit)

            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)

        default:

            (a, r, g, b) = (1, 1, 1, 0)

        }

        

        self.init(

            .sRGB,

            red: Double(r) / 255,

            green: Double(g) / 255,

            blue:  Double(b) / 255,

            opacity: Double(a) / 255

        )

    }

func toHex() -> String {

        let uiColor = UIColor(self)

        var red: CGFloat = 0

        var green: CGFloat = 0

        var blue: CGFloat = 0

        var alpha: CGFloat = 0

        

        guard uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else { return "#000000" }

        

        return String(

            format: "#%02lX%02lX%02lX",

            lroundf(Float(red * 255)),

            lroundf(Float(green * 255)),

            lroundf(Float(blue * 255))

        )

    }

}


struct Backgrounds {

    // gradient generator: https://angrytools.com/gradient/

    

    static var gradient1 = LinearGradient(

        gradient: Gradient(colors: [

            Color(hex: "#2F4E67"),

            Color(hex: "#3E627C"),

            Color(hex: "#4D7792"),

            Color(hex: "#5D8DA8"),

            Color(hex: "#6DA3BE")

        ]),

        startPoint: .bottom,  // "to top" in CSS becomes .bottom to .top in SwiftUI

        endPoint: .top

    )

    

    

    static var gradient2 = LinearGradient(

        gradient: Gradient(colors: [

            Color(hex: "#716B83"),

            Color(hex: "#8D8DA9"),

            Color(hex: "#A5A5CA"),

        ]),

        startPoint: .bottom,  // "to top" in CSS becomes .bottom to .top in SwiftUI

        endPoint: .top

    )

static var gradient3 = LinearGradient(

        gradient: Gradient(colors: [

            Color(hex: "#716B83"),

            Color(hex: "#2F7E9A"),

            Color(hex: "#3B8D99"),

        ]),

        startPoint: .bottom,  // "to top" in CSS becomes .bottom to .top in SwiftUI

        endPoint: .top

    )

    

    

    // green gradient

    static var gradientCompleted = LinearGradient(

        gradient: Gradient(colors: [

            Color(hex: "#7b9e82"),

            Color(hex: "#daf0df"),

        ]),

        startPoint: .bottomLeading,

        endPoint: .topTrailing

    )

    

    

}

