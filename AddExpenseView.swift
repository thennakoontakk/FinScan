import SwiftUI
import CoreData
import VisionKit
import Vision

struct AddExpenseView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var amount: String = ""
    @State private var selectedCategory: String = "Food"
    @State private var date: Date = Date()
    @State private var notes: String = ""
    @State private var showingScanner = false
    @State private var scannedText: String = ""
    
    let categories = ["Food", "Transport", "Bills"]
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Expense Details")) {
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(categories, id: \.self) { category in
                            Text(category).tag(category)
                        }
                    }
                    
                    TextField("Amount", text: $amount)
                        .keyboardType(.decimalPad)
                    
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    
                    TextField("Notes (Optional)", text: $notes)
                }
                
                Section {
                    Button(action: {
                        showingScanner = true
                    }) {
                        HStack {
                            Image(systemName: "camera.viewfinder")
                            Text("Scan Receipt")
                        }
                    }
                }
            }
            .navigationTitle("Add Expense")
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("Save") {
                    saveTransaction()
                }
                .disabled(amount.isEmpty)
            )
        }
        .sheet(isPresented: $showingScanner) {
            ReceiptScannerView(scannedText: $scannedText, onScanComplete: extractAmount)
        }
    }
    
    private func extractAmount() {
        let pattern = #"\d+\.?\d*"#
        let regex = try? NSRegularExpression(pattern: pattern)
        let matches = regex?.matches(in: scannedText, range: NSRange(scannedText.startIndex..., in: scannedText))
        
        if let matches = matches, !matches.isEmpty {
            let numbers = matches.compactMap { match -> Double? in
                if let range = Range(match.range, in: scannedText) {
                    return Double(scannedText[range])
                }
                return nil
            }
            
            if let largestNumber = numbers.max() {
                amount = String(format: "%.2f", largestNumber)
            }
        }
    }
    
    private func saveTransaction() {
        guard let amountValue = Double(amount) else { return }
        
        let transaction = Transaction(context: CoreDataManager.shared.context)
        transaction.id = UUID()
        transaction.amount = amountValue
        transaction.date = date
        transaction.category = selectedCategory
        transaction.notes = notes.isEmpty ? nil : notes
        
        CoreDataManager.shared.saveContext()
        presentationMode.wrappedValue.dismiss()
    }
}

struct ReceiptScannerView: UIViewControllerRepresentable {
    @Binding var scannedText: String
    var onScanComplete: () -> Void
    @Environment(\.presentationMode) var presentationMode
    
    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let scanner = VNDocumentCameraViewController()
        scanner.delegate = context.coordinator
        return scanner
    }
    
    func updateUIViewController(_ uiViewController: VNDocumentCameraViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, VNDocumentCameraViewControllerDelegate {
        var parent: ReceiptScannerView
        
        init(_ parent: ReceiptScannerView) {
            self.parent = parent
        }
        
        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan) {
            let image = scan.imageOfPage(at: 0)
            processImage(image)
            controller.dismiss(animated: true)
        }
        
        func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
            controller.dismiss(animated: true)
        }
        
        private func processImage(_ image: UIImage) {
            guard let cgImage = image.cgImage else { return }
            
            let requestHandler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            let request = VNRecognizeTextRequest { request, error in
                guard let observations = request.results as? [VNRecognizedTextObservation] else { return }
                
                let text = observations.compactMap { $0.topCandidates(1).first?.string }.joined(separator: " ")
                
                DispatchQueue.main.async {
                    self.parent.scannedText = text
                    self.parent.onScanComplete()
                    self.parent.presentationMode.wrappedValue.dismiss()
                }
            }
            
            request.recognitionLevel = .accurate
            
            do {
                try requestHandler.perform([request])
            } catch {
                print("Text recognition error: \(error)")
            }
        }
    }
}