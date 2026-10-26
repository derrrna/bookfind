//
//  BookshelfView.swift
//  BookFind
//
//  Created by Danna Pabayo on 22/9/2026.
//

import SwiftData
import SwiftUI

/**
 BookshelfView (a single bookshelf and its books).
 */
struct BookshelfView: View {
    
    // 1. INPUT
    let shelf: Bookshelf
    
    // 2. STATE VARIABLES
    
    // Editing shelf
    @State private var isEditingShelf: Bool = false
    
    // Removing book
    @State private var isConfirmingRemove: Bool = false
    @State private var bookToRemove: Book?
    
    // Adding a recommendation to a full shelf
    @State private var isShowingShelfFull: Bool = false
    
    
    // 3. ENVIRONMENT
    @Environment(\.modelContext) private var modelContext
    
    // 4. VIEW
    var body: some View {
        
        List {
            
            // --- RECOMMENDATIONS
            Section {
                
                if filteredDisliked.isEmpty {
                    ContentUnavailableView {
                        Label("No Recommendations", systemImage: "sparkles")
                    } description: {
                        Text("Generated recommendations will appear here.")
                    }
                }
                else {
                    
                    LabeledContent {
                        Text(formattedAxis)
                            .font(.callout)

                    } label: {
                        Text("Your Shelf's Shared Conflict")
                            .foregroundStyle(.brandPrimary)
                            .font(.headline)
                    }

                    .listRowBackground(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.brandBackground)
                            .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
                    )
                    .listRowSeparator(.hidden)
                    
                    ForEach(filteredDisliked) { recommendation in
                        
                        VStack(spacing: 12) {
                            
                            HStack(spacing: 12) {
                                
                                // --- BOOK ROW
                                NavigationLink {
                                    BookView(recommendation: recommendation)
                                } label: {
                                    BookRowView(book: recommendation.book)
                                }
                                
                                // LIKE / UNLIKE (NOT a dislike)
                                Button {
                                    recommendation.swipeState = recommendation.swipeState == .liked ? .unswiped : .liked
                                } label: {
                                    Image(systemName: recommendation.swipeState == .liked ? "heart.fill" : "heart")
                                        .foregroundStyle(.white)
                                }
                                .accessibilityLabel(recommendation.swipeState == .liked ? "Unlike recommendation" : "Like recommendation")
                                .buttonStyle(.borderedProminent)
                                .buttonBorderShape(.circle)
                                
                            }
                            
                            // ADD TO BOOKS
                            Button {
                                addToShelf(recommendation)
                            } label: {
                                HStack {
                                    Image(systemName: "plus")
                                    Text("Add to Shelf")
                                }
                                .foregroundStyle(.white)
                                // FULL WIDTH: stretches the capsule across the card
                                .frame(maxWidth: .infinity)
                            }
                            .accessibilityLabel("Add to bookshelf")
                            .buttonStyle(.borderedProminent)
                            .buttonBorderShape(.roundedRectangle)
                        }
                        // CARD: padding moved inside the card, since the row insets are zero
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background { cardBackground(Color(.systemBackground)) }
                        // SHADOW ROOM: small inset so the row doesn't clip the card's shadow
                        .listRowInsets(EdgeInsets(top: 4, leading: 6, bottom: 10, trailing: 6))
                        .listRowBackground(Color.clear)
                        // DISLIKE
                        .listRowSeparator(.hidden)
                        .swipeActions(edge: .trailing) {
                            Button {
                                dislike(recommendation)
                            } label: {
                                Label("Remove", systemImage: "xmark")
                            }
                            .tint(Color.red)
                        }
                        
                    }
                    
                }

            } header: {
                
                HStack {
                    
                    Text("Recommendations")
                        .foregroundStyle(Color.brandPrimary)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Spacer()
                    
                    // --- GENERATE RECOMMENDATIONS BUTTON
                    NavigationLink {
                        RecommendationsView(shelf: shelf)
                    } label: {
                        // text first, symbol after, in one line
                        Text("Find \(Image(systemName: "magnifyingglass"))")
                    }
                    .accessibilityLabel("Find recommendations")
                    .buttonBorderShape(.roundedRectangle)
                    .buttonStyle(.borderedProminent)
                }
                // header lines up with the card edges instead of the text inside the rows
                .listRowInsets(.horizontal, 0)
                // VERTICAL: gap between the header and the card below it
                .padding(.bottom, ListLayout.headerToListSpacing)
            }
            .headerProminence(.increased)
            // HORIZONTAL: how far the card and header sit from the screen edges
            .listSectionMargins(.horizontal, ListLayout.sectionSideMargin)
            
            
            // --- BOOKS
            Section {
                
                // if there are books on the shelf
                if !shelf.books.isEmpty {
                    
                    ForEach(shelf.books) { book in
                    
                        HStack(spacing: 12) {
                        
                            // --- BOOK ROW
                            NavigationLink {
                                BookView(book: book)
                            } label: {
                                BookRowView(book: book)
                            }
                        
                            // --- WANT TO BUY BUTTON
                            Button {
                                book.wantToBuy.toggle()
                            } label: {
                                Image(systemName: book.wantToBuy ? "star.fill" : "star")
                                    .foregroundStyle(Color(.systemBackground))
                            }
                            .accessibilityLabel(book.wantToBuy ? "Remove from wishlist" : "Add to wishlist")
                            .buttonStyle(.borderedProminent)
                            .buttonBorderShape(.circle)
                        }
                
                        // CARD: padding moved inside the card, since the row insets are zero
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background { cardBackground(Color(.systemBackground)) }
                        // SHADOW ROOM: small inset so the row doesn't clip the card's shadow
                        .listRowInsets(EdgeInsets(top: 4, leading: 6, bottom: 10, trailing: 6))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        .swipeActions(edge: .trailing) {
                            Button {
                                bookToRemove = book
                                isConfirmingRemove = true
                            } label: {
                                Label("Remove", systemImage: "trash")
                            }
                            .tint(Color.red)
                        }
                    
                    }
                    
                // if there are no books on the shelf
                } else {
                    ContentUnavailableView {
                        Label("No Books", systemImage: "tray.fill")
                    } description: {
                        Text("Books you have added will appear here.")
                    }
                }
                
            } header: {
                
                HStack {
                    
                    Text("Bookshelf")
                        .foregroundStyle(Color.brandPrimary)
                    
                    Spacer()
                    
                    // --- ADD BOOKS BUTTON
                    NavigationLink {
                        SearchBooksView(shelf: shelf)
                    } label: {
                        // text first, symbol after, in one line
                        Text("Add \(Image(systemName: "plus"))")
                    }
                    .accessibilityLabel("Add books")
                    .buttonBorderShape(.roundedRectangle)
                    .buttonStyle(.borderedProminent)
                }
                // header lines up with the card edges instead of the text inside the rows
                .listRowInsets(.horizontal, 0)
                // VERTICAL: gap between the header and the card below it
                .padding(.bottom, ListLayout.headerToListSpacing)
            }
            .headerProminence(.increased)
            // HORIZONTAL: how far the card and header sit from the screen edges
            .listSectionMargins(.horizontal, ListLayout.sectionSideMargin)

            
        }
        .listSectionSeparator(.hidden)
        // gap between rows, so each row reads as its own card
        .listRowSpacing(12)
        
        // VERTICAL: gap above the first section
        .contentMargins(.top, ListLayout.topSpacing, for: .scrollContent)
        
        // BACKGROUND
        .background(Color(.systemBackground))
        .scrollContentBackground(.hidden)
        
        // TITLES
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle(shelf.name)
        
        // --- TOOLBAR
        .toolbar {
            
            // --- EDIT BOOKSHELF BUTTON
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isEditingShelf = true
                } label: {
                    Image(systemName: "square.and.pencil")
                        .foregroundStyle(.white)
                }
                .buttonBorderShape(.circle)
                .buttonStyle(.borderedProminent)
            }
        }
        
        // ACTION SHEET FOR EDITING SHELF
        .sheet(isPresented: $isEditingShelf) {
            NavigationStack {
                BookshelfEditorView(shelf: shelf)
            }
            .presentationDetents([.fraction(0.3)])
        }
        
        // REMOVE BOOK CONFIRMATION ALERT
        .alert(
            "Remove this book?",
            isPresented: $isConfirmingRemove,
            presenting: bookToRemove
        ) { book in
            Button("Remove", role: .destructive) {
                removeBook(book)
            }
            Button("Cancel", role: .cancel) {}
        } message: { _ in
            Text("If the book is not on another shelf or your wishlist, it will also be deleted.")
        }
        
        // SHELF FULL ALERT
        .alert("Bookshelf Full", isPresented: $isShowingShelfFull) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("A bookshelf can hold up to 10 books. Remove a book to add this one.")
        }
        
    }
    
    /**
     CARD BACKGROUND
     Rounded card with a drop shadow. Corners follow the row's shape, never tighter than 12.
     */
    private func cardBackground(_ fill: Color) -> some View {
        
        let shape = ConcentricRectangle(corners: .concentric(minimum: 12), isUniform: true)
        
        return shape
            .fill(fill)
            .shadow(color: .black.opacity(0.08), radius: 6, y: 3)
    }
    
    /**
     FILTERED DISLIKED
     The shelf's recommendations without the disliked ones (liked and unswiped only).
     */
    private var filteredDisliked: [Recommendation] {
        shelf.recommendations.filter { $0.swipeState != .dislike }
    }

    /**
     DISLIKE
     Marks a recommendation as disliked. It stays saved but drops out of filteredDisliked, so the list hides it.
     */
    private func dislike(_ recommendation: Recommendation) {
        recommendation.swipeState = .dislike
    }

    /**
     FORMATTED AXIS
     The shelf's axis with "vs." in bold.
     */
    private var formattedAxis: AttributedString {
        
        var axis = AttributedString(shelf.recommendationAxis)
        
        if let range = axis.range(of: "vs.") {
            axis[range].inlinePresentationIntent = .stronglyEmphasized
        }
        
        return axis
    }
    
    /**
     ADD TO SHELF
     Moves a recommended book onto the shelf and removes it from the recommendations. Shows an alert if the shelf is full.
     */
    private func addToShelf(_ recommendation: Recommendation) {
        
        // FULL: the proposal caps a shelf at 10 books
        guard shelf.books.count < 10 else {
            isShowingShelfFull = true
            return
        }
        
        shelf.books.append(recommendation.book)
        
        // The book stays (it is on the shelf now), only the recommendation goes
        modelContext.delete(recommendation)
    }
    
    /**
     REMOVE BOOK
     Removes one book from this shelf, and deletes it if no other shelf or the wishlist still has it.
     */
    private func removeBook(_ book: Book) {
        
        // checked before removing, same as deleting a shelf in MyBookshelvesView
        let isOnlyOnThisShelf = book.shelves.allSatisfy { $0 === shelf }
        
        shelf.books.removeAll { $0.id == book.id }
        
        // Not on any other shelf and not wanted, so nothing points at it
        if isOnlyOnThisShelf && book.wantToBuy == false {
            modelContext.delete(book)
        }
        
        bookToRemove = nil
    }
    
}
