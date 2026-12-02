//
//  MainViewState.swift
//  carac
//
//  Created by Jordan on 02.03.2025.
//

import Foundation
import SwiftUI

enum HomeState: String, Identifiable {
    var id: String { rawValue }

    case createTraining
}

@MainActor
class MainViewState: ObservableObject {
    @Published var selectedState: HomeState?
    @Published var selectedExercise: Exercise?
    @Published var selectedTraining: Training?

    @Published var currentSession: SessionDraft? {
        didSet {
            guard currentSession?.id != oldValue?.id else { return }

            if let currentSession, currentSession.persistedSession == nil {
                workoutManager.start()
            } else {
                workoutManager.cancel()
            }
        }
    }

    @Published var sessionResult: SessionResult?
    private var pendingSessionResult: SessionResult?

    @Published var workoutSaveFailed = false

    private let workoutManager = WorkoutManager()

    func saveSession(result: SessionResult) {
        workoutManager.finish { [weak self] in
            self?.workoutSaveFailed = true
        }
        pendingSessionResult = result
        backHome()
    }

    func presentPendingSessionResult() {
        sessionResult = pendingSessionResult
        pendingSessionResult = nil
    }

    func backHome() {
        selectedState = nil
        selectedExercise = nil
        selectedTraining = nil
        currentSession = nil
    }
}
