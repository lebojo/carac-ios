import SwiftUI

extension Double {
    var trendFormatted: String {
        formatted(.percent.sign(strategy: .always()).precision(.fractionLength(1)))
    }

    func trend(from previous: Double) -> Double? {
        guard previous > 0 else { return nil }

        return (self - previous) / previous
    }

    fileprivate var trendColor: Color {
        let roundedTrend = (self * 1000).rounded()

        guard !roundedTrend.isNaN, roundedTrend != 0 else { return .primary }

        return roundedTrend > 0 ? .green : .red
    }
}

extension Text {
    func trendStyle(_ trend: Double) -> Text {
        bold().foregroundStyle(trend.trendColor)
    }
}
