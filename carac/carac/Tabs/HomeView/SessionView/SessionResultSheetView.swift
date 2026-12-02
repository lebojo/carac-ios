import SwiftUI

struct SessionResultSheetView: View {
    @Environment(\.dismiss) private var dismiss

    let result: SessionResult

    var body: some View {
        VStack(spacing: 24) {
            Text("Well done!")
                .font(.largeTitle.bold())

            HallOfGloryView(totalWeightPulled: result.totalWeightPulled)

            if let trend = result.trend {
                VStack {
                    Text("Compared to last session")
                        .foregroundStyle(.secondary)

                    Text(trend.trendFormatted)
                        .font(.largeTitle)
                        .trendStyle(trend)
                }
            }

            Button("Done") {
                dismiss()
            }
            .glassButton()
        }
        .multilineTextAlignment(.center)
        .workoutSaveFailedAlert()
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .caracBackground()
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    SessionResultSheetView(result: SessionResult(totalWeightPulled: 1250, previousTotalWeightPulled: 1000))
}
