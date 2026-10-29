//
//  BookView.swift
//  BookFind
//
//  Created by Danna Pabayo on 23/9/2026.
//

import SwiftUI

/**
 Shows the book's details in full.
 Can either show a Recommendation or a normal Book.
 */
struct BookView: View {
    
    // 1. INPUT
    let book: Book
    // Nil for a saved book. Set when opened from a recommendation (shows its reason).
    let recommendation: Recommendation?
    
    // TODO: do these inits really need to be here. How to remove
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
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    
    // 3. DYNAMIC TYPE
    @ScaledMetric(relativeTo: .title2) private var coverWidth: CGFloat = 180
    
    var body: some View {
        
        // LANDSCAPE: header on the left (fixed width), panel takes the rest. Portrait: stacked.
        let contentLayout = isLandscape
            ? AnyLayout(HStackLayout(alignment: .top, spacing: 0))
            : AnyLayout(VStackLayout(spacing: 0))
        
        ScrollView {
            
            contentLayout {
                
                // --- COVER, TITLE, AUTHOR
                // fixed column width, so it never depends on the screen size during a rotation
                header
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

                // PANEL
                // Light: white sheet with a shadow. Dark: elevated colour, no shadow.
                .background(alignment: .top) {
                    UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24)
                        .fill(Color.cardBackground)
                        // no shadow in dark mode, or in landscape where the whole screen is the panel colour
                        .shadow(color: .black.opacity(colorScheme == .dark || isLandscape ? 0 : 0.1), radius: 8, y: -2)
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
                if isLandscape == false {
                    Color.cardBackground
                }
            }
            .ignoresSafeArea()
        }
        
        // TITLES
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle("View Book")
        // For landscape,(light mode): dark title on the white screen. Otherwise light title on the dark header.
        .toolbarColorScheme(isLandscape && colorScheme == .light ? .light : .dark, for: .navigationBar)
        
        // HIDE THE TAB BAR ON THIS PAGE
        .toolbar(.hidden, for: .tabBar)
    }
    
    /**
     If the iPhone is in compact height (aka landscape mode).
     */
    private var isLandscape: Bool {
        verticalSizeClass == .compact
    }
    
    /**
     Header colour (changes based on orientation).
     */
    private var headerColour: Color {
        isLandscape ? Color.cardBackground : Color.headerBackground
    }
    
    /**
     Header text colour (changes based on orientation).
     */
    private var headerTextColour: Color {
        isLandscape ? Color.brandPrimary : Color.brandOnSurface
    }
    
    /**
     The header.
     */
    private var header: some View {
        
        VStack(spacing: 16) {
            
            // --- BOOK COVER
            BookCoverView(
                urlString: book.coverImage,
                aspectRatio: 180.0 / 260.0,
                cornerRadius: 8,
                fillsFrame: false
            )
            .containerRelativeFrame(.horizontal) { length, _ in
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
                    .accessibilityValue(book.wantToBuy ? "In wishlist" : "Not in wishlist")
                    // MAGIC REPLACE: outline and filled star swap with the SF Symbols replace animation
                    .contentTransition(.symbolEffect(.replace.magic(fallback: .replace)))
                    .buttonBorderShape(.capsule)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .padding(.top, 8)
                }

            }
            .foregroundStyle(headerTextColour)
            .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .padding(.bottom, 32)
        .background(alignment: .top) {
            headerColour
                .padding(.bottom, -24)
                .ignoresSafeArea(edges: .horizontal)
        }
    }
    
    /**
     Book information rows.
     */
    private var information: some View {
        
        let genres: String = {
            guard let genres = book.genres, genres.isEmpty == false else { return "-" }
            return genres.joined(separator: ", ")
        }()
        
        let rows: [(icon: String, label: String, value: String)] = [
            ("calendar", "Publish Date", book.publishDate ?? "-"),
            ("theatermasks.fill", "Genres", genres),
            ("book.pages", "Pages", book.pageCount.map(String.init) ?? "-")
        ]
        
        return VStack(alignment: .leading, spacing: 12) {
            
            ForEach(rows, id: \.label) { row in
    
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
        .foregroundStyle(Color.brandPrimary)
    }
    
    /**
     A heading with the reason for recommendation under it, in an outlined card. Hidden if the text is missing.
     */
    @ViewBuilder
    //TODO: any options other than a view builder?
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
