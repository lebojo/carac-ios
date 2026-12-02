//
//  SessionExercisesView.swift
//  carac
//
//  Created by Jordan Chap on 26.12.2025.
//

import SwiftUI

struct SessionExercisesView: View {
    @State private var containerWidth: CGFloat = 0

    @Binding var exercises: [ExerciseDraft]

    private static let minimumPageWidth: CGFloat = 380

    private var hasSeveralPagesVisible: Bool {
        Self.pagesCount(for: containerWidth) > 1
    }

    private var pageHorizontalPadding: CGFloat {
        hasSeveralPagesVisible ? 10 : 0
    }

    private static func pagesCount(for width: CGFloat) -> CGFloat {
        max(1, (width / minimumPageWidth).rounded(.down))
    }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 0) {
                ForEach($exercises) { exercise in
                    ExerciseDraftView(exercise: exercise)
                        .padding(.horizontal, pageHorizontalPadding)
                        .containerRelativeFrame(.horizontal) { length, _ in
                            length / Self.pagesCount(for: length)
                        }
                }
            }
            .scrollTargetLayout()
        }
        .caracBackground()
        .scrollTargetBehavior(.viewAligned)
        .onGeometryChange(for: CGFloat.self, of: \.size.width) { containerWidth = $0 }
        .modifier(NextPageDiscoveryViewModifier(isEnabled: !hasSeveralPagesVisible))
    }
}

#Preview {
    SessionExercisesView(
        exercises: .constant([sampleExerciseDraft, sampleExerciseDraft, sampleExerciseDraft])
    )
}
