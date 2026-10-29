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
    // Nil for a saved book. Set when opened from a recommendation (shows its reason).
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
    // Light or dark mode, for the panel colour and shadow
    @Environment(\.colorScheme) private var colorScheme
    // Landscape on iPhone is a compact height
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    
    // 3. DYNAMIC TYPE
    // Book cover resizes with the preferred text size.
    @ScaledMetric(relativeTo: .title2) private var coverWidth: CGFloat = 180
    
    // 4. VIEW
    var body: some View {
        
        // LANDSCAPE: header on the left (fixed width), panel takes the rest. Portrait: stacked.
        let contentLayout = isLandscape
            ? AnyLayout(HStackLayout(alignment: .top, spacing: 0))
            : AnyLayout(VStackLayout(spacing: 0))
        
        ScrollView {
            
            contentLayout {
                
                // --- COVER, TITLE, AUTHOR
                header
                    // LANDSCAPE: fixed column width, so it never depends on the screen size during a rotation
                    .frame(width: isLandscape ? 300 : nil)
                
                VStack(alignment: .leading, spacing: 24) {
                    
                    // --- RECOMMENDATION REASON (recommendations only)
                    if let recommendation {
                        reasonSection("Reason for Recommendation", text: recommendation.reason)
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

                // PANEL: rounded top corners, same as the MyBookshelvesView list panel
                // Light: white sheet with a shadow. Dark: elevated colour, no shadow.
                .background(alignment: .top) {
                    UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24)
                        .fill(Color.cardBackground)
                        // no shadow in dark mode, or in landscape where the whole screen is the panel colour
                        .shadow(color: .black.opacity(colorScheme == .dark || isLandscape ? 0 : 0.1), radius: 8, y: -2)
                        // TOP SHADOW ONLY: cuts the shadow off at the panel's bottom edge, so there's no line at the end
                        .mask(alignment: .top) {
                            Rectangle()
                                .padding(.top, -20)
                        }
                        .ignoresSafeArea(edges: .horizontal)
                }
            }
        }
        .background {
            VStack(spacing: 0) {
                headerColour
                // LANDSCAPE: header colour is the panel colour, so one colour fills the whole screen
                if isLandscape == false {
                    Color.cardBackground
                }
            }
            .ignoresSafeArea()
        }
        
        // TITLES
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle("View Book")
        // LANDSCAPE (light mode): dark title on the white screen. Otherwise light title on the dark header.
        .toolbarColorScheme(isLandscape && colorScheme == .light ? .light : .dark, for: .navigationBar)
        
        // HIDE THE TAB BAR ON THIS PAGE
        .toolbar(.hidden, for: .tabBar)
    }
    
    /**
     IS LANDSCAPE
     Landscape on iPhone is a compact height.
     */
    private var isLandscape: Bool {
        verticalSizeClass == .compact
    }
    
    /**
     HEADER COLOUR
     LANDSCAPE: the panel colour, so the whole screen is one background.
     */
    private var headerColour: Color {
        isLandscape ? Color.cardBackground : Color.headerBackground
    }
    
    /**
     HEADER TEXT COLOUR
     Cream on the red header. LANDSCAPE: brand primary, since the header sits on the panel colour.
     */
    private var headerTextColour: Color {
        isLandscape ? Color.brandPrimary : Color.brandOnSurface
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
                // LANDSCAPE: also capped to fit the 300pt column
                max(min(coverWidth, length - 48, isLandscape ? 220 : .infinity), 80)
            }
            
            // --- TITLE AND AUTHOR
            VStack(spacing: 6) {
                
                Text(book.title)
                    .font(.title2.bold())
                
                if let formattedAuthors = book.formattedAuthors {
                    Text(formattedAuthors)
                        .font(.headline)
                        .foregroundStyle(headerTextColour.opacity(0.85))
                }
                
                // --- ADD TO WISHLIST BUTTON (only applicable to saved books)
                
                if recommendation == nil {
                    Button {
                        book.wantToBuy.toggle()
                    } label: {
                        // only the star changes, the text is always "Wishlist"
                        Label("Wishlist", systemImage: book.wantToBuy ? "star.fill" : "star")
                            .fontWeight(.semibold)
                    }
                    // VoiceOver can't see the star, so it hears the state instead
                    .accessibilityValue(book.wantToBuy ? "In wishlist" : "Not in wishlist")
                    // MAGIC REPLACE: outline and filled star swap with the SF Symbols replace animation
                    .contentTransition(.symbolEffect(.replace.magic(fallback: .replace)))
                    .buttonBorderShape(.capsule)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .padding(.top, 8)
                }

            }
            // Inherited by the title, authors and button label.
            .foregroundStyle(headerTextColour)
            .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .padding(.bottom, 32)
        // RED BEHIND CORNERS: runs 24pt under the panel so its rounded corners show red, not the screen background
        .background(alignment: .top) {
            headerColour
                .padding(.bottom, -24)
                .ignoresSafeArea(edges: .horizontal)
        }
    }
    
    /**
     INFORMATION
     */
    //DYNAMIC TYPING
    private var information: some View {
        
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
            
            ForEach(rows, id: \.label) { row in
                
                // LABELED CONTENT: icon and label on the left, value on the right (SwiftUI built-in)
                LabeledContent {
                    Text(row.value)
                } label: {
                    Label(row.label, systemImage: row.icon)
                }
                .font(.headline)
                .padding(.vertical, 6)
            }
        }
        // ACCESSIBILITY SIZES: value moves under the label (shared style from AdaptiveLayout)
        .labeledContentStyle(.adaptive)
        // No card: plain text rows on the panel
        // Inherited by every row.
        .foregroundStyle(Color.brandPrimary)
    }
    
    /**
     REASON SECTION
     A heading with the reason under it, in an outlined card (same as the shelf's Shared Conflict). Hidden if the text is missing.
     */
    @ViewBuilder
    private func reasonSection(_ title: String, text: String?) -> some View {
        
        if let text, text.isEmpty == false {
            
            // Same look and sizes as the shelf's Shared Conflict card
            VStack(alignment: .leading, spacing: 4) {
                
                Text(title)
                    .font(.headline)
                    .foregroundStyle(Color.brandPrimary)
                
                Text(text)
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .outlinedCard()
        }
    }
}
