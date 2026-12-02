import SwiftUI

extension View {
    func workoutSaveFailedAlert() -> some View {
        modifier(WorkoutSaveFailedAlertModifier())
    }
}

struct WorkoutSaveFailedAlertModifier: ViewModifier {
    @EnvironmentObject private var mainViewState: MainViewState

    func body(content: Content) -> some View {
        content
            .alert("Workout not saved", isPresented: $mainViewState.workoutSaveFailed) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Your session is saved in Carac, but the workout could not be recorded in Apple Fitness.")
            }
    }
}
