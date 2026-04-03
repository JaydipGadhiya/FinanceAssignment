//
//  SpendingChartView.swift
//  FinanceAssignment
//
//  Created by Jaydip Gadhiya on 03/04/26.
//


import SwiftUI

struct SliceData {
    let startAngle: Angle
    let endAngle: Angle
    let color: Color
    let category: TransactionCategory
    let amount: Double
}

struct SpendingChartView: View {
    let data: [(category: TransactionCategory, amount: Double)]

    @State private var selectedSlice: Int? = nil
    @State private var animationProgress: Double = 0

    private var total: Double { data.reduce(0) { $0 + $1.amount } }

    private var slices: [SliceData] {
        var currentAngle: Double = -90
        return data.prefix(6).map { item in
            let fraction = total > 0 ? item.amount / total : 0
            let sweep = fraction * 360 * animationProgress
            let start = Angle(degrees: currentAngle)
            let end = Angle(degrees: currentAngle + sweep)
            currentAngle += sweep
            return SliceData(
                startAngle: start,
                endAngle: end,
                color: AppColors.categoryColor(item.category),
                category: item.category,
                amount: item.amount
            )
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Spending Breakdown")
                .font(.headline)
                .padding(.horizontal)

            HStack(spacing: 20) {
                donutChart
                legend
            }
            .padding(.horizontal)
        }
        .padding(.vertical)
        .cardStyle()
        .padding(.horizontal)
        .onAppear {
            withAnimation(.easeOut(duration: 1.0)) {
                animationProgress = 1.0
            }
        }
    }

    private var donutChart: some View {
        ZStack {
            ForEach(Array(slices.enumerated()), id: \.offset) { index, slice in
                DonutSlice(startAngle: slice.startAngle, endAngle: slice.endAngle)
                    .foregroundColor(slice.color)
                    .scaleEffect(selectedSlice == index ? 1.05 : 1.0)
                    .onTapGesture {
                        withAnimation(.spring()) {
                            selectedSlice = selectedSlice == index ? nil : index
                        }
                    }
            }
            centerLabel
        }
        .frame(width: 130, height: 130)
    }

    private var centerLabel: some View {
        VStack(spacing: 2) {
            if let sel = selectedSlice, sel < slices.count {
                Text(slices[sel].category.rawValue)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                Text(AppFormatters.formatCurrency(slices[sel].amount))
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
            } else {
                Text("Total")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Text(AppFormatters.formatCurrency(total))
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
            }
        }
        .frame(width: 70)
    }

    private var legend: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(Array(data.prefix(5).enumerated()), id: \.offset) { _, item in
                HStack(spacing: 8) {
                    Circle()
                        .fill(AppColors.categoryColor(item.category))
                        .frame(width: 10, height: 10)
                    Text(item.category.rawValue)
                        .font(.caption)
                        .foregroundColor(.primary)
                    Spacer()
                    Text(total > 0 ? "\(Int(item.amount / total * 100))%" : "0%")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
}

struct DonutSlice: Shape {
    var startAngle: Angle
    var endAngle: Angle
    var lineWidth: CGFloat = 28

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(startAngle.degrees, endAngle.degrees) }
        set {
            startAngle = .degrees(newValue.first)
            endAngle = .degrees(newValue.second)
        }
    }

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2 - lineWidth / 2
        var path = Path()
        path.addArc(center: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: false)
        return path.strokedPath(.init(lineWidth: lineWidth, lineCap: .butt))
    }
}
