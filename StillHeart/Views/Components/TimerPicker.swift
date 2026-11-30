import SwiftUI

struct TimerPicker: View {

    @Binding var selectedMinutes: Int

    private let durations = [
        0, 2, 5, 10, 15, 20,
        30, 45, 60, 90, 120
    ]

    var body: some View {

        VStack(spacing: 12) {

            Text("Session Duration")
                .font(.headline)

            Picker("Duration", selection: $selectedMinutes) {

                ForEach(durations, id: \.self) { minutes in

                    Text(
                        minutes == 0
                        ? "No Timer"
                        : "\(minutes) min"
                    )
                    .tag(minutes)
                }
            }
            .pickerStyle(.wheel)
            .frame(height: 180)
            .clipped()
        }
    }
}

#Preview {
    @Previewable @State var minutes = 15

    TimerPicker(selectedMinutes: $minutes)
}
