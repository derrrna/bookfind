//
//  BookshelfView.swift
//  BookFind
//
//  Created by Danna Pabayo on 22/9/2026.
//

import SwiftData
import SwiftUI

/**
 What the delete alert is confirming, with its own title and message.
 */
private enum DeleteTarget {
    
    case book(Book)
    case recommendation(Recommendation)
    
    var title: String {
        switch self {
        case .book:           return "Delete this book?"
        case .recommendation: return "Delete this recommendation?"
        }
    }
    
    var message: String {
        switch self {
        case .book:           return "If the book is not on another shelf or your wishlist, it will also be deleted."
        case .recommendation: return "It will not be recommended again."
        }
    }
}

/**
 BookshelfView (a single bookshelf and its books).
 */
struct BookshelfView: View {
    
    // 1. INPUT
    let shelf: Bookshelf
    
    // 2. STATE VARIABLES
    
    // Editing shelf
    @State private var isEditingShelf: Bool = false
    
    // Deleting a book or recommendation: one alert, its title and message follow what is being deleted
    @State private var isConfirmingDelete: Bool = false
    @State private var itemToDelete: DeleteTarget?
    
    // Adding to a full shelf (Add button or a recommendation's Add to Shelf)
    @State private var isShowingShelfFull: Bool = false
    
    // Opening the book search (only after the shelf has room)
    @State private var isAddingBooks: Bool = false
    
    // Opening recommendations
    @State private var isFindingRecommendations: Bool = false
    
    // 3. ENVIRONMENT
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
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
                    // WIDTH: card drawn inside the row with no side insets, so it runs from
                    // where the header text starts to where the Find button ends
                    .background { cardBackground(Color(.secondarySystemGroupedBackground)) }
                    .listRowInsets(.horizontal, 6)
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
                    // shared style from AppTheme (also used by BookView's Reason for Recommendation)
                    .outlinedCard()
                    .listRowInsets(EdgeInsets(top: 4, leading: 6, bottom: 10, trailing: 6))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    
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
                                Button {
                                    recommendation.swipeState = recommendation.swipeState == .liked ? .unswiped : .liked
                                } label: {
                                    // ACCESSIBILITY SIZES: icon with a word, in a rectangle
                                    if dynamicTypeSize.isAccessibilitySize {
                                        Label("Like", systemImage: recommendation.swipeState == .liked ? "heart.fill" : "heart")
                                            .foregroundStyle(.white)
                                    } else {
                                        Image(systemName: recommendation.swipeState == .liked ? "heart.fill" : "heart")
                                            .foregroundStyle(.white)
                                    }
                                }
                                .accessibilityLabel(recommendation.swipeState == .liked ? "Unlike recommendation" : "Like recommendation")
                                // BOUNCE: the heart bounces once each time it is liked or unliked
                                .symbolEffect(.bounce, value: recommendation.swipeState == .liked)
                                .buttonStyle(.borderedProminent)
                                .buttonBorderShape(dynamicTypeSize.isAccessibilitySize ? .roundedRectangle : .circle)
                                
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
                        // CARD: shared list card style from AppTheme (also used by Wishlist and Bookshops)
                        .listCard()
                        // DISLIKE
                        .listRowSeparator(.hidden)
                        .swipeActions(edge: .trailing) {
                            Button {
                                itemToDelete = .recommendation(recommendation)
                                isConfirmingDelete = true
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                            .tint(Color.red)
                        }
                        
                    }
                    
                }

            } header: {
                
                headerLayout {

                    Text("Recommendations")
                        .foregroundStyle(Color.brandPrimary)
                        .font(.title2)
                        .fontWeight(.bold)

                    // only side by side needs the gap pushing the button right
                    if !dynamicTypeSize.isAccessibilitySize {
                        Spacer()
                    }

                    // --- GENERATE RECOMMENDATIONS BUTTON
                    // A button that opens RecommendationsView through navigationDestination (same as the Add button)
                    Button {
                        isFindingRecommendations = true
                    } label: {
                        // text first, symbol after
                        HStack(spacing: 4) {
                            Text("Find")
                            Image(systemName: "magnifyingglass")
                        }
                    }
                    .accessibilityLabel("Find recommendations")
                    .buttonBorderShape(.roundedRectangle)
                    .buttonStyle(.borderedProminent)
                }
                // header lines up with the card edges (cards also sit 6 in) instead of the text inside the rows
                .listRowInsets(.horizontal, 6)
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
                    
                        // ACCESSIBILITY SIZES: button moves under the title and author
                        rowLayout {
                        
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
                                // ACCESSIBILITY SIZES: icon with a word, in a rectangle
                                if dynamicTypeSize.isAccessibilitySize {
                                    Label("Wishlist", systemImage: book.wantToBuy ? "star.fill" : "star")
                                        .foregroundStyle(.white)
                                } else {
                                    Image(systemName: book.wantToBuy ? "star.fill" : "star")
                                        .foregroundStyle(.white)
                                }
                            }
                            .accessibilityLabel(book.wantToBuy ? "Remove from wishlist" : "Add to wishlist")
                            // MAGIC REPLACE: outline and filled symbol swap with the SF Symbols replace animation
                            .contentTransition(.symbolEffect(.replace.magic(fallback: .replace)))
                            .buttonStyle(.borderedProminent)
                            .buttonBorderShape(dynamicTypeSize.isAccessibilitySize ? .roundedRectangle : .circle)
                        }
                
                        // CARD: shared list card style from AppTheme (also used by Wishlist and Bookshops)
                        .listCard()
                        .listRowSeparator(.hidden)
                        .swipeActions(edge: .trailing) {
                            Button {
                                itemToDelete = .book(book)
                                isConfirmingDelete = true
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
                    .background { cardBackground(Color(.secondarySystemGroupedBackground)) }
                    .listRowInsets(.horizontal, 6)
                    .listRowBackground(Color.clear)
                }
                
            } header: {
                
                headerLayout {

                    Text("Bookshelf")
                        .foregroundStyle(Color.brandPrimary)

                    // only side by side needs the gap pushing the button right
                    if !dynamicTypeSize.isAccessibilitySize {
                        Spacer()
                    }

                    // --- ADD BOOKS BUTTON
                    // A button, not a NavigationLink, so a full shelf shows the alert instead of opening search
                    Button {
                        if hasRoom() {
                            isAddingBooks = true
                        }
                    } label: {
                        // text first, symbol after
                        HStack(spacing: 4) {
                            Text("Add")
                            Image(systemName: "plus")
                        }
                    }
                    .accessibilityLabel("Add books")
                    .buttonBorderShape(.roundedRectangle)
                    .buttonStyle(.borderedProminent)
                }
                // header lines up with the card edges (cards also sit 6 in) instead of the text inside the rows
                .listRowInsets(.horizontal, 6)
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
        // Light: white. Dark: brand maroon.
        .background(colorScheme == .dark ? Color.brandBackground : Color(.systemBackground))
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
        
        // DELETE CONFIRMATION ALERT (book or recommendation)
        .alert(
            itemToDelete?.title ?? "",
            isPresented: $isConfirmingDelete,
            presenting: itemToDelete
        ) { item in
            Button("Delete", role: .destructive) {
                delete(item)
            }
            Button("Cancel", role: .cancel) {}
        } message: { item in
            Text(item.message)
        }
        
        // BOOK SEARCH (opened by the Add button)
        .navigationDestination(isPresented: $isAddingBooks) {
            SearchBooksView(shelf: shelf)
        }
        
        // RECOMMENDATIONS (opened by the Find button)
        .navigationDestination(isPresented: $isFindingRecommendations) {
            RecommendationsView(shelf: shelf)
        }
        
        // SHELF FULL ALERT
        .alert("Bookshelf Full", isPresented: $isShowingShelfFull) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("A bookshelf can hold up to 10 books. Remove a book to add another.")
        }
        
    }
    
    /**
     HEADER LAYOUT
     Title and button side by side, or stacked with the button underneath at accessibility text sizes.
     */
    private var headerLayout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout())
    }

    /**
     ROW LAYOUT
     Book row and its button side by side, or stacked with the button underneath at accessibility text sizes.
     */
    private var rowLayout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(spacing: 12))
    }

    /**
     CARD BACKGROUND
     Empty-state cards only (rows use .listCard() from AppTheme).
     Rounded card. Light: given fill with the shared lifted shadow.
     Dark: "elevated" fill, the page colour made slightly lighter, no border (Apple HIG Dark Mode: base and elevated colours).
     Corners follow the row's shape, never tighter than 12.
     */
    private func cardBackground(_ fill: Color) -> some View {

        let shape = ConcentricRectangle(corners: .concentric(minimum: 12), isUniform: true)
        let isDark = colorScheme == .dark

        return shape
            // ELEVATED (dark): shared colour from AppTheme
            .fill(isDark ? Color.brandElevated : fill)
            // LIFTED SHADOW (light only): shared values from CardShadow in AppTheme
            .cardShadow(!isDark)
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
            isShowingShelfFull = true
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
     DELETE
     Runs the delete the alert confirmed, then clears it.
     */
    private func delete(_ item: DeleteTarget) {
        // ANIMATION: the row slides out of the list once the alert confirms
        withAnimation {
            switch item {
            case .book(let book):
                removeBook(book)
            case .recommendation(let recommendation):
                dislike(recommendation)
            }
        }
        itemToDelete = nil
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
