//
//  Untitled.swift
//  SwiftfulThinkingAdvancedLearning
//
//  Created by Nar Rasaily on 3/17/26.
//
import SwiftUI

// 1. THE BUTTON STYLE STRUCT
// This defines how the button looks and behaves when pressed
struct PressableButtonStyle: ButtonStyle {
    
    let scaledAmount: CGFloat
    
    init(scaledAmount: CGFloat = 0.9) {
        self.scaledAmount = scaledAmount
    }
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .brightness(configuration.isPressed ? 0.05 : 0)
            .scaleEffect(configuration.isPressed ? scaledAmount : 1.0)
    }
}

// 2. VIEW EXTENSIONS
// These make it easier to apply your custom styles with one line of code
extension View {
    
    // Custom modifier for the "Pressable" effect [00:11:41]
    func withPressableStyle(scaledAmount: CGFloat = 0.9) -> some View {
        buttonStyle(PressableButtonStyle(scaledAmount: scaledAmount))
    }
    
    // Helper modifier for the blue button look used in the video [00:02:12]
    func withDefaultButtonFormatting() -> some View {
        self
            .font(.headline)
            .foregroundColor(.white)
            .frame(height: 55)
            .frame(maxWidth: .infinity)
            .background(Color.blue)
            .cornerRadius(10)
            .shadow(color: Color.blue.opacity(0.3), radius: 10, x: 0, y: 10)
    }
}

// 3. IMPLEMENTATION EXAMPLE
struct ButtonStyleBootcamp: View {
    var body: some View {
        Button(action: {
            // Action goes here
        }, label: {
            Text("Click Me")
                .withDefaultButtonFormatting()
        })
        // Apply the custom press effect here [00:13:42]
        .withPressableStyle(scaledAmount: 0.9)
        .padding(40)
    }
}

// 4. PREVIEW

#Preview {
    ButtonStyleBootcamp()
}
