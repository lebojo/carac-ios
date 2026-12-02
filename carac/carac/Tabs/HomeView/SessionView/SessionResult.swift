import Foundation

struct SessionResult: Identifiable, Sendable {
    let id = UUID()
    let totalWeightPulled: Double
    let trend: Double?

    init(totalWeightPulled: Double, previousTotalWeightPulled: Double?) {
        self.totalWeightPulled = totalWeightPulled
        trend = previousTotalWeightPulled.flatMap { totalWeightPulled.trend(from: $0) }
    }
}
