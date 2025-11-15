import SwiftUI
import CoreData
import Charts

struct ContentView_iOS: View {
    @State private var transactions: [Transaction] = []
    @State private var showingAddExpense = false
    @State private var selectedCategory: String = "All"
    
    let categories = ["All", "Food", "Transport", "Bills"]
    
    var filteredTransactions: [Transaction] {
        if selectedCategory == "All" {
            return transactions
        } else {
            return transactions.filter { $0.category == selectedCategory }
        }
    }
    
    var categoryData: [(category: String, total: Double)] {
        let grouped = Dictionary(grouping: transactions) { $0.category }
        return grouped.map { (category, transactions) in
            (category, transactions.reduce(0) { $0 + $1.amount })
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Chart Section
                VStack(alignment: .leading, spacing: 16) {
                    Text("Expense Summary")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    if !categoryData.isEmpty {
                        Chart(categoryData, id: \.category) { data in
                            BarMark(
                                x: .value("Category", data.category),
                                y: .value("Total", data.total)
                            )
                            .foregroundStyle(by: .value("Category", data.category))
                        }
                        .frame(height: 200)
                        .padding(.horizontal)
                    } else {
                        Text("No expenses yet")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .frame(height: 200)
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.vertical)
                .background(Color(.systemBackground))
                
                Divider()
                
                // Filter Picker
                Picker("Filter", selection: $selectedCategory) {
                    ForEach(categories, id: \.self) { category in
                        Text(category).tag(category)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()
                
                // Transactions List
                List {
                    ForEach(filteredTransactions) { transaction in
                        TransactionRow(transaction: transaction)
                    }
                    .onDelete(perform: deleteTransaction)
                }
                .listStyle(PlainListStyle())
            }
            .navigationTitle("FinScan Dashboard")
            .navigationBarItems(trailing: Button(action: {
                showingAddExpense = true
            }) {
                Image(systemName: "plus")
            })
            .sheet(isPresented: $showingAddExpense) {
                AddExpenseView()
            }
        }
        .onAppear {
            loadTransactions()
        }
    }
    
    private func loadTransactions() {
        transactions = CoreDataManager.shared.fetchTransactions()
    }
    
    private func deleteTransaction(at offsets: IndexSet) {
        for index in offsets {
            let transaction = filteredTransactions[index]
            CoreDataManager.shared.deleteTransaction(transaction)
            loadTransactions()
        }
    }
}

struct TransactionRow: View {
    let transaction: Transaction
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.category ?? "Unknown")
                    .font(.headline)
                if let notes = transaction.notes, !notes.isEmpty {
                    Text(notes)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                Text(formatDate(transaction.date ?? Date()))
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Text(formatAmount(transaction.amount))
                .font(.headline)
                .foregroundColor(.red)
        }
        .padding(.vertical, 8)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
    
    private func formatAmount(_ amount: Double) -> String {
        return String(format: "-$%.2f", amount)
    }
}