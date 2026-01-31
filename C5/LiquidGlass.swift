//
//  LiquidGlass.swift
//  C5
//
//  Created by Rizal Khanafi on 18/09/25.
//

import SwiftUI
import CoreData
import Foundation
import FoundationModels

struct LiquidGlass: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(
            keyPath: \CoreDataChat.time,
            ascending: true
        )],
        animation: .default
    )
    private var chats: FetchedResults<CoreDataChat>
    
    @State private var useCoreData: Bool = true
    @State private var chatQuery: String = ""
    @State private var isLoading: Bool = false
    
    let session = LanguageModelSession()
    
    var body: some View {
        TabView {
            
            Tab("Foundation", systemImage: "apple.intelligence") {
                NavigationStack {
                    VStack {
                        ScrollView{
                            ForEach(chats) { chat in
                                HStack {
                                    if (chat.isAI) {
                                        
                                        Text(chat.text ?? "No Text")
                                            .padding(14)
                                            .background(
                                                Color( UIColor.systemGray6)
                                            )
                                            .clipShape(
                                                BubbleShape(
                                                    myMessage: chat.isAI ? false : true
                                                )
                                            )
                                            .foregroundColor(.black)
                                            .fixedSize(
                                                horizontal: false,
                                                vertical: true
                                            )
                                            .frame(
                                                maxWidth: 280,
                                                alignment: .leading
                                            )
                                        Spacer()
                                    } else {
                                        Spacer()
                                        Text(chat.text ?? "No Text")
                                            .padding(14)
                                            .background(
                                                Color( UIColor.systemBlue)
                                            )
                                            .clipShape(
                                                BubbleShape(
                                                    myMessage: chat.isAI ? false : true
                                                )
                                            )
                                            .foregroundColor(.white)
                                            .fixedSize(
                                                horizontal: false,
                                                vertical: true
                                            )
                                            .frame(
                                                maxWidth: 280,
                                                alignment: .trailing
                                            )
                                        
                                        
                                    }
                                }
                                .padding(4)
                            }
                            
                            HStack {
                                if isLoading {
                                    Image(systemName: "ellipsis")
                                        .symbolEffect(
                                            .variableColor.iterative.dimInactiveLayers.nonReversing,
                                            options:
                                                    .repeat(
                                                        .continuous
                                                    )
                                        )
                                        .padding(14)
                                        .background(
                                            Color(
                                                UIColor.systemGray6
                                            )
                                        )
                                        .clipShape(
                                            BubbleShape(
                                                myMessage: false
                                            )
                                        )
                                        .foregroundColor(.black)
                                        .fixedSize(
                                            horizontal: false,
                                            vertical: true
                                        )
                                        .frame(
                                            maxWidth: 280,
                                            alignment: .leading
                                        )
                                    
                                    
                                }
                                Spacer()
                            }
                            .padding(4)
                            
                            
                        }
                        .padding(.horizontal, 6)
                        .scrollIndicators(.hidden)
                        TextField("Type a message...", text: $chatQuery)
                            .textFieldStyle(RoundedTextFieldStyle())
                            .padding()
                            .onSubmit {
                                Task {
                                    let userQuery = CoreDataChat(
                                        context: viewContext
                                    )
                                    userQuery.isAI = false
                                    userQuery.text = chatQuery
                                    userQuery.time = Date()
                                    
                                    await generateAnswer()
                                    chatQuery = ""
                                    
                                    try? viewContext.save()
                                }
                            }
                        
                    }
                    .toolbar {
                        ToolbarItem(placement: .primaryAction) {
                            Menu {
                                Button {
                                    useCoreData.toggle()
                                    print(String(useCoreData))
                                } label: {
                                    HStack {
                                        Label(
                                            useCoreData ? "CoreData On" : "CoreData Off",
                                            systemImage: "swiftdata"
                                        )
                                    }
                                }
                                
                                Button {
                                    print("Delete tapped")
                                    deleteAllChats()
                                } label: {
                                    Label("Delete All", systemImage: "trash")
                                }
                            } label: {
                                Label("More", systemImage: "ellipsis.circle")
                            }
                        }
                    }
                    
                }
                .navigationTitle("Foundation")
                
            }
            
            Tab("Expense", systemImage: "house.fill") {
                Text("Hello")
            }
        }
    }
    
    private func deleteAllChats() {
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "CoreDataChat")
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        deleteRequest.resultType = .resultTypeObjectIDs
        
        do {
            let result = try viewContext.execute(deleteRequest) as? NSBatchDeleteResult
            if let objectIDs = result?.result as? [NSManagedObjectID] {
                let changes: [AnyHashable: Any] = [
                    NSDeletedObjectsKey: objectIDs
                ]
                NSManagedObjectContext.mergeChanges(fromRemoteContextSave: changes, into: [viewContext])
            }
        } catch {
            print("Failed to batch delete CoreDataChat: \(error)")
        }
    }
    
    private func generateAnswer() async {
        isLoading = true
        
        let system = """
        Answer concisely and friendly as if you're replying to a friend on chat. No formatting. Use less than 50 words if possible, and never more than 80 words.
        """

        let history = chats
            .sorted(by: { ($0.time ?? .distantPast) < ($1.time ?? .distantPast) })
            .suffix(20) // last 20 messages
            .map { chat in
                chat.isAI ? "Assistant: \(chat.text ?? "")" : "User: \(chat.text ?? "")"
            }
            .joined(separator: "\n")

        let fullPrompt = [ "System: \(system)", history, "User: \(chatQuery)" ]
            .filter { !$0.isEmpty }
            .joined(separator: "\n\n")

        do {
            // Ensure you have a valid `session` instance available in scope.
            // Replace the following line with your actual FoundationModels session if named differently.
            let response = try await session.respond(to: fullPrompt)

            let newItem = CoreDataChat(
                context: viewContext
            )
            newItem.isAI = true
            newItem.text = response.content
            newItem.time = Date()

            chatQuery = ""

            try? viewContext.save()

            isLoading = false
        } catch {
            let newItem = CoreDataChat(
                context: viewContext
            )
            newItem.isAI = true
            newItem.text = "Error from catch."
            newItem.time = Date()

            isLoading = false
        }
    }
    
    struct RoundedTextFieldStyle: TextFieldStyle {
        func _body(configuration: TextField<Self._Label>) -> some View {
            configuration
                .padding(.vertical)
                .padding(.horizontal, 24)
                .background(
                    Color(UIColor.systemGray6)
                )
                .clipShape(Capsule(style: .continuous))
        }
    }
}

#Preview {
    LiquidGlass()
        .environment(
            \.managedObjectContext,
             PersistenceController.previewChat.container.viewContext
        )
}
