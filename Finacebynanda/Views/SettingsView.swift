import SwiftUI

struct SettingsView: View {
    @Environment(FinanceViewModel.self) var viewModel
    @State private var salaryText: String = ""
    @State private var isEditingSalary = false
    @State private var showClearConfirmation = false

    var parsedSalary: Double? {
        let cleaned = salaryText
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
                    // Profile header
                    profileHeader

                    // Salary section
                    salarySection

                    // Statistics section
                    statsSection

                    // About section
                    aboutSection

                    // Danger zone
                    dangerSection
                }
                .padding(16)
                .padding(.bottom, 32)
            }
            .background(Color.lightBackground)
            .navigationTitle("Ajustes")
            .navigationBarTitleDisplayMode(.large)
        }
        .confirmationDialog(
            "Limpar todos os dados?",
            isPresented: $showClearConfirmation,
            titleVisibility: .visible
        ) {
            Button("Sim, limpar tudo", role: .destructive) {
                viewModel.clearAllData()
                salaryText = ""
                isEditingSalary = false
            }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Esta ação irá apagar seu salário, todos os gastos e metas cadastrados. Não pode ser desfeito.")
        }
        .onAppear {
            if viewModel.salary > 0 {
                salaryText = String(format: "%.2f", viewModel.salary)
                    .replacingOccurrences(of: ".", with: ",")
            }
        }
    }

    // MARK: - Profile Header

    private var profileHeader: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.primaryPink, .primaryPurple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 72, height: 72)
                    .shadow(color: .primaryPink.opacity(0.3), radius: 10, y: 4)
                Text("N")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Finacebynanda")
                    .font(.title3.bold())
                Text("Controle financeiro pessoal")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                HStack(spacing: 4) {
                    Image(systemName: "heart.fill")
                        .font(.caption2)
                        .foregroundStyle(Color.primaryPink)
                    Text("Feito com amor para você")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
    }

    // MARK: - Salary

    private var salarySection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Salário Mensal", systemImage: "banknote.fill")
                .font(.headline)
                .foregroundStyle(Color.primaryPink)

            if isEditingSalary {
                VStack(spacing: 12) {
                    HStack {
                        Text("R$")
                            .font(.title3.bold())
                            .foregroundStyle(.secondary)
                        TextField("0,00", text: $salaryText)
                            .textFieldStyle(.plain)
                            .keyboardType(.decimalPad)
                            .font(.system(size: 28, weight: .bold))
                    }
                    .padding(14)
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                    HStack(spacing: 10) {
                        Button("Cancelar") {
                            if viewModel.salary > 0 {
                                salaryText = String(format: "%.2f", viewModel.salary)
                                    .replacingOccurrences(of: ".", with: ",")
                            } else {
                                salaryText = ""
                            }
                            isEditingSalary = false
                        }
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(12)
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 10))

                        Button("Salvar") {
                            if let salary = parsedSalary, salary > 0 {
                                viewModel.updateSalary(salary)
                                isEditingSalary = false
                            }
                        }
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(12)
                        .background(Color.primaryPink)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
            } else {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        if viewModel.salary > 0 {
                            Text(viewModel.salary, format: .currency(code: "BRL"))
                                .font(.system(size: 28, weight: .bold))
                                .foregroundStyle(.primary)
                        } else {
                            Text("Não configurado")
                                .font(.title3)
                                .foregroundStyle(.secondary)
                        }
                        Text("por mês")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button {
                        isEditingSalary = true
                    } label: {
                        Label("Editar", systemImage: "pencil.circle.fill")
                            .font(.subheadline)
                            .foregroundStyle(Color.primaryPink)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Color.primaryPink.opacity(0.1))
                            .clipShape(Capsule())
                    }
                }
            }
        }
        .padding(20)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
        .animation(.easeInOut(duration: 0.2), value: isEditingSalary)
    }

    // MARK: - Stats

    private var statsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Resumo do seu controle", systemImage: "chart.bar.fill")
                .font(.headline)
                .foregroundStyle(Color.primaryPink)

            LazyVGrid(columns: Array(repeating: .init(.flexible()), count: 2), spacing: 12) {
                statTile(
                    value: "\(viewModel.expenses.count)",
                    label: "Gastos cadastrados",
                    icon: "list.bullet",
                    color: .primaryPink
                )
                statTile(
                    value: "\(viewModel.savingsGoals.count)",
                    label: "Metas criadas",
                    icon: "target",
                    color: .primaryPurple
                )
                statTile(
                    value: viewModel.totalFixedExpenses.formatted(.currency(code: "BRL")),
                    label: "Gastos fixos/mês",
                    icon: "house.fill",
                    color: Color(hex: "#3B82F6")
                )
                statTile(
                    value: viewModel.totalPeriodicExpenses.formatted(.currency(code: "BRL")),
                    label: "Gastos periódicos",
                    icon: "repeat.circle.fill",
                    color: Color(hex: "#22C55E")
                )
            }
        }
        .padding(20)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
    }

    private func statTile(value: String, label: String, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
            Text(value)
                .font(.system(size: 15, weight: .bold))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(color.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    // MARK: - About

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Sobre", systemImage: "info.circle.fill")
                .font(.headline)
                .foregroundStyle(Color.primaryPink)

            VStack(spacing: 1) {
                aboutRow(icon: "iphone", label: "Versão", value: "1.0.0")
                aboutRow(icon: "cpu", label: "Plataforma", value: "iOS 17+")
                aboutRow(icon: "lock.fill", label: "Dados", value: "Armazenados localmente")
            }
        }
        .padding(20)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
    }

    private func aboutRow(icon: String, label: String, value: String) -> some View {
        HStack {
            Image(systemName: icon)
                .frame(width: 24)
                .foregroundStyle(.secondary)
            Text(label)
                .font(.subheadline)
            Spacer()
            Text(value)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 8)
    }

    // MARK: - Danger Zone

    private var dangerSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Zona de perigo", systemImage: "exclamationmark.triangle.fill")
                .font(.headline)
                .foregroundStyle(.red)

            Button {
                showClearConfirmation = true
            } label: {
                Label("Limpar todos os dados", systemImage: "trash.fill")
                    .font(.subheadline.bold())
                    .foregroundStyle(.red)
                    .frame(maxWidth: .infinity)
                    .padding(14)
                    .background(Color.red.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            Text("Esta ação irá apagar permanentemente todos os seus dados.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(20)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
    }
}
