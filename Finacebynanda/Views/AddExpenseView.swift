import SwiftUI

struct AddExpenseView: View {
    @Environment(FinanceViewModel.self) var viewModel
    @Environment(\.dismiss) var dismiss

    let defaultType: ExpenseType

    @State private var name: String = ""
    @State private var amountText: String = ""
    @State private var category: ExpenseCategory = .other
    @State private var type: ExpenseType = .fixed
    @State private var dueDay: Int = 1
    @State private var showError = false

    init(defaultType: ExpenseType = .fixed) {
        self.defaultType = defaultType
        _type = State(initialValue: defaultType)
    }

    var parsedAmount: Double? {
        let cleaned = amountText
            .replacingOccurrences(of: "R$", with: "")
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: ".", with: "")
            .replacingOccurrences(of: ",", with: ".")
            .trimmingCharacters(in: .whitespaces)
        return Double(cleaned)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Type selector
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Tipo de gasto", systemImage: "tag.fill")
                            .font(.subheadline.bold())
                            .foregroundStyle(Color.primaryPink)

                        Picker("Tipo", selection: $type) {
                            ForEach(ExpenseType.allCases) { t in
                                Text(t.rawValue).tag(t)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    .padding(16)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .shadow(color: .black.opacity(0.04), radius: 6)

                    // Name
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Nome do gasto", systemImage: "pencil")
                            .font(.subheadline.bold())
                            .foregroundStyle(Color.primaryPink)

                        TextField("Ex: Aluguel, Academia...", text: $name)
                            .textFieldStyle(.plain)
                            .padding(12)
                            .background(Color(.systemGray6))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .padding(16)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .shadow(color: .black.opacity(0.04), radius: 6)

                    // Amount
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Valor", systemImage: "brazilianrealsign.circle.fill")
                            .font(.subheadline.bold())
                            .foregroundStyle(Color.primaryPink)

                        HStack {
                            Text("R$")
                                .font(.headline)
                                .foregroundStyle(.secondary)
                            TextField("0,00", text: $amountText)
                                .textFieldStyle(.plain)
                                .keyboardType(.decimalPad)
                                .font(.system(size: 24, weight: .bold))
                        }
                        .padding(12)
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .padding(16)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .shadow(color: .black.opacity(0.04), radius: 6)

                    // Category
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Categoria", systemImage: "square.grid.2x2.fill")
                            .font(.subheadline.bold())
                            .foregroundStyle(Color.primaryPink)

                        LazyVGrid(columns: Array(repeating: .init(.flexible()), count: 5), spacing: 10) {
                            ForEach(ExpenseCategory.allCases) { cat in
                                categoryButton(cat)
                            }
                        }
                    }
                    .padding(16)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .shadow(color: .black.opacity(0.04), radius: 6)

                    // Due day (only for fixed)
                    if type == .fixed {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Dia de vencimento", systemImage: "calendar")
                                .font(.subheadline.bold())
                                .foregroundStyle(Color.primaryPink)

                            HStack {
                                Stepper("Dia \(dueDay)", value: $dueDay, in: 1...31)
                                    .font(.body)
                            }
                        }
                        .padding(16)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .shadow(color: .black.opacity(0.04), radius: 6)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }

                    if showError {
                        Text("Preencha todos os campos corretamente.")
                            .font(.caption)
                            .foregroundStyle(.red)
                            .padding(.horizontal)
                    }

                    // Save button
                    Button(action: save) {
                        Text("Adicionar Gasto")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(16)
                            .background(
                                LinearGradient(
                                    colors: [.primaryPink, .primaryPurple],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .padding(.top, 4)
                }
                .padding(16)
                .animation(.easeInOut(duration: 0.2), value: type)
            }
            .background(Color.lightBackground)
            .navigationTitle("Novo Gasto")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                        .foregroundStyle(Color.primaryPink)
                }
            }
        }
    }

    private func categoryButton(_ cat: ExpenseCategory) -> some View {
        let isSelected = category == cat
        return VStack(spacing: 4) {
            ZStack {
                Circle()
                    .fill(isSelected ? cat.color : cat.color.opacity(0.12))
                    .frame(width: 44, height: 44)
                Image(systemName: cat.icon)
                    .font(.body)
                    .foregroundStyle(isSelected ? .white : cat.color)
            }
            Text(cat.rawValue)
                .font(.system(size: 8))
                .foregroundStyle(isSelected ? cat.color : .secondary)
                .lineLimit(1)
        }
        .onTapGesture { category = cat }
    }

    private func save() {
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty,
              let amount = parsedAmount, amount > 0 else {
            showError = true
            return
        }

        let expense = Expense(
            name: name.trimmingCharacters(in: .whitespaces),
            amount: amount,
            category: category,
            type: type,
            dueDay: type == .fixed ? dueDay : nil
        )
        viewModel.addExpense(expense)
        dismiss()
    }
}
