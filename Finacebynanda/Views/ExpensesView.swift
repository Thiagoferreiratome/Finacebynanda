import SwiftUI

struct ExpensesView: View {
    @Environment(FinanceViewModel.self) var viewModel
    @State private var selectedTab: ExpenseType = .fixed
    @State private var showAddExpense = false

    var currentExpenses: [Expense] {
        selectedTab == .fixed ? viewModel.fixedExpenses : viewModel.periodicExpenses
    }

    var currentTotal: Double {
        selectedTab == .fixed ? viewModel.totalFixedExpenses : viewModel.totalPeriodicExpenses
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                VStack(spacing: 0) {
                    // Segmented control
                    VStack(spacing: 0) {
                        Picker("Tipo", selection: $selectedTab) {
                            ForEach(ExpenseType.allCases) { type in
                                Text(type.rawValue).tag(type)
                            }
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)

                        // Total for selected type
                        HStack {
                            Text("Total \(selectedTab.rawValue)s")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text(currentTotal, format: .currency(code: "BRL"))
                                .font(.subheadline.bold())
                                .foregroundStyle(Color.primaryPink)
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 8)
                    }
                    .background(.white)
                    .shadow(color: .black.opacity(0.04), radius: 4, y: 2)

                    if currentExpenses.isEmpty {
                        emptyState
                    } else {
                        List {
                            ForEach(currentExpenses) { expense in
                                expenseRow(expense)
                                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                                    .listRowBackground(Color.clear)
                                    .listRowSeparator(.hidden)
                                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                        Button(role: .destructive) {
                                            viewModel.deleteExpense(expense)
                                        } label: {
                                            Label("Excluir", systemImage: "trash.fill")
                                        }
                                    }
                            }
                        }
                        .listStyle(.plain)
                        .background(Color.lightBackground)
                        .scrollContentBackground(.hidden)
                    }
                }
                .background(Color.lightBackground)

                // FAB
                Button {
                    showAddExpense = true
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
            .navigationTitle("Meus Gastos")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(isPresented: $showAddExpense) {
            AddExpenseView(defaultType: selectedTab)
        }
        .animation(.easeInOut(duration: 0.2), value: selectedTab)
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: selectedTab == .fixed ? "house.fill" : "sparkles")
                .font(.system(size: 52))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.primaryPink, .primaryPurple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Text("Nenhum gasto \(selectedTab.rawValue.lowercased())")
                .font(.title3.bold())
            Text("Toque no botão + para adicionar seu primeiro gasto \(selectedTab == .fixed ? "fixo" : "periódico").")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Spacer()
            Spacer()
        }
    }

    private func expenseRow(_ expense: Expense) -> some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(expense.category.color.opacity(expense.isActive ? 0.15 : 0.07))
                    .frame(width: 44, height: 44)
                Image(systemName: expense.category.icon)
                    .font(.callout)
                    .foregroundStyle(expense.category.color.opacity(expense.isActive ? 1 : 0.4))
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(expense.name)
                    .font(.subheadline.bold())
                    .foregroundStyle(expense.isActive ? .primary : .secondary)

                HStack(spacing: 6) {
                    Text(expense.category.rawValue)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    if let day = expense.dueDay {
                        Text("•")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        Text("Vence dia \(day)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 6) {
                Text(expense.amount, format: .currency(code: "BRL"))
                    .font(.subheadline.bold())
                    .foregroundStyle(expense.isActive ? .primary : .secondary)

                Toggle("", isOn: Binding(
                    get: { expense.isActive },
                    set: { _ in viewModel.toggleExpense(expense) }
                ))
                .labelsHidden()
                .tint(.primaryPink)
                .scaleEffect(0.75)
            }
        }
        .padding(14)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
        .opacity(expense.isActive ? 1 : 0.7)
    }
}
