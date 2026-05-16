import SwiftUI
import Charts

struct DashboardView: View {
    @Environment(FinanceViewModel.self) var viewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    headerView

                    if viewModel.salary == 0 {
                        noSalaryPrompt
                    } else {
                        salaryCard

                        HStack(spacing: 12) {
                            summaryCard(
                                title: "Total Gastos",
                                value: viewModel.totalExpenses,
                                icon: "arrow.down.circle.fill",
                                iconColor: .red
                            )
                            summaryCard(
                                title: "Disponível",
                                value: viewModel.availableAmount,
                                icon: "arrow.up.circle.fill",
                                iconColor: viewModel.availableAmount >= 0 ? Color.green : Color.red
                            )
                        }

                        if viewModel.expensesByCategory.isEmpty {
                            emptyChartPrompt
                        } else {
                            donutChartCard
                            categoryBreakdownCard
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 32)
            }
            .background(Color.lightBackground)
            .navigationBarHidden(true)
        }
    }

    // MARK: - Header

    private var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Olá, Nanda! 💕")
                    .font(.title2.bold())
                Text(Date(), format: .dateTime.day().month(.wide).year())
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.primaryPink, .primaryPurple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 44, height: 44)
                Text("N")
                    .font(.title3.bold())
                    .foregroundStyle(.white)
            }
        }
        .padding(.top, 8)
    }

    // MARK: - No Salary Prompt

    private var noSalaryPrompt: some View {
        VStack(spacing: 16) {
            Image(systemName: "banknote.fill")
                .font(.system(size: 52))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.primaryPink, .primaryPurple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Text("Configure seu salário")
                .font(.title3.bold())
            Text("Vá em Ajustes e informe seu salário mensal para começar a controlar seus gastos.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(36)
        .frame(maxWidth: .infinity)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
    }

    // MARK: - Salary Card

    private var salaryCard: some View {
        ZStack(alignment: .leading) {
            LinearGradient(
                colors: [.primaryPink, .primaryPurple],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .clipShape(RoundedRectangle(cornerRadius: 20))

            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Salário Mensal")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.8))
                        Text(viewModel.salary, format: .currency(code: "BRL"))
                            .font(.system(size: 30, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    Spacer()
                    Image(systemName: "banknote.fill")
                        .font(.largeTitle)
                        .foregroundStyle(.white.opacity(0.4))
                }

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Comprometido: \(viewModel.expensePercentage, specifier: "%.1f")%")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.8))
                        Spacer()
                        Text("Livre: \(max(100 - viewModel.expensePercentage, 0), specifier: "%.1f")%")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.8))
                    }

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(.white.opacity(0.3))
                                .frame(height: 8)
                            Capsule()
                                .fill(.white)
                                .frame(
                                    width: geo.size.width * (viewModel.expensePercentage / 100),
                                    height: 8
                                )
                        }
                    }
                    .frame(height: 8)
                }
            }
            .padding(20)
        }
        .frame(height: 155)
    }

    // MARK: - Summary Cards

    private func summaryCard(title: String, value: Double, icon: String, iconColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(iconColor)

            Text(value, format: .currency(code: "BRL"))
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(value < 0 ? .red : .primary)
                .lineLimit(1)
                .minimumScaleFactor(0.5)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }

    // MARK: - Empty Chart

    private var emptyChartPrompt: some View {
        VStack(spacing: 14) {
            Image(systemName: "chart.pie.fill")
                .font(.system(size: 44))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.primaryPink, .primaryPurple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Text("Nenhum gasto cadastrado")
                .font(.headline)
            Text("Adicione seus gastos na aba 'Gastos' para ver o gráfico.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(36)
        .frame(maxWidth: .infinity)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
    }

    // MARK: - Donut Chart

    private var donutChartCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Distribuição de Gastos")
                .font(.headline)

            HStack(alignment: .center, spacing: 16) {
                Chart(viewModel.expensesByCategory, id: \.category) { item in
                    SectorMark(
                        angle: .value("Valor", item.amount),
                        innerRadius: .ratio(0.618),
                        angularInset: 2.0
                    )
                    .foregroundStyle(item.category.color)
                    .cornerRadius(4)
                }
                .frame(width: 150, height: 150)
                .chartLegend(.hidden)

                VStack(alignment: .leading, spacing: 8) {
                    ForEach(viewModel.expensesByCategory.prefix(6), id: \.category) { item in
                        HStack(spacing: 6) {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(item.category.color)
                                .frame(width: 10, height: 10)
                            Text(item.category.rawValue)
                                .font(.caption)
                                .lineLimit(1)
                            Spacer()
                            Text("\(item.percentage, specifier: "%.0f")%")
                                .font(.caption.bold())
                        }
                    }
                    if viewModel.expensesByCategory.count > 6 {
                        Text("+\(viewModel.expensesByCategory.count - 6) mais")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(20)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
    }

    // MARK: - Category Breakdown

    private var categoryBreakdownCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Detalhamento por Categoria")
                .font(.headline)

            ForEach(viewModel.expensesByCategory, id: \.category) { item in
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(item.category.color.opacity(0.15))
                            .frame(width: 40, height: 40)
                        Image(systemName: item.category.icon)
                            .font(.callout)
                            .foregroundStyle(item.category.color)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.category.rawValue)
                            .font(.subheadline)
                            .fontWeight(.medium)

                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(item.category.color.opacity(0.15))
                                    .frame(height: 5)
                                Capsule()
                                    .fill(item.category.color)
                                    .frame(
                                        width: geo.size.width * (item.percentage / 100),
                                        height: 5
                                    )
                            }
                        }
                        .frame(height: 5)
                    }

                    VStack(alignment: .trailing, spacing: 2) {
                        Text(item.amount, format: .currency(code: "BRL"))
                            .font(.subheadline.bold())
                        Text("\(item.percentage, specifier: "%.1f")%")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(20)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
    }
}
