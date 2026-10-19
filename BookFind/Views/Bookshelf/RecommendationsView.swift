//
//  RecommendationsView.swift
//  BookFind
//
//  Created by Danna Pabayo on 18/10/2026.
//

import SwiftUI
import SwiftData

/**
 RecommendationsView (generates and lists a shelf's book recommendations).
 */
struct RecommendationsView: View {
    
    // 1. INPUT
    let shelf: Bookshelf
    
    // Recommendation generation
    private let recommendationProvider = RecommendationProvider()
    
    // 2. STATE VARIABLES
    
    // True while a model is generating (shows the spinner)
    @State private var isGenerating: Bool = false
    // Stops a second generation when coming back to this page from a book
    @State private var hasGenerated: Bool = false
    
    // Error handling
    @State private var errorMessage: String = ""
    @State private var isShowingError: Bool = false
    
    // Going through each recommendation
    @State private var index = 0

    
    // 3. ENVIRONMENT
    @Environment(\.modelContext) private var modelContext
    // Goes back to BookshelfView after the last card
    @Environment(\.dismiss) private var dismiss
    
    // 4. VIEW
    var body: some View {

        ScrollView {
            
            VStack(spacing: 24) {
                
                // Old cards stay hidden while new ones are generating
                if isGenerating == false, let recommendation = currentRecommendation {
                    
                    // Number
                    Text("\(index + 1) of \(sortedRecommendations.count)")
                        .foregroundStyle(Color.brandPrimary)
                    
                    // Book Cover (adjust to be larger
                    HStack(spacing: 16) {
                        
                        // dislike
                        Button {
                            swipe(recommendation, as: .dislike)
                        } label: {
                            Image(systemName: "xmark")
                                .font(.title2)
                                .foregroundStyle(Color.black)
                        }
                        .accessibilityLabel("Dislike")
                        .buttonStyle(.borderedProminent)
                        .buttonBorderShape(.circle)
                        .controlSize(.extraLarge)
                        .tint(Color.white)
                        .shadow(color: .black.opacity(0.2), radius: 4, y: 2)
                        
                        BookCoverView(urlString: recommendation.book.coverImage, cornerRadius: 8)
                            .frame(width: 180)
                            .shadow(color: .black.opacity(0.25), radius: 6, y: 3)
                        
                        // like
                        Button {
                            swipe(recommendation, as: .liked)
                        } label: {
                            Image(systemName: "heart.fill")
                                .font(.title2)
                                .foregroundStyle(Color.white)
                        }
                        .accessibilityLabel("Like")
                        .buttonStyle(.borderedProminent)
                        .buttonBorderShape(.circle)
                        .controlSize(.extraLarge)
                        .tint(Color.brandSurface)
                        .shadow(color: .black.opacity(0.2), radius: 4, y: 2)
                    }
                    
                    // --- TITLE AND AUTHOR
                    VStack(spacing: 6) {
                        
                        // Title
                        Text(recommendation.book.title)
                            .font(.title.bold())
                        
                        // Author
                        if let authors = recommendation.book.authors, authors.isEmpty == false {
                            Text("By \(authors.formatted(.list(type: .and)))")
                                .font(.headline)
                        }
                    }
                    .foregroundStyle(Color.brandPrimary)
                    
                    NavigationLink("View Book") {
                        BookView(recommendation: recommendation)
                    }
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.capsule)
                    .controlSize(.large)
                    
                    // Recommendation reasoning
                    reasonSection("Bookshelf Relation", text: recommendation.axisPosition)
                    reasonSection("Reason for Recommendation", text: recommendation.reasonConnections)
                }
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 24)
            .padding(.vertical, 24)
            // FULL WIDTH: without this the ScrollView shrinks to its content, which is empty while generating
            .frame(maxWidth: .infinity)
        }
        
        // BACKGROUND
        .background(Color.brandBackground)
        
        // TITLES
        .navigationBarTitleDisplayMode(.inline)
        
        // HIDE THE TAB BAR ON THIS PAGE
        .toolbar(.hidden, for: .tabBar)
        
        // SPINNER while generating (even if old recommendations exist), otherwise the empty message
        .overlay {
            if isGenerating {
                ProgressView("Generating recommendations…")
            } else if shelf.recommendations.isEmpty {
                ContentUnavailableView(
                    "No Recommendations",
                    systemImage: "sparkles",
                    description: Text("Generated recommendations will appear here.")
                )
            }
        }
        .navigationTitle("Recommendations")
        
        // ERROR ALERT
        .alert("Unable to Generate Recommendations", isPresented: $isShowingError) {
            Button("Dismiss", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
        
        // GENERATE - once per visit to this page
        .task {
            await generateRecommendations()
        }
        
    }

    /**
     SORTED RECOMMENDATIONS
     The shelf's recommendations in the order they were created, so the same index always gives the same card.
     */
    private var sortedRecommendations: [Recommendation] {
        shelf.recommendations.sorted { $0.createdAt < $1.createdAt }
    }

    /**
     CURRENT RECOMMENDATION
     The recommendation at the index, or nil once every card has been shown.
     */
    private var currentRecommendation: Recommendation? {
        sortedRecommendations.indices.contains(index) ? sortedRecommendations[index] : nil
    }

    /**
     REASON SECTION
     A heading with one reason under it, styled like the synopsis in BookView. Hidden if the text is missing.
     */
    @ViewBuilder
    private func reasonSection(_ title: String, text: String?) -> some View {
        
        if let text, text.isEmpty == false {
            
            VStack(spacing: 8) {
                
                Text(title)
                    .font(.title2.bold())
                    .foregroundStyle(Color.brandPrimary)
                
                Text(text)
            }
        }
    }
    
    /**
     SWIPE
     Saves the like or dislike, moves to the next card, and goes back to the shelf after the last one.
     */
    private func swipe(_ recommendation: Recommendation, as state: SwipeState) {
        
        recommendation.swipeState = state
        index += 1
        
        // LAST CARD DONE: back to BookshelfView
        if index >= sortedRecommendations.count {
            dismiss()
        }
    }
    
    /**
     GENERATE RECOMMENDATIONS
     Asks the provider for recommendations for this shelf. Errors show in the alert.
     */
    private func generateRecommendations() async {
        
        // Already generated on this visit (e.g. coming back from a book): do nothing
        guard hasGenerated == false else { return }
        
        // Spinner on while generating
        isGenerating = true
        defer { isGenerating = false }
        
        do {
            
            let result = try await recommendationProvider.generate(for: shelf)
            saveRecommendations(axis: result.axis, recommendations: result.recommendations)
            hasGenerated = true
            
        } catch is CancellationError {
            // Page was closed mid-generation. Nothing to show.
            
        } catch {
            // A request that was cancelled after the page closed: ignore it
            guard !Task.isCancelled else { return }
            
            // Generation or matching failed: show the error's message in the alert
            errorMessage = error.localizedDescription
            isShowingError = true
        }
    }

    /**
     SAVE RECOMMENDATIONS
     Replaces the shelf's old recommendations with the new ones from the provider.
     */
    private func saveRecommendations(axis: String, recommendations: [Recommendation]) {
        
        // CLEAR: old recommendations go (copied first, so the list isn't changed while looping over it)
        let oldRecommendations = shelf.recommendations
        
        for old in oldRecommendations {
            modelContext.delete(old)
        }
        
        // AXIS: one per shelf, replaced each generation
        shelf.recommendationAxis = axis
        
        // SAVE: each recommendation and its book, attached to this shelf
        for recommendation in recommendations {
            modelContext.insert(recommendation.book)
            modelContext.insert(recommendation)
            recommendation.bookshelf = shelf
        }
    }
}
