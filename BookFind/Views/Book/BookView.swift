//
//  BookView.swift
//  BookFind
//
//  Created by Danna Pabayo on 23/9/2026.
//

import SwiftData
import SwiftUI

// STRUCTS

/**
 A single row of book information (icon, label, value).
 */
private struct InfoField: Identifiable {
    
    let icon: String
    let label: String
    let value: String
    
    var id: String { label }
}

/**
 BookView (details of a single book).
 */
struct BookView: View {
    
    // 1. INPUT
    var book: Book
    
    // 2. ENVIRONMENT
    @Environment(\.modelContext) private var modelContext
    // User's current text size retrieved through environment
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    // 3. DYNAMIC TYPE
    // Book cover and info icons resize with the preferred text size.
    //DYNAMIC TYPING
    @ScaledMetric(relativeTo: .title2) private var coverWidth: CGFloat = 180
    @ScaledMetric(relativeTo: .subheadline) private var infoIconWidth: CGFloat = 24
    
    // 4. VIEW
    var body: some View {
        
        GeometryReader { proxy in
            
            ScrollView {
                
                VStack(spacing: 0) {
                    
                    // --- COVER, TITLE, AUTHOR
                    header(availableWidth: proxy.size.width)
                    
                    VStack(alignment: .leading, spacing: 24) {
                        
                        // --- BOOK INFORMATION
                        information
                        
                        // --- SYNOPSIS
                        if let synopsis = book.synopsis, synopsis.isEmpty == false {
                            synopsisSection(synopsis)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 24)
                    .padding(.bottom, 40)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(minHeight: proxy.size.height, alignment: .top)
            }
            
            // BACKGROUND
            // The page is the cream background edge to edge. The red only
            // comes from the header band's own background, so nothing shows
            // around the text when safe-area insets move in landscape.
            .background(Color.brandBackground.ignoresSafeArea())
        }
        
        // TITLES
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle("View Book")
        .toolbarColorScheme(.dark, for: .navigationBar)
        
        // --- TOOLBAR
        // The global appearance in AppTheme forces title text to brandPrimary,
        // so the title is drawn here instead to keep it readable on the red bar.
        .toolbar {
            
            // --- TITLE
            ToolbarItem(placement: .principal) {
                Text("View Book")
                    .font(.headline)
                    .foregroundStyle(Color.brandOnSurface)
            }
        }
        
        // HIDE THE TAB BAR ON THIS PAGE
        .toolbar(.hidden, for: .tabBar)
    }
    
    /**
     HEADER
     Red band holding the cover, the title and the author.
     */
    private func header(availableWidth: CGFloat) -> some View {
        
        // DYNAMIC TYPE
        // The cover grows with the text size but never wider than the screen
        // minus the horizontal padding, so it cannot push the layout sideways.
        //DYNAMIC TYPING
        let coverW = max(min(coverWidth, availableWidth - 48), 80)
        
        return VStack(spacing: 16) {
            
            // --- BOOK COVER
            BookCoverView(
                urlString: book.coverImage,
                width: coverW,
                height: coverW * 260 / 180,
                cornerRadius: 8,
                fillsFrame: false
            )
            
            // --- TITLE AND AUTHOR
            VStack(spacing: 6) {
                
                Text(book.title)
                    .font(.title2.bold())
                    .foregroundStyle(Color.brandOnSurface)
                    .multilineTextAlignment(.center)
                
                if let authors = book.authors, authors.isEmpty == false {
                    Text("By \(authors.joined(separator: ", "))")
                        .font(.subheadline)
                        .foregroundStyle(Color.brandOnSurface.opacity(0.85))
                }
                
                // --- ADD TO WISHLIST BUTTON
                Button {
                    book.wantToBuy.toggle()
                } label: {
                    
                    HStack(spacing: 6) {
                        
                        Image(systemName: book.wantToBuy ? "star.fill" : "star")
                        
                        Text(book.wantToBuy ? "In Wishlist" : "Add to Wishlist")
                            .fontWeight(.semibold)
                    }
                }
                .buttonBorderShape(.capsule)
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .foregroundStyle(Color.brandOnSurface)
                .tint(Color.accentColor)
                .padding(.top, 8)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .padding(.bottom, 32)
        .background(
            Color.brandSurface
                // Landscape puts safe-area insets on the sides, so the band
                // has to ignore those too or white gaps show at each edge.
                .ignoresSafeArea(edges: [.top, .horizontal])
        )
    }
    
    /**
     INFORMATION
     Section listing the publish date, genres and page count.
     */
    private var information: some View {
        
        VStack(alignment: .leading, spacing: 12) {
            
            Text("Information")
                .font(.title2.bold())
                .foregroundStyle(Color.brandPrimary)
            
            ForEach(infoFields) { field in
                infoRow(field)
            }
        }
    }
    
    /**
     ONE INFORMATION ROW
     At accessibility text sizes the value moves below the label instead of
     sharing a line with it, so neither gets squeezed or truncated.
     */
    //DYNAMIC TYPING
    private func infoRow(_ field: InfoField) -> some View {
        
        VStack(alignment: .leading, spacing: 6) {
            
            // DYNAMIC TYPE: if current size fits within accessibility range
            if dynamicTypeSize.isAccessibilitySize {
                
                HStack(spacing: 12) {
                    
                    Image(systemName: field.icon)
                        .font(.subheadline)
                        .foregroundStyle(Color.brandPrimary)
                        .frame(width: infoIconWidth)
                    
                    Text(field.label)
                        .font(.subheadline.bold())
                        .foregroundStyle(Color.brandPrimary)
                }
                
                Text(field.value)
                    .font(.subheadline)
                    .foregroundStyle(Color.brandPrimary)
                
            } else {
                
                HStack(spacing: 12) {
                    
                    Image(systemName: field.icon)
                        .font(.subheadline)
                        .foregroundStyle(Color.brandPrimary)
                        .frame(width: infoIconWidth)
                    
                    Text(field.label)
                        .font(.subheadline.bold())
                        .foregroundStyle(Color.brandPrimary)
                    
                    Spacer(minLength: 12)
                    
                    Text(field.value)
                        .font(.subheadline)
                        .foregroundStyle(Color.brandPrimary)
                        .multilineTextAlignment(.trailing)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 6)
    }
    
    /**
     SYNOPSIS
     Section showing the book's synopsis.
     */
    private func synopsisSection(_ synopsis: String) -> some View {
        
        VStack(alignment: .leading, spacing: 8) {
            
            Text("Synopsis")
                .font(.title2.bold())
                .foregroundStyle(Color.brandPrimary)
            
            Text(synopsis)
                .font(.subheadline)
                .foregroundStyle(.primary)
        }
    }
    
    /**
     INFORMATION ROWS
     Missing values show a dash.
     */
    private var infoFields: [InfoField] {
        
        let genres: String = {
            guard let genres = book.genres, genres.isEmpty == false else { return "-" }
            return genres.joined(separator: ", ")
        }()
        
        return [
            InfoField(icon: "calendar", label: "Publish Date", value: book.publishDate ?? "-"),
            InfoField(icon: "theatermasks.fill", label: "Genres", value: genres),
            InfoField(icon: "book.pages", label: "Pages", value: book.pageCount.map(String.init) ?? "-")
        ]
    }
    
    /**
     TOGGLE WANT TO BUY
     Toggles whether the book is on the wishlist.
     */
    private func toggleWantToBuy() {
        book.wantToBuy.toggle()
    }
}
