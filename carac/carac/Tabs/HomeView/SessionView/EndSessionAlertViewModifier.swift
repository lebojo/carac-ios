//
//  EndSessionAlertViewModifier.swift
//  carac
//
//  Created by Jordan Chap on 03.11.2025.
//

import SwiftData
import SwiftUI

extension View {
    func endSessionAlert(
        isPresented: Binding<Bool>,
        sessionDraft: SessionDraft,
        type: EndSessionAlertViewModifier.EndSessionType
    ) -> some View {
        modifier(EndSessionAlertViewModifier(isPresented: isPresented, sessionDraft: sessionDraft, type: type))
    }
}

struct EndSessionAlertViewModifier: ViewModifier {
    @EnvironmentObject private var mainViewState: MainViewState

    @Environment(\.modelContext) var modelContext

    @Binding var isPresented: Bool

    let sessionDraft: SessionDraft
    let type: EndSessionType

    func body(content: Content) -> some View {
        content
            .alert(isPresented: $isPresented) {
                Alert(
                    title: Text(type.title),
                    message: Text(type.message),
                    primaryButton: .cancel(),
                    secondaryButton: .destructive(
                        Text(type.actionTitle),
                        action: {
                            guard type != .cancel else {
                                mainViewState.backHome()
                                return
                            }

                            saveSession(sessionModel: sessionDraft.persistedSession)
                        }
                    )
                )
            }
    }

    @MainActor
    private func previousTotalWeightPulled() -> Double? {
        let title = sessionDraft.training.title
        let date = sessionDraft.date
        let descriptor = FetchDescriptor<Session>(
            predicate: #Predicate { $0.date < date && $0.training?.title == title },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        let sessions = (try? modelContext.fetch(descriptor)) ?? []

        return sessions.lazy
            .map(\.totalWeightPulled)
            .first { $0 > 0 }
    }

    @MainActor
    private func saveSession(sessionModel: Session?) {
        let result = SessionResult(
            totalWeightPulled: sessionDraft.totalWeightPulled,
            previousTotalWeightPulled: previousTotalWeightPulled()
        )

        if let sessionModel {
            sessionModel.update(with: sessionDraft)
        } else {
            let sessionSave = Session(from: sessionDraft)
            modelContext.insert(sessionSave)
        }

        do {
            try modelContext.save()
            mainViewState.saveSession(result: result)
        } catch {
            print("Failed to save session")
        }
    }

    enum EndSessionType {
        case save
        case modify
        case cancel

        var title: LocalizedStringKey {
            switch self {
                case .save:
                    "Save session?"
                case .modify:
                    "Modify session?"
                case .cancel:
                    "Cancel session?"
            }
        }

        var message: LocalizedStringKey {
            switch self {
                case .save:
                    "Terminate the session now and save all your stats ?"
                case .modify:
                    "All data will be modified.\nThis cannot be undone."
                case .cancel:
                    "All data will be lost.\nThis cannot be undone."
            }
        }

        var actionTitle: LocalizedStringKey {
            switch self {
                case .save, .modify:
                    "Save"
                case .cancel:
                    "Confirm"
            }
        }
    }
}
