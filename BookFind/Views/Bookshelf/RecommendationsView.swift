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
    
    let shelf: Bookshelf
    
    // Recommendation generation
    private let recommendationProvider = RecommendationProvider()
    
    // True while a model is generating (shows the spinner)
    @State private var isGenerating: Bool = false
    // Stops a second generation when coming back to this page from a book
    @State private var hasGenerated: Bool = false
    
    // Alert
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    @State private var isShowingAlert: Bool = false
    
    // Tips
    @State private var tipsStartDate: Date = Date()
    private static let tipInterval: TimeInterval = 5
    private static let tips: [(icon: String, tip: String)] = [
        ("star.fill", "Tap the star on a book to add it to your Wishlist."),
        ("heart.fill", "Tap the heart on a recommendation to like it. Your likes influence the next set of recommendations."),
        ("plus.circle.fill", "Tap Add to Shelf on a recommendation to move it onto your bookshelf."),
        ("books.vertical.fill", "Each bookshelf holds up to \(Bookshelf.shelfCapacity) books."),
        ("map.fill", "The Bookshops tab shows bookshops near you. Pull down to refresh the list."),
        ("trash.fill", "Swipe left on a book or recommendation to delete it.")
    ]

    @Environment(\.dismiss) private var dismiss
    
    // 4. VIEW
    var body: some View {

        ScrollView {
            
            VStack(spacing: 24) {
            
                if isGenerating {
                
                    TimelineView(.periodic(from: tipsStartDate, by: Self.tipInterval)) { context in
                    
                        let index = tipIndex(at: context.date)
                    
                        ZStack {
                            DisplayTipCard(icon: Self.tips[index].icon, tip: Self.tips[index].tip)
                                .id(index)
                                .transition(.opacity)
                        }
                        .animation(.easeInOut, value: index)
                    }
                
                } else if shelf.recommendations.isEmpty {
                    ContentUnavailableView(
                        "No Recommendations",
                        systemImage: "sparkles",
                        description: Text("Generated recommendations will appear here.")
                    )
                }
            }
            .multilineTextAlignment(.center)
            .padding(24)
            .frame(maxWidth: .infinity)
        }
        .defaultScrollAnchor(.center, for: .alignment)
        
        // BACKGROUND
        .background(Color.brandBackground)
        
        // TITLES
        .navigationBarTitleDisplayMode(.inline)
        
        // HIDE THE TAB BAR ON THIS PAGE
        .toolbar(.hidden, for: .tabBar)
        .navigationTitle("Recommendations")
        
        // ERROR ALERT
        .alert(alertTitle, isPresented: $isShowingAlert) {
            Button("OK", role: .cancel) {
                dismiss()
            }
        } message: {
            Text(alertMessage)
        }
        
        // GENERATE - once per visit to this page
        .task {
            await generateRecommendations()
        }
        
    }

    /**
     TODO
     */
    private func tipIndex(at date: Date) -> Int {
        let elapsed = date.timeIntervalSince(tipsStartDate)
        let tipsShown = Int(elapsed / Self.tipInterval)
        return tipsShown % Self.tips.count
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
            shelf.replaceRecommendations(recommendations: result.recommendations, axis: result.axis)
            hasGenerated = true
            dismiss()
            
        } catch is CancellationError {
            // Page was closed mid-generation. Nothing to show.
            
        } catch {
            // A request that was cancelled after the page closed: ignore it
            guard !Task.isCancelled else { return }
            
            // Generation or matching failed: show the error's message in the alert
            alertTitle = "Unable to Generate Recommendations"
            alertMessage = error.localizedDescription
            isShowingAlert = true
        }
    }
}

/**
 Shows one display tip.
 */
struct DisplayTipCard: View {
    
    let icon: String
    let tip: String
    
    @ScaledMetric(relativeTo: .title) private var iconSize: CGFloat = 40
    
    var body: some View {
        
        VStack {
            Image(systemName: icon)
                .font(.system(size: min(iconSize, 72)))
                .accessibilityHidden(true)
            
            Text("Did you Know?")
                .font(.title2)
                .fontWeight(.bold)
            
            Text(tip)
                .font(.callout)
            
            Spacer()
            
            ProgressView()

        }
        .foregroundStyle(Color.brandPrimary)
        .accessibilityElement(children: .combine)
        
    }
    
}
