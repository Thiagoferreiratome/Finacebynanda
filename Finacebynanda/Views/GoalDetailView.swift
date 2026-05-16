import SwiftUI

struct GoalDetailView: View {
    @Environment(FinanceViewModel.self) var viewModel
    @Environment(\.dismiss) var dismiss

    @State var goal: SavingsGoal

    enum SimMode: String, CaseIterable {
        case byContribution = "Quanto vou poupar?"
        case byDeadline = "Quando quero atingir?"
    }

    @State private var simMode: SimMode = .byContribution
    @State private var monthlyContributionText: String = ""
    @State private var targetMonths: Int = 12
    @State private var updateSavedText: String = ""
    @State private var showUpdateSaved = false

    var parsedContribution: Double? {
        let cleaned = monthlyContributionText
            .replacingOccurrences(of: "R$", with: "")
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: ".", with: "")
            .replacingOccurrences(of: ",", with: ".")
        return Double(cleaned)
    }

    var simulationMonths: Int? {
        guard simMode == .byContribution,
              let contribution = parsedContribution, contribution > 0 else { return nil }
        return viewModel.monthsToReachGoal(remaining: goal.remaining, monthlyContribution: contribution)
    }

    var simulationMonthlyAmount: Double? {
        guard simMode == .byDeadline, targetMonths > 0 else { return nil }
        return viewModel.monthlyContributionNeeded(remaining: goal.remaining, targetMonths: targetMonths)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Goal header card
                goalHeaderCard

                // Progress card
                progressCard

                // Simulation card
                simulationCard

                // Update savings card
                updateSavingsCard

                // Delete button
                Button(role: .destructive) {
                    viewModel.deleteGoal(goal)
                    dismiss()
                } label: {
                    Label("Excluir Meta", systemImage: "trash")
                        .font(.subheadline)
                        .foregroundStyle(.red)
                        .frame(maxWidth: .infinity)
                        .padding(14)
                        .background(Color.red.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            .padding(16)
            .padding(.bottom, 32)
        }
        .background(Color.lightBackground)
        .navigationTitle(goal.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Goal Header

    private var goalHeaderCard: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.primaryPink, .primaryPurple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 80, height: 80)
                    .shadow(color: .primaryPink.opacity(0.3), radius: 12, y: 4)
                Text(goal.emoji)
                    .font(.system(size: 38))
            }

            VStack(spacing: 4) {
                Text(goal.name)
                    .font(.title3.bold())
                if !goal.description.isEmpty {
                    Text(goal.description)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }

            HStack(spacing: 24) {
                goalStat(
                    label: "Meta total",
                    value: goal.targetAmount,
                    color: .primaryPurple
                )
                Divider().frame(height: 32)
                goalStat(
                    label: "Já guardado",
                    value: goal.currentSaved,
                    color: .green
                )
                Divider().frame(height: 32)
                goalStat(
                    label: "Falta",
                    value: goal.remaining,
                    color: .primaryPink
                )
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
    }

    private func goalStat(label: String, value: Double, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value, format: .currency(code: "BRL"))
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Progress

    private var progressCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Progresso")
                    .font(.headline)
                Spacer()
                Text("\(goal.progress * 100, specifier: "%.1f")%")
                    .font(.headline.bold())
                    .foregroundStyle(Color.primaryPink)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.primaryPink.opacity(0.12))
                        .frame(height: 14)
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [.primaryPink, .primaryPurple],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geo.size.width * goal.progress, height: 14)
                }
            }
            .frame(height: 14)

            if goal.isCompleted {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                    Text("Meta atingida! Parabéns! 🎉")
                        .font(.subheadline.bold())
                        .foregroundStyle(.green)
                }
            }
        }
        .padding(20)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
    }

    // MARK: - Simulation

    private var simulationCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Simulação")
                .font(.headline)

            // Available per month info
            HStack {
                Image(systemName: "info.circle.fill")
                    .foregroundStyle(Color.primaryPink)
                Text("Disponível no seu orçamento: ")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                + Text(viewModel.availableAmount, format: .currency(code: "BRL"))
                    .font(.caption.bold())
                    .foregroundStyle(viewModel.availableAmount >= 0 ? Color.primaryPink : Color.red)
            }
            .padding(10)
            .background(Color.primaryPink.opacity(0.06))
            .clipShape(RoundedRectangle(cornerRadius: 10))

            Picker("Modo", selection: $simMode) {
                ForEach(SimMode.allCases, id: \.self) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)

            if simMode == .byContribution {
                byContributionSection
            } else {
                byDeadlineSection
            }
        }
        .padding(20)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
        .animation(.easeInOut(duration: 0.2), value: simMode)
    }

    private var byContributionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quanto você vai poupar por mês?")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack {
                Text("R$")
                    .font(.headline)
                    .foregroundStyle(.secondary)
                TextField("0,00", text: $monthlyContributionText)
                    .textFieldStyle(.plain)
                    .keyboardType(.decimalPad)
                    .font(.system(size: 22, weight: .bold))
            }
            .padding(12)
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 10))

            if let months = simulationMonths {
                resultCard(months: months, monthlyAmount: parsedContribution ?? 0)
            }
        }
    }

    private var byDeadlineSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Em quantos meses quer atingir a meta?")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack(spacing: 16) {
                Stepper("\(targetMonths) meses", value: $targetMonths, in: 1...360)
                    .font(.body)
            }
            .padding(12)
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 10))

            if let monthly = simulationMonthlyAmount {
                resultCard(months: targetMonths, monthlyAmount: monthly)
            }
        }
    }

    private func resultCard(months: Int, monthlyAmount: Double) -> some View {
        let targetDate = viewModel.projectedDate(months: months)
        let years = months / 12
        let remainingMonths = months % 12

        var durationText = ""
        if years > 0 { durationText += "\(years) ano\(years > 1 ? "s" : "")" }
        if years > 0 && remainingMonths > 0 { durationText += " e " }
        if remainingMonths > 0 { durationText += "\(remainingMonths) mês\(remainingMonths > 1 ? "es" : "")" }
        if months == 0 { durationText = "Meta já atingida!" }

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: "sparkles")
                    .foregroundStyle(Color.primaryPink)
                Text("Resultado da simulação")
                    .font(.subheadline.bold())
                    .foregroundStyle(Color.primaryPink)
            }

            Divider()

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Tempo para atingir")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(durationText)
                        .font(.subheadline.bold())
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Poupar por mês")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(monthlyAmount, format: .currency(code: "BRL"))
                        .font(.subheadline.bold())
                        .foregroundStyle(Color.primaryPink)
                }
            }

            HStack {
                Image(systemName: "calendar")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("Previsão: ")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                + Text(targetDate, format: .dateTime.month(.wide).year())
                    .font(.caption.bold())
            }

            // Affordability indicator
            let canAfford = monthlyAmount <= viewModel.availableAmount
            HStack(spacing: 6) {
                Image(systemName: canAfford ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                    .foregroundStyle(canAfford ? Color.green : Color.orange)
                Text(canAfford ? "Cabe no seu orçamento atual!" : "Acima do disponível no orçamento")
                    .font(.caption)
                    .foregroundStyle(canAfford ? Color.green : Color.orange)
            }
        }
        .padding(14)
        .background(Color.primaryPink.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.primaryPink.opacity(0.2), lineWidth: 1)
        )
    }

    // MARK: - Update Savings

    private var updateSavingsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Atualizar valor guardado")
                .font(.headline)

            if showUpdateSaved {
                HStack {
                    Text("R$")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    TextField("Novo valor guardado", text: $updateSavedText)
                        .textFieldStyle(.plain)
                        .keyboardType(.decimalPad)
                        .font(.system(size: 20, weight: .bold))
                }
                .padding(12)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 10))

                HStack(spacing: 10) {
                    Button("Cancelar") {
                        showUpdateSaved = false
                        updateSavedText = ""
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(12)
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                    Button("Salvar") {
                        let cleaned = updateSavedText
                            .replacingOccurrences(of: ".", with: "")
                            .replacingOccurrences(of: ",", with: ".")
                        if let value = Double(cleaned), value >= 0 {
                            goal.currentSaved = value
                            viewModel.updateGoal(goal)
                        }
                        showUpdateSaved = false
                        updateSavedText = ""
                    }
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(12)
                    .background(Color.primaryPink)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            } else {
                Button {
                    updateSavedText = String(format: "%.2f", goal.currentSaved)
                        .replacingOccurrences(of: ".", with: ",")
                    showUpdateSaved = true
                } label: {
                    Label("Atualizar valor guardado", systemImage: "pencil.circle.fill")
                        .font(.subheadline)
                        .foregroundStyle(Color.primaryPink)
                        .frame(maxWidth: .infinity)
                        .padding(12)
                        .background(Color.primaryPink.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
        }
        .padding(20)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
        .animation(.easeInOut(duration: 0.2), value: showUpdateSaved)
    }
}
