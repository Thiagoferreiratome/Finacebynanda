import SwiftUI

struct SimulationView: View {
    @Environment(FinanceViewModel.self) var viewModel
    @State private var showAddGoal = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                if viewModel.savingsGoals.isEmpty {
                    emptyState
                        .background(Color.lightBackground)
                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            // Summary card
                            summaryCard
                                .padding(.horizontal, 16)
                                .padding(.top, 8)

                            // Goals list
                            VStack(spacing: 14) {
                                ForEach(viewModel.savingsGoals) { goal in
                                    NavigationLink(destination: GoalDetailView(goal: goal)) {
                                        goalCard(goal)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.bottom, 100)
                        }
                    }
                    .background(Color.lightBackground)
                }

                // FAB
                Button {
                    showAddGoal = true
                } label: {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [.primaryPink, .primaryPurple],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 60, height: 60)
                            .shadow(color: .primaryPink.opacity(0.4), radius: 10, y: 4)
                        Image(systemName: "plus")
                            .font(.title2.bold())
                            .foregroundStyle(.white)
                    }
                }
                .padding(.trailing, 20)
                .padding(.bottom, 20)
            }
            .navigationTitle("Simulação")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(isPresented: $showAddGoal) {
            AddGoalView()
        }
    }

    // MARK: - Summary Card

    private var summaryCard: some View {
        HStack(spacing: 0) {
            VStack(spacing: 4) {
                Text("\(viewModel.savingsGoals.count)")
                    .font(.title2.bold())
                    .foregroundStyle(Color.primaryPink)
                Text("Metas")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)

            Divider().frame(height: 36)

            VStack(spacing: 4) {
                Text("\(viewModel.savingsGoals.filter { $0.isCompleted }.count)")
                    .font(.title2.bold())
                    .foregroundStyle(.green)
                Text("Concluídas")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)

            Divider().frame(height: 36)

            VStack(spacing: 4) {
                Text(viewModel.availableAmount, format: .currency(code: "BRL"))
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(viewModel.availableAmount >= 0 ? Color.primaryPurple : Color.red)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Text("Disponível/mês")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 8)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }

    // MARK: - Goal Card

    private func goalCard(_ goal: SavingsGoal) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                Text(goal.emoji)
                    .font(.system(size: 36))
                    .frame(width: 54, height: 54)
                    .background(
                        LinearGradient(
                            colors: [.primaryPink.opacity(0.12), .primaryPurple.opacity(0.12)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 14))

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(goal.name)
                            .font(.subheadline.bold())
                            .lineLimit(1)
                        Spacer()
                        if goal.isCompleted {
                            Label("Concluída", systemImage: "checkmark.circle.fill")
                                .font(.caption2.bold())
                                .foregroundStyle(.green)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.green.opacity(0.1))
                                .clipShape(Capsule())
                        }
                    }

                    if !goal.description.isEmpty {
                        Text(goal.description)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }

                    HStack {
                        Text(goal.currentSaved, format: .currency(code: "BRL"))
                            .font(.caption.bold())
                            .foregroundStyle(Color.primaryPink)
                        Text("de")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(goal.targetAmount, format: .currency(code: "BRL"))
                            .font(.caption.bold())
                            .foregroundStyle(.secondary)
                    }
                }
            }

            // Progress bar
            VStack(alignment: .leading, spacing: 4) {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.primaryPink.opacity(0.12))
                            .frame(height: 8)
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: goal.isCompleted
                                        ? [.green, .green]
                                        : [.primaryPink, .primaryPurple],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geo.size.width * goal.progress, height: 8)
                    }
                }
                .frame(height: 8)

                HStack {
                    Text("Falta \(goal.remaining, format: .currency(code: "BRL"))")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(goal.progress * 100, specifier: "%.0f")% concluído")
                        .font(.caption2.bold())
                        .foregroundStyle(Color.primaryPink)
                }
            }
        }
        .padding(16)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 3)
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 20) {
            Spacer()
            Text("🎯")
                .font(.system(size: 72))
            Text("Nenhuma meta criada")
                .font(.title3.bold())
            Text("Crie uma meta de poupança e simule quanto você precisa guardar por mês para atingi-la.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Spacer()
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
