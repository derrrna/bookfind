//
//  BookView.swift
//  BookFind
//
//  Created by Danna Pabayo on 23/9/2026.
//

import SwiftUI

/**
 BookView (details of a single book).
 */
struct BookView: View {
    
    // 1. INPUT - book or recommendation
    let book: Book
    // Nil for a saved book. Set when opened from a recommendation (shows its reasons).
    let recommendation: Recommendation?
    
    /**
     INIT (BOOK)
     A saved book from a shelf or the wishlist.
     */
    init(book: Book) {
        self.book = book
        self.recommendation = nil
    }
    
    /**
     INIT (RECOMMENDATION)
     A recommended book. The book comes from the recommendation.
     */
    init(recommendation: Recommendation) {
        self.book = recommendation.book
        self.recommendation = recommendation
    }
    
    // 2. ENVIRONMENT
    // User's current text size retrieved through environment
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    // 3. DYNAMIC TYPE
    // Book cover and info icons resize with the preferred text size.
    @ScaledMetric(relativeTo: .title2) private var coverWidth: CGFloat = 180
    @ScaledMetric(relativeTo: .headline) private var infoIconWidth: CGFloat = 24
    
    // 4. VIEW
    var body: some View {
        
        ScrollView {
            
            VStack(spacing: 0) {
                
                // --- COVER, TITLE, AUTHOR
                header
                
                VStack(alignment: .leading, spacing: 24) {
                    
                    // --- RECOMMENDATION REASONS (recommendations only)
                    if let recommendation {
                        reasons(for: recommendation)
                    }
                    
                    // --- BOOK INFORMATION
                    information
                    
                    // --- SYNOPSIS
                    if let synopsis = book.synopsis, synopsis.isEmpty == false {
                        
                        VStack(alignment: .leading, spacing: 8) {
                            
                            Text("Synopsis")
                                .font(.title2.bold())
                                .foregroundStyle(Color.brandPrimary)
                            
                            Text(synopsis)
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)
                .padding(.bottom, 40)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.brandBackground, ignoresSafeAreaEdges: .horizontal)
            }
        }
        
        .background(
            VStack(spacing: 0) {
                Color.brandSurface
                Color.brandBackground
            }
            .ignoresSafeArea()
        )
        
        // TITLES
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle("View Book")
        .toolbarColorScheme(.dark, for: .navigationBar)
        
        // HIDE THE TAB BAR ON THIS PAGE
        .toolbar(.hidden, for: .tabBar)
    }
    
    /**
     HEADER
     Red band holding the cover, the title and the author.
     */
    private var header: some View {
        
        VStack(spacing: 16) {
            
            // --- BOOK COVER
            //DYNAMIC TYPING
            // The cover grows with the text size but never wider than the
            // scroll view minus the side padding, and never under 80pt.
            BookCoverView(
                urlString: book.coverImage,
                aspectRatio: 180.0 / 260.0,
                cornerRadius: 8,
                fillsFrame: false
            )
            .containerRelativeFrame(.horizontal) { length, _ in
                max(min(coverWidth, length - 48), 80)
            }
            
            // --- TITLE AND AUTHOR
            VStack(spacing: 6) {
                
                Text(book.title)
                    .font(.title2.bold())
                
                if let authors = book.authors, authors.isEmpty == false {
                    Text("By \(authors.formatted(.list(type: .and)))")
                        .font(.headline)
                        .foregroundStyle(Color.brandOnSurface.opacity(0.85))
                }
                
                // --- ADD TO WISHLIST BUTTON (only applicable to saved books)
                
                if recommendation == nil {
                    Button {
                        book.wantToBuy.toggle()
                    } label: {
                        
                        // FIXED WIDTH
                        // The "Add to Wishlist" label sits underneath, hidden, so the
                        // capsule always sizes to that longer label. The visible label
                        // is drawn on top. Scales with Dynamic Type, no hard-coded width.
                        ZStack {
                            wishlistLabel(inWishlist: false)
                                .hidden()
                            
                            wishlistLabel(inWishlist: book.wantToBuy)
                        }
                    }
                    .buttonBorderShape(.capsule)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .padding(.top, 8)
                }

            }
            // Inherited by the title, authors and button label.
            .foregroundStyle(Color.brandOnSurface)
            .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .padding(.bottom, 32)
        .background(Color.brandSurface, ignoresSafeAreaEdges: .horizontal)
    }
    
    /**
     INFORMATION
     */
    //DYNAMIC TYPING
    private var information: some View {
        
        let isLarge = dynamicTypeSize.isAccessibilitySize
        let layout = isLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6))
            : AnyLayout(HStackLayout(spacing: 12))
        
        let genres: String = {
            guard let genres = book.genres, genres.isEmpty == false else { return "-" }
            return genres.joined(separator: ", ")
        }()
        
        // One tuple per row. Labels must stay unique, ForEach uses them as ids.
        let rows: [(icon: String, label: String, value: String)] = [
            ("calendar", "Publish Date", book.publishDate ?? "-"),
            ("theatermasks.fill", "Genres", genres),
            ("book.pages", "Pages", book.pageCount.map(String.init) ?? "-")
        ]
        
        return VStack(alignment: .leading, spacing: 12) {
            
            Text("Information")
                .font(.title2.bold())
            
            ForEach(rows, id: \.label) { row in
                
                layout {
                    
                    // --- ICON AND LABEL
                    HStack(spacing: 12) {
                        
                        Image(systemName: row.icon)
                            .frame(width: infoIconWidth)
                        
                        Text(row.label)
                    }
                    
                    if isLarge == false {
                        Spacer(minLength: 12)
                    }
                    
                    // --- VALUE
                    Text(row.value)
                        .multilineTextAlignment(isLarge ? .leading : .trailing)
                }
                .font(.headline)
                .padding(.vertical, 6)
            }
        }
        // Inherited by the heading and every row.
        .foregroundStyle(Color.brandPrimary)
    }
    
    /**
     REASONS
     Why the book was recommended: its place on the shelf's axis and which shelf books it connects to.
     */
    private func reasons(for recommendation: Recommendation) -> some View {
        
        VStack(alignment: .leading, spacing: 24) {
            reasonSection("Bookshelf Relation", text: recommendation.axisPosition)
            reasonSection("Reason for Recommendation", text: recommendation.reasonConnections)
        }
    }
    
    /**
     REASON SECTION
     A heading with one reason under it, same layout as the synopsis. Hidden if the text is missing.
     */
    @ViewBuilder
    private func reasonSection(_ title: String, text: String?) -> some View {
        
        if let text, text.isEmpty == false {
            
            VStack(alignment: .leading, spacing: 8) {
                
                Text(title)
                    .font(.title2.bold())
                    .foregroundStyle(Color.brandPrimary)
                
                Text(text)
            }
        }
    }
    
    /**
     WISHLIST LABEL
     Star and text for the wishlist button, in or out of the wishlist.
     */
    private func wishlistLabel(inWishlist: Bool) -> some View {
        
        Label(
            inWishlist ? "In Wishlist" : "Add to Wishlist",
            systemImage: inWishlist ? "star.fill" : "star"
        )
        .fontWeight(.semibold)
    }
}
