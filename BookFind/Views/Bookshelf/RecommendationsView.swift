//
//  RecommendationsView.swift
//  BookFind
//
//  Created by Danna Pabayo on 18/10/2026.
//

import SwiftUI

/**
 RecommendationsView (generates and lists a shelf's book recommendations).
 */
struct RecommendationsView: View {
    
    // 1. INPUT
    let shelf: Bookshelf
    
    // 2. STATE VARIABLES
    
    // True while a model is generating (shows the spinner)
    @State private var isGenerating: Bool = false
    // Stops a second generation when coming back to this page from a book
    @State private var hasGenerated: Bool = false
    
    // Error handling
    @State private var errorMessage: String = ""
    @State private var isShowingError: Bool = false
    
    // Recommendation generation
    private let recommendationProvider = RecommendationProvider()
    
    // 3. VIEW
    var body: some View {
        
        List {
            
            //TODO: replace with UI from Figma later with swiping feature.
            ForEach(shelf.recommendations) { recommendation in
                BookRowView(book: recommendation.book)
            }
            
        }
        
        // IF NO RECOMMENDATIONS: spinner while generating, otherwise the empty message
        .overlay {
            if shelf.recommendations.isEmpty {
                if isGenerating {
                    ProgressView("Generating recommendations…")
                } else {
                    ContentUnavailableView(
                        "No Recommendations",
                        systemImage: "sparkles",
                        description: Text("Generated recommendations will appear here.")
                    )
                }
            }
        }
        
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
            let data = try await recommendationProvider.generate(for: shelf)
            hasGenerated = true
            
            // TEMP: T5b test, prints the raw result. Replaced by saving in T5e.
            print("RECOMMENDATIONS:", data)
            
        } catch is CancellationError {
            // Page was closed mid-generation. Nothing to show.
            
        } catch {
            // A request that was cancelled after the page closed: ignore it
            guard !Task.isCancelled else { return }
            
            // Gemini and the fallback both failed: show the error's message in the alert
            errorMessage = error.localizedDescription
            isShowingError = true
        }
    }
}
