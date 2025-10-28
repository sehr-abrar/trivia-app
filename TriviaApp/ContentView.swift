//
//  ContentView.swift
//  TriviaApp
//
//  Created by Sehr Abrar on 10/27/25.
//

import SwiftUI

// MARK: - Data Models
struct TriviaResponse: Codable {
    let results: [TriviaQuestion]
}

struct TriviaQuestion: Codable, Identifiable {
    let id = UUID()
    let question: String
    let correct_answer: String
    let incorrect_answers: [String]
    var allAnswers: [String] = [] // stored once for stability

    enum CodingKeys: String, CodingKey {
        case question, correct_answer, incorrect_answers
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        question = try container.decode(String.self, forKey: .question)
        correct_answer = try container.decode(String.self, forKey: .correct_answer)
        incorrect_answers = try container.decode([String].self, forKey: .incorrect_answers)
        allAnswers = (incorrect_answers + [correct_answer]).shuffled()
    }
}

// MARK: - View Model
@MainActor
class TriviaViewModel: ObservableObject {
    @Published var questions: [TriviaQuestion] = []
    @Published var selectedAnswers: [UUID: String] = [:]
    @Published var score = 0
    @Published var showScore = false
    
    func fetchTrivia(amount: Int = 5, category: Int? = nil, difficulty: String = "easy", type: String = "multiple") async {
        var urlString = "https://opentdb.com/api.php?amount=\(amount)&difficulty=\(difficulty)&type=\(type)"
        if let category = category {
            urlString += "&category=\(category)"
        }
        guard let url = URL(string: urlString) else { return }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(TriviaResponse.self, from: data)
            questions = decoded.results
        } catch {
            print("Error fetching trivia:", error)
        }
    }
    
    func select(answer: String, for question: TriviaQuestion) {
        selectedAnswers[question.id] = answer
    }
    
    func submit() {
        var count = 0
        for q in questions {
            if selectedAnswers[q.id] == q.correct_answer {
                count += 1
            }
        }
        score = count
        showScore = true
    }
}

// MARK: - Main View
struct ContentView: View {
    @StateObject var vm = TriviaViewModel()
    @State private var started = false
    @State private var amount = 5
    @State private var difficulty = "easy"
    @State private var type = "multiple"
    @State private var category: Int? = nil
    
    // Open Trivia DB categories
    let categories = [
        (id: 9, name: "General Knowledge"),
        (id: 11, name: "Movies"),
        (id: 17, name: "Science & Nature"),
        (id: 18, name: "Computers"),
        (id: 21, name: "Sports"),
        (id: 23, name: "History"),
        (id: 27, name: "Animals")
    ]
    
    var body: some View {
        NavigationView {
            if started {
                VStack {
                    HStack {
                        Button("← Back") {
                            started = false
                        }
                        .foregroundColor(.blue)
                        .padding(.leading)
                        Spacer()
                        Text("Trivia Game")
                            .font(.headline)
                            .padding()
                        Spacer()
                    }
                    
                    if vm.questions.isEmpty {
                        ProgressView("Loading Questions...")
                            .padding()
                    } else {
                        ScrollView {
                            VStack(alignment: .leading, spacing: 20) {
                                ForEach(Array(vm.questions.enumerated()), id: \.1.id) { index, q in
                                    VStack(alignment: .leading, spacing: 10) {
                                        Text("Question \(index + 1) of \(vm.questions.count)")
                                            .font(.subheadline)
                                            .foregroundColor(.gray)
                                        
                                        Text(q.question.decodingHTMLEntities())
                                            .font(.headline)
                                        
                                        ForEach(q.allAnswers, id: \.self) { ans in
                                            HStack {
                                                Image(systemName: vm.selectedAnswers[q.id] == ans ? "largecircle.fill.circle" : "circle")
                                                    .foregroundStyle(vm.selectedAnswers[q.id] == ans ? .blue : .secondary)
                                                Text(ans.decodingHTMLEntities())
                                            }
                                            .onTapGesture {
                                                vm.select(answer: ans, for: q)
                                            }
                                        }
                                    }
                                    .padding()
                                    .background(Color(.systemGray6))
                                    .cornerRadius(12)
                                }
                            }
                            .padding()
                        }
                    }
                    
                    Button("Submit") {
                        vm.submit()
                    }
                    .buttonStyle(.borderedProminent)
                    .padding()
                }
                .alert(isPresented: $vm.showScore) {
                    Alert(
                        title: Text("Results"),
                        message: Text("You scored \(vm.score)/\(vm.questions.count)"),
                        dismissButton: .default(Text("OK")) {
                            started = false
                        }
                    )
                }
            } else {
                Form {
                    Stepper("Number of Questions: \(amount)", value: $amount, in: 1...20)
                    
                    Picker("Category", selection: Binding(
                        get: { category ?? 9 },
                        set: { category = $0 }
                    )) {
                        ForEach(categories, id: \.id) { cat in
                            Text(cat.name).tag(cat.id)
                        }
                    }
                    
                    Picker("Difficulty", selection: $difficulty) {
                        Text("Easy").tag("easy")
                        Text("Medium").tag("medium")
                        Text("Hard").tag("hard")
                    }
                    
                    Picker("Type", selection: $type) {
                        Text("Multiple Choice").tag("multiple")
                        Text("True / False").tag("boolean")
                    }
                    
                    Button("Start Game") {
                        Task {
                            await vm.fetchTrivia(amount: amount, category: category, difficulty: difficulty, type: type)
                            started = true
                        }
                    }
                    .buttonStyle(.borderedProminent)
                }
                .navigationTitle("Trivia Options")
            }
        }
    }
}

// MARK: - HTML decoding helper
extension String {
    func decodingHTMLEntities() -> String {
        var result = self
        let entities: [String: String] = [
            "&quot;": "\"",
            "&#039;": "'",
            "&amp;": "&",
            "&lt;": "<",
            "&gt;": ">"
        ]
        for (entity, char) in entities {
            result = result.replacingOccurrences(of: entity, with: char)
        }
        return result
    }
}

// MARK: - App Entry Point
@main
struct TriviaApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
