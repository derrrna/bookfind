//
//  BookshelfView.swift
//  BookFind
//
//  Created by Danna Pabayo on 22/9/2026.
//

import SwiftData
import SwiftUI

/**
 BookshelfView (a single bookshelf and its books, recommendations).
 */
struct BookshelfView: View {
    
    let shelf: Bookshelf
    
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
    
    // Dynamic typing
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    var body: some View {
        
        // ROW LAYOUT: book row and its button side by side,
        // or stacked with the button underneath at accessibility text sizes
        let rowLayout = AnyLayout.adaptive(
            isVertical: dynamicTypeSize.isAccessibilitySize,
            vertical: VStackLayout(alignment: .leading, spacing: 12)
        )
        
        return List {
            
            // --- RECOMMENDATIONS
            Section {
                
                if shelf.visibleRecommendations.isEmpty {
                    ContentUnavailableView {
                        Label("No Recommendations", systemImage: "sparkles")
                    } description: {
                        Text("Generated recommendations will appear here.")
                    }
                    .background { CardBackgroundView() }
                    .cardAlignedInsets()
                    .listRowBackground(Color.clear)
                    
                }
                
                else {
                    
                    // Shows the shelf's shared conflict. Uses card styling
                    LabeledContent {
                        Text(formattedAxis)
                            .font(.callout)

                    } label: {
                        Text("Your Shelf's Shared Conflict")
                            .foregroundStyle(.brandPrimary)
                            .font(.headline)
                    }
                    .outlinedCard()
                    .cardRowInsets()
                    
                    ForEach(shelf.visibleRecommendations) { recommendation in
                        
                        VStack(spacing: 12) {
                            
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
                            
                            // ADD REC TO BOOKSHELF
                            Button {
                                addToShelf(recommendation: recommendation)
                            } label: {
                                HStack {
                                    Image(systemName: "plus")
                                    Text("Add to Shelf")
                                }
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                            }
                            .accessibilityLabel("Add to bookshelf")
                            .buttonStyle(.borderedProminent)
                            .buttonBorderShape(.roundedRectangle)
                        }
                        .cardRowStyle()
                        .listRowSeparator(.hidden)
                        
                        // DISLIKE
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
            .listSectionMargins(.horizontal, ListLayout.sectionSideMargin)
            
            // --- BOOKS
            Section {
                
                // if there are books on the shelf
                if !shelf.books.isEmpty {
                    
                    ForEach(shelf.books) { book in
                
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
                        .cardRowStyle()
                        .listRowSeparator(.hidden)
                        
                        // DELETE BOOK (swipe)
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
                    .background { CardBackgroundView() }
                    .cardAlignedInsets()
                    .listRowBackground(Color.clear)
                }
                
            } header: {
                
                // --- ADD BOOKS BUTTON
                // Button not a NavigationLink, so full shelf shows alert and doesn't open shelf
                SectionHeaderButton(
                    title: "Bookshelf",
                    buttonTitle: "Add",
                    systemImage: "plus",
                    accessibilityLabel: "Add books"
                ) {
                    if shelf.isFull {
                        showShelfFullAlert()
                    } else {
                        isAddingBooks = true
                    }
                }
            }
            .headerProminence(.increased)
            .listSectionMargins(.horizontal, ListLayout.sectionSideMargin)

            
        }
        .cardListLayout()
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
     Marks a recommendation as disliked.
     Stays saved but drops out of the shelf's visibleRecommendations, so the list hides it.
     */
    private func dislike(_ recommendation: Recommendation) {
        recommendation.swipeState = .dislike
    }

    /**
     The shelf's axis with "vs." in bold.
     */
    //TODO: move into Bookshelf?
    private var formattedAxis: AttributedString {
        
        var axis = AttributedString(shelf.recommendationAxis)
        if let range = axis.range(of: "vs.") {
            axis[range].inlinePresentationIntent = .stronglyEmphasized
        }
        return axis
    }
    
    /**
     Shared by the Add button and a recommendation's Add to Shelf.
     */
    private func showShelfFullAlert() {
        // nothing is being deleted, so the alert shows OK instead of Delete
        clearDeleteTargets()
        alertTitle = "Bookshelf Full"
        alertMessage = "A bookshelf can hold up to \(Bookshelf.shelfCapacity) books. Remove a book to add another."
        isShowingAlert = true
    }
    
    /**
     Moves a recommended book onto the shelf and removes it from the recommendations.
     Shows an alert if the shelf is full.
     */
    private func addToShelf(recommendation: Recommendation) {
        
        // Check that it's not full first
        guard shelf.addRecommendedBook(recommendation: recommendation) else {
            showShelfFullAlert()
            return
        }
    }
    
    /**
     Runs the delete the alert confirmed, then clears what was waiting to be deleted.
     */
    private func confirmDelete() {
        // ANIMATION: Fixes issue with the swipeAction removing animation
        withAnimation {
            if let bookToDelete {
                shelf.removeBook(book: bookToDelete)
            }
            if let recommendationToDelete {
                dislike(recommendationToDelete)
            }
        }
        clearDeleteTargets()
    }
    
    /**
     Clears delete targets for either a book or recommendation
     so the next alert is not mistaken for a delete confirmation.
     */
    private func clearDeleteTargets() {
        bookToDelete = nil
        recommendationToDelete = nil
    }
    
}
