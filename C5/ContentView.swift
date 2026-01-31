//
//  ContentView.swift
//  C5
//
//  Created by Rizal Khanafi on 12/09/25.
//

import Foundation
import SwiftUI
import CoreData
import FoundationModels


struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Item.transactionDate, ascending: true)],
        animation: .default)
    private var items: FetchedResults<Item>
    
    
    private var model = SystemLanguageModel.default
    
    @State private var isLoading: Bool = false
    @State private var answer: String = ""
    @State private var question: String = ""
    @State private var selection = 0
    
    var body: some View {
        switch model.availability {
        case .available:
            ScrollView{
                mainView
                if (isLoading) {
                    Text("Loading...")
                        .font(.system(.body, design: .rounded))
                        .padding()
                } else {
                    Text(LocalizedStringKey(answer))
                        .font(.system(.body, design: .rounded))
                        .padding()
                }
                mainPersistent
            }
            
            
        case .unavailable(let reason):
            Text(unavailableMessage(reason))
        }
    }
    
    private var mainView: some View {
            ScrollView {
                VStack {
                    VStack {
                        HStack{
                            Image(systemName: "plus.circle")
                                .font(.system(.title2, design: .rounded, weight: .bold))
                                .onTapGesture {
                                    addDummyData()
                                }
                            Spacer()
                            Text("Expensify")
                                .font(.system(.largeTitle, design: .rounded, weight: .bold))
                                
                            Spacer()
                            Image(systemName: "minus.circle").font(.system(.title2, design: .rounded, weight: .bold))
                                .onTapGesture {
                                    batchDeleteAll()
                                }
                        }
                    }
                    .padding(.bottom, 20)
                    
                    TextField("", text: $question, prompt: Text("Type your question here"), axis: .vertical)
                        .lineLimit(3...5)
                        .padding()
                        .background {
                            Color(.systemGray6)
                        }
                        .font(.system(.title2, design: .rounded))
                        .cornerRadius(10)
                    
                    HStack {
                        Button {
                            Task {
                                question = ""
                            }
                        } label: {
                            Text("Clear")
                                .frame(maxWidth: .infinity)
                                .font(.headline)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Color.red.opacity(0.9))
                        .controlSize(.extraLarge)
                        .padding(.top)
                        
                        Button {
                            Task {
                                await generateAnswer()
                            }
                        } label: {
                            Text("Answer")
                                .frame(maxWidth: .infinity)
                                .font(.headline)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.extraLarge)
                        .padding(.top)
                    }
                    
                    Button {
                        Task {
                            let sessionBread = LanguageModelSession(tools: [ExpenseDatabaseTool(viewContext: viewContext)])
                            
                            let response = try await sessionBread.respond(to: question)
                            
                            answer = response.content
                        }
                    } label: {
                        Text("Search CoreData")
                            .frame(maxWidth: .infinity)
                            .font(.headline)
                    }.buttonStyle(.borderedProminent)
                        .tint(Color.green.opacity(0.9))
                        .controlSize(.extraLarge)
                        .padding(.top)
                    
                    Rectangle()
                        .frame(height: 1)
                        .foregroundColor(Color(.systemGray5))
                        .padding(.vertical)
                }
            }
       .padding()
    }
    
    private var mainPersistent: some View {
        VStack (spacing: 10) {
            ForEach(items) { item in
                HStack {
                    Text(item.transactionDate?.formatted(date: .abbreviated, time: .omitted) ?? "None")
                    Text(item.title ?? "None")
                    Text(item.amount, format: .currency(code: "IDR"))
                }
                
            }
        }.padding()
    }
    
    
    private func unavailableMessage(_ reason: SystemLanguageModel.Availability.UnavailableReason) -> String {
        switch reason {
        case .deviceNotEligible:
            return "The device is not eligible for using Apple Intelligence."
        case .appleIntelligenceNotEnabled:
            return "Apple Intelligence is not enabled on this device."
        case .modelNotReady:
            return "The model isn't ready because it's downloading or because of other system reasons."
        @unknown default:
            return "The model is unavailable for an unknown reason."
        }
    }
    
    private func generateAnswer() async {
        if question.isEmpty {
            answer = "Please enter a question."
            isLoading = false
            return
        }
        isLoading = true
        
        let session = LanguageModelSession()
        
        do {
            let response = try await session.respond(to: question)
            answer = response.content
            isLoading = false
        } catch {
            answer = "Failed to answer the question: \(error.localizedDescription)"
        }
    }
    
   private func batchDeleteAll() {
       items.forEach(viewContext.delete)
           do {
               try viewContext.save()
           } catch {
               print("Delete all error:", error)
               viewContext.rollback()
           }
    }
    
    private func addDummyData() {
        let newItem = Item(context: viewContext)
        newItem.title = "Coffee"
        newItem.amount = 12000.00
        newItem.transactionDate = Date()
        
        let newItem2 = Item(context: viewContext)
        newItem2.title = "Burger"
        newItem2.amount = 70000.00
        newItem2.transactionDate = Date().addingTimeInterval(-86_400)
        
        let newItem3 = Item(context: viewContext)
        newItem3.title = "Pizza"
        newItem3.amount = 25000.00
        newItem3.transactionDate = Date().addingTimeInterval(-86_400)
        
        let newItem4 = Item(context: viewContext)
        newItem4.title = "Hot Dog"
        newItem4.amount = 35000.00
        newItem4.transactionDate = Date().addingTimeInterval(-86_400)
        
        let newItem6 = Item(context: viewContext)
        newItem6.title = "Burger"
        newItem6.amount = 20000.00
        newItem6.transactionDate = Date().addingTimeInterval(-172_800)
        
        let newItem7 = Item(context: viewContext)
        newItem7.title = "Coffee"
        newItem7.amount = 15000.00
        newItem7.transactionDate = Date().addingTimeInterval(-172_800)
        
        do {
            try viewContext.save()
        } catch {
            print("Save error:", error)
        }
    }
    
}

// NOTE: Must be initialized with a valid NSManagedObjectContext.
struct ExpenseDatabaseTool: Tool {
    let name: String = "searchExpenseDatabase"
    let description: String = "Search local CoreData database for expenses"
    let viewContext: NSManagedObjectContext
    
    @Generable
    struct Arguments{
        @Guide(description: "Item purchased to search for")
        var searchTerm: String
        
        @Guide(description: "The number of expense item to get", .range(1...6))
        var limit: Int
    }
    
    struct Expense {
        var title: String
        var amount: Double
        var transactionDate: Date
    }
    
    @MainActor
    func call(arguments: Arguments) async throws -> [String] {
        let fetchRequest: NSFetchRequest<Item> = Item.fetchRequest()
        
        fetchRequest.predicate = NSPredicate(format: "title CONTAINS[c] %@", arguments.searchTerm)
        fetchRequest.sortDescriptors = [NSSortDescriptor(key: "title", ascending: true)]
        fetchRequest.fetchLimit = arguments.limit
        
        let results = try self.viewContext.fetch(fetchRequest)
        
        print(results)
        
        return results.map { item in
                    let amountStr = String(format: "%.2f", item.amount)
                    let dateStr = item.transactionDate?.formatted(date: Date.FormatStyle.DateStyle.abbreviated, time: Date.FormatStyle.TimeStyle.omitted) ?? "Unknown date"
                    
                    return """
                    Title: \(item.title ?? "Untitled")
                    Amount: \(amountStr)
                    Date: \(dateStr)
                    """
                }
    }
}
// If you instantiate ExpenseDatabaseTool elsewhere, be sure to pass in a valid viewContext:
// let tool = ExpenseDatabaseTool(viewContext: viewContext)


#Preview {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

