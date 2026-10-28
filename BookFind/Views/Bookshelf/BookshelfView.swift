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
    
    // Deleting a book or recommendation (set when the swipe fires, cleared when the alert closes)
    @State private var bookToDelete: Book?
    @State private var recommendationToDelete: Recommendation?
    
    // Alert: delete confirmation (Delete + Cancel) or Bookshelf Full (OK)
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    @State private var isShowingAlert: Bool = false
    
    // Opening the book search (only after the shelf has room)
    @State private var isAddingBooks: Bool = false
    
    // Opening recommendations
    @State private var isFindingRecommendations: Bool = false
    
    // 3. ENVIRONMENT
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    // 4. VIEW
    var body: some View {
        
        // ROW LAYOUT: book row and its button side by side, or stacked with the button underneath at accessibility text sizes
        let rowLayout = AnyLayout.adaptive(
            isVertical: dynamicTypeSize.isAccessibilitySize,
            vertical: VStackLayout(alignment: .leading, spacing: 12)
        )
        
        return List {
            
            // --- RECOMMENDATIONS
            Section {
                
                if filteredDisliked.isEmpty {
                    ContentUnavailableView {
                        Label("No Recommendations", systemImage: "sparkles")
                    } description: {
                        Text("Generated recommendations will appear here.")
                    }
                    // WIDTH: card drawn inside the row with no side insets, so it runs from
                    // where the header text starts to where the Find button ends
                    .background { CardBackgroundView() }
                    .cardAlignedInsets()
                    .listRowBackground(Color.clear)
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

                    // CARD: drawn inside the row (like the other cards) so the list does not clip its edges
                    // shared style from CardStyles (also used by BookView's Reason for Recommendation)
                    .outlinedCard()
                    .cardRowInsets()
                    
                    ForEach(filteredDisliked) { recommendation in
                        
                        VStack(spacing: 12) {
                            
                            // ACCESSIBILITY SIZES: button moves under the title and author
                            rowLayout {
                                
                                // --- BOOK ROW
                                NavigationLink {
                                    BookView(recommendation: recommendation)
                                } label: {
                                    BookRowView(book: recommendation.book)
                                }
                                
                                // LIKE / UNLIKE (NOT a dislike)
                                ToggleIconButton(
                                    title: "Like",
                                    systemImage: "heart",
                                    isOn: recommendation.swipeState == .liked,
                                    accessibilityLabel: recommendation.swipeState == .liked ? "Unlike recommendation" : "Like recommendation"
                                ) {
                                    recommendation.swipeState = recommendation.swipeState == .liked ? .unswiped : .liked
                                }
                                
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
                        // CARD: shared card row style from CardStyles (also used by Wishlist and Bookshops)
                        .cardRowStyle()
                        // DISLIKE
                        .listRowSeparator(.hidden)
                        .swipeActions(edge: .trailing) {
                            Button {
                                recommendationToDelete = recommendation
                                alertTitle = "Delete this recommendation?"
                                alertMessage = "It will not be recommended again."
                                isShowingAlert = true
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                            .tint(Color.red)
                        }
                        
                    }
                    
                }

            } header: {
                
                // --- GENERATE RECOMMENDATIONS BUTTON
                // Opens RecommendationsView through navigationDestination (same as the Add button)
                SectionHeaderButton(
                    title: "Recommendations",
                    buttonTitle: "Find",
                    systemImage: "magnifyingglass",
                    accessibilityLabel: "Find recommendations"
                ) {
                    isFindingRecommendations = true
                }
            }
            .headerProminence(.increased)
            // HORIZONTAL: how far the card and header sit from the screen edges
            .listSectionMargins(.horizontal, ListLayout.sectionSideMargin)
            
            
            // --- BOOKS
            Section {
                
                // if there are books on the shelf
                if !shelf.books.isEmpty {
                    
                    ForEach(shelf.books) { book in
                    
                        // ACCESSIBILITY SIZES: button moves under the title and author
                        rowLayout {
                        
                            // --- BOOK ROW
                            NavigationLink {
                                BookView(book: book)
                            } label: {
                                BookRowView(book: book)
                            }
                        
                            // --- WANT TO BUY BUTTON
                            ToggleIconButton(
                                title: "Wishlist",
                                systemImage: "star",
                                isOn: book.wantToBuy,
                                accessibilityLabel: book.wantToBuy ? "Remove from wishlist" : "Add to wishlist"
                            ) {
                                book.wantToBuy.toggle()
                            }
                        }
                
                        // CARD: shared card row style from CardStyles (also used by Wishlist and Bookshops)
                        .cardRowStyle()
                        .listRowSeparator(.hidden)
                        .swipeActions(edge: .trailing) {
                            Button {
                                bookToDelete = book
                                alertTitle = "Delete this book?"
                                alertMessage = "If the book is not on another shelf or your wishlist, it will also be deleted."
                                isShowingAlert = true
                            } label: {
                                Label("Delete", systemImage: "trash")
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
                    // WIDTH: same as the No Recommendations card, lined up with the header
                    .background { CardBackgroundView() }
                    .cardAlignedInsets()
                    .listRowBackground(Color.clear)
                }
                
            } header: {
                
                // --- ADD BOOKS BUTTON
                // A button, not a NavigationLink, so a full shelf shows the alert instead of opening search
                SectionHeaderButton(
                    title: "Bookshelf",
                    buttonTitle: "Add",
                    systemImage: "plus",
                    accessibilityLabel: "Add books"
                ) {
                    if hasRoom() {
                        isAddingBooks = true
                    }
                }
            }
            .headerProminence(.increased)
            // HORIZONTAL: how far the card and header sit from the screen edges
            .listSectionMargins(.horizontal, ListLayout.sectionSideMargin)

            
        }
        // LIST LAYOUT: shared card list layout from CardStyles
        .cardListLayout()
        
        // BACKGROUND
        .background(Color.screenBackground)
        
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
                    // EDIT ICON: pencil, the SF Symbol listed for Rename
                    Image(systemName: "pencil")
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
        
        // ALERT: delete confirmation if something is waiting to be deleted, otherwise Bookshelf Full
        .alert(alertTitle, isPresented: $isShowingAlert) {
            if bookToDelete != nil || recommendationToDelete != nil {
                Button("Delete", role: .destructive) {
                    confirmDelete()
                }
                Button("Cancel", role: .cancel) {
                    clearDeleteTargets()
                }
            } else {
                Button("OK", role: .cancel) {}
            }
        } message: {
            Text(alertMessage)
        }
        
        // BOOK SEARCH (opened by the Add button)
        .navigationDestination(isPresented: $isAddingBooks) {
            SearchBooksView(shelf: shelf)
        }
        
        // RECOMMENDATIONS (opened by the Find button)
        .navigationDestination(isPresented: $isFindingRecommendations) {
            RecommendationsView(shelf: shelf)
        }
        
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
     HAS ROOM
     True if the shelf can take another book. If it is full, shows the Bookshelf Full alert.
     Shared by the Add button and a recommendation's Add to Shelf.
     */
    private func hasRoom() -> Bool {
        
        // FULL: the proposal caps a shelf at 10 books
        guard shelf.books.count < 10 else {
            // nothing is being deleted, so the alert shows OK instead of Delete
            clearDeleteTargets()
            alertTitle = "Bookshelf Full"
            alertMessage = "A bookshelf can hold up to 10 books. Remove a book to add another."
            isShowingAlert = true
            return false
        }
        return true
    }
    
    /**
     ADD TO SHELF
     Moves a recommended book onto the shelf and removes it from the recommendations. Shows an alert if the shelf is full.
     */
    private func addToShelf(_ recommendation: Recommendation) {
        
        guard hasRoom() else { return }
        
        shelf.books.append(recommendation.book)
        
        // The book stays (it is on the shelf now), only the recommendation goes
        modelContext.delete(recommendation)
    }
    
    /**
     CONFIRM DELETE
     Runs the delete the alert confirmed, then clears what was waiting to be deleted.
     */
    private func confirmDelete() {
        // ANIMATION: the row slides out of the list once the alert confirms
        withAnimation {
            if let bookToDelete {
                removeBook(bookToDelete)
            }
            if let recommendationToDelete {
                dislike(recommendationToDelete)
            }
        }
        clearDeleteTargets()
    }
    
    /**
     CLEAR DELETE TARGETS
     Empties both, so the next alert is not mistaken for a delete confirmation.
     */
    private func clearDeleteTargets() {
        bookToDelete = nil
        recommendationToDelete = nil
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
        
    }
    
}
