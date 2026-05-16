import SwiftUI

struct AddGoalView: View {
    @Environment(FinanceViewModel.self) var viewModel
    @Environment(\.dismiss) var dismiss

    @State private var name: String = ""
    @State private var description: String = ""
    @State private var targetText: String = ""
    @State private var savedText: String = ""
    @State private var emoji: String = "🎯"
    @State private var showError = false

    let emojis = ["🎯", "🚗", "🏠", "✈️", "💍", "📱", "🎓", "🏖️", "💄", "🐾", "🏋️", "🎸"]

    var parsedTarget: Double? {
        parseAmount(targetText)
    }

    var parsedSaved: Double? {
        let s = parseAmount(savedText)
        return s ?? 0
    }

    private func parseAmount(_ text: String) -> Double? {
        let cleaned = text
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
                    // Emoji picker
                    VStack(alignment: .leading, spacing: 10) {
                        Label("Escolha um emoji", systemImage: "face.smiling.fill")
                            .font(.subheadline.bold())
                            .foregroundStyle(Color.primaryPink)

                        LazyVGrid(columns: Array(repeating: .init(.flexible()), count: 6), spacing: 10) {
                            ForEach(emojis, id: \.self) { e in
                                Text(e)
                                    .font(.title2)
                                    .frame(width: 44, height: 44)
                                    .background(emoji == e ? Color.primaryPink.opacity(0.15) : Color(.systemGray6))
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .stroke(emoji == e ? Color.primaryPink : Color.clear, lineWidth: 2)
                                    )
                                    .onTapGesture { emoji = e }
                            }
                        }
                    }
                    .padding(16)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .shadow(color: .black.opacity(0.04), radius: 6)

                    // Name
                    formField(label: "Nome da meta", icon: "star.fill") {
                        TextField("Ex: Entrada do carro, Viagem...", text: $name)
                            .textFieldStyle(.plain)
                            .padding(12)
                            .background(Color(.systemGray6))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }

                    // Description
                    formField(label: "Descrição (opcional)", icon: "text.alignleft") {
                        TextField("Adicione uma descrição...", text: $description)
                            .textFieldStyle(.plain)
                            .padding(12)
                            .background(Color(.systemGray6))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }

                    // Target amount
                    formField(label: "Valor da meta", icon: "target") {
                        HStack {
                            Text("R$")
                                .font(.headline)
                                .foregroundStyle(.secondary)
                            TextField("0,00", text: $targetText)
                                .textFieldStyle(.plain)
                                .keyboardType(.decimalPad)
                                .font(.system(size: 22, weight: .bold))
                        }
                        .padding(12)
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }

                    // Already saved
                    formField(label: "Já tenho guardado", icon: "banknote.fill") {
                        HStack {
                            Text("R$")
                                .font(.headline)
                                .foregroundStyle(.secondary)
                            TextField("0,00", text: $savedText)
                                .textFieldStyle(.plain)
                                .keyboardType(.decimalPad)
                                .font(.system(size: 22, weight: .bold))
                        }
                        .padding(12)
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }

                    if showError {
                        Text("Preencha o nome e o valor da meta.")
                            .font(.caption)
                            .foregroundStyle(.red)
                    }

                    Button(action: save) {
                        Text("Criar Meta")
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
                }
                .padding(16)
            }
            .background(Color.lightBackground)
            .navigationTitle("Nova Meta")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                        .foregroundStyle(Color.primaryPink)
                }
            }
        }
    }

    @ViewBuilder
    private func formField<Content: View>(label: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(label, systemImage: icon)
                .font(.subheadline.bold())
                .foregroundStyle(Color.primaryPink)
            content()
        }
        .padding(16)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.04), radius: 6)
    }

    private func save() {
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty,
              let target = parsedTarget, target > 0 else {
            showError = true
            return
        }

        let goal = SavingsGoal(
            name: name.trimmingCharacters(in: .whitespaces),
            description: description.trimmingCharacters(in: .whitespaces),
            targetAmount: target,
            currentSaved: parsedSaved ?? 0,
            emoji: emoji
        )
        viewModel.addGoal(goal)
        dismiss()
    }
}
