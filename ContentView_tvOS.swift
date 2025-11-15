import SwiftUI
import CoreData
import Charts

struct ContentView_tvOS: View {
    @State private var transactions: [Transaction] = []
    @State private var selectedCategory: String = "All"
    @FocusState private var focusedCategory: Int?
    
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
        VStack(spacing: 40) {
            // Title
            Text("FinScan Dashboard")
                .font(.system(size: 64, weight: .bold))
                .padding(.top, 60)
            
            // Chart Section
            VStack(spacing: 30) {
                Text("Expense Summary")
                    .font(.system(size: 48, weight: .semibold))
                
                if !categoryData.isEmpty {
                    Chart(categoryData, id: \.category) { data in
                        BarMark(
                            x: .value("Category", data.category),
                            y: .value("Total", data.total)
                        )
                        .foregroundStyle(by: .value("Category", data.category))
                    }
                    .frame(height: 400)
                    .padding(.horizontal, 100)
                } else {
                    Text("No expenses yet")
                        .font(.system(size: 36))
                        .foregroundColor(.gray)
                        .frame(height: 400)
                }
            }
            
            // Category Filter
            HStack(spacing: 40) {
                ForEach(0..<categories.count, id: \.self) { index in
                    Button(action: {
                        selectedCategory = categories[index]
                    }) {
                        Text(categories[index])
                            .font(.system(size: 32, weight: .medium))
                            .padding(.horizontal, 40)
                            .padding(.vertical, 20)
                            .background(selectedCategory == categories[index] ? Color.blue : Color.gray.opacity(0.3))
                            .foregroundColor(selectedCategory == categories[index] ? .white : .primary)
                            .cornerRadius(12)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .focusable()
                    .focused($focusedCategory, equals: index)
                    .scaleEffect(focusedCategory == index ? 1.1 : 1.0)
                    .animation(.easeInOut(duration: 0.2), value: focusedCategory)
                }
            }
            .padding(.horizontal, 100)
            
            // Total Display
            if let total = filteredTransactions.reduce(0) { $0 + $1.amount } as Double? {
                Text("Total: \(formatAmount(total))")
                    .font(.system(size: 48, weight: .bold))
                    .padding(.top, 30)
            }
            
            Spacer()
        }
        .background(Color(.darkGray))
        .onAppear {
            loadTransactions()
            focusedCategory = 0
        }
    }
    
    private func loadTransactions() {
        transactions = CoreDataManager.shared.fetchTransactions()
    }
    
    private func formatAmount(_ amount: Double) -> String {
        return String(format: "-$%.2f", amount)
    }
}

// Simple Bar Chart View for tvOS (alternative implementation if Charts framework is not available)
struct SimpleBarChart: View {
    let data: [(category: String, total: Double)]
    let maxValue: Double
    
    init(data: [(category: String, total: Double)]) {
        self.data = data
        self.maxValue = data.map(\.total).max() ?? 1.0
    }
    
    var body: some View {
        HStack(alignment: .bottom, spacing: 40) {
            ForEach(data, id: \.category) { item in
                VStack {
                    Text(formatAmount(item.total))
                        .font(.system(size: 24))
                        .foregroundColor(.white)
                    
                    Rectangle()
                        .fill(colorForCategory(item.category))
                        .frame(
                            width: 80,
                            height: CGFloat((item.total / maxValue) * 300)
                        )
                    
                    Text(item.category)
                        .font(.system(size: 28, weight: .medium))
                        .foregroundColor(.white)
                }
            }
        }
        .padding()
    }
    
    private func colorForCategory(_ category: String) -> Color {
        switch category {
        case "Food": return .orange
        case "Transport": return .blue
        case "Bills": return .red
        default: return .green
        }
    }
    
    private func formatAmount(_ amount: Double) -> String {
        return String(format: "%.0f", amount)
    }
}