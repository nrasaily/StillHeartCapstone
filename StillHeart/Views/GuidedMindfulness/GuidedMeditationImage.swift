import SwiftUI
import UIKit

struct GuidedMeditationImage: View {

    let imageName: String?
    var height: CGFloat = 220

    var body: some View {

        GeometryReader { geometry in

            ZStack {

                if let imageName,
                   let image = UIImage(named: imageName) {

                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()

                } else {

                    LinearGradient(
                        colors: [
                            Color.teal.opacity(0.8),
                            Color.blue.opacity(0.4),
                            Color.black.opacity(0.8)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )

                    Image(systemName: "leaf.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(.white)
                }
            }
            .frame(
                width: geometry.size.width,
                height: geometry.size.height
            )
            .clipped()
        }
        .frame(height: height)
        .clipShape(
            RoundedRectangle(cornerRadius: 24)
        )
        .accessibilityHidden(true)
    }
}
