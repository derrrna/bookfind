//
//  CardStyles.swift
//  BookFind
//
//  Created by Danna Pabayo on 29/10/2026.
//

import SwiftUI

/**
 One drop shadow for lifted cards, so changing a value here changes every card that uses it.
 */
enum CardShadow {
    
    static let opacity: Double = 0.12
    
    // BLUR: small so the edge stays fairly sharp
    static let radius: CGFloat = 2
    
    // OFFSET: shadow sits just below the card
    static let y: CGFloat = 2
}

/**
 CARD SHADOW MODIFIER
 Applies the CardShadow values in light mode only (dark mode cards use an elevated colour instead).
 */
struct CardShadowModifier: ViewModifier {
    
    @Environment(\.colorScheme) private var colorScheme
    
    func body(content: Content) -> some View {
        content
            .shadow(
                color: .black.opacity(colorScheme == .dark ? 0 : CardShadow.opacity),
                radius: CardShadow.radius,
                y: CardShadow.y
            )
    }
}

extension View {
    
    /**
     CARD SHADOW
     Applies the CardShadowModifier.
     */
    func cardShadow() -> some View {
        modifier(CardShadowModifier())
    }
}

/**
 OUTLINED CARD
 Bordered card with no shadow. Light: cream fill, accent border. Dark: elevated fill, brand primary border.
 Used by the shelf's Shared Conflict and BookView's Reason for Recommendation.
 */
struct OutlinedCard: ViewModifier {
    
    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.outlinedCardBackground)
                    .overlay {
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(Color.outlinedCardBorder, lineWidth: 1)
                    }
            }
    }
}

extension View {
    
    /**
     OUTLINED CARD
     Applies the OutlinedCard style.
     */
    func outlinedCard() -> some View {
        modifier(OutlinedCard())
    }
}

/**
 CARD BACKGROUND VIEW
 The rounded card shape itself: card colour with the lifted shadow (light mode only).
 Corners follow the row's shape, never tighter than 12.
 Used by CardRowStyle and the BookshelfView empty-state cards.
 */
struct CardBackgroundView: View {
    
    var body: some View {
        ConcentricRectangle(corners: .concentric(minimum: 12), isUniform: true)
            .fill(Color.cardBackground)
            .cardShadow()
    }
}

/**
 CARD LIST LAYOUT
 List-level layout for lists whose rows are cards (WishlistView, BookshopListView, BookshelfView).
 No section separators, a gap above the first section and between rows, and no list background,
 so the screen's own background shows. Each section still sets its own listSectionMargins.
 */
struct CardListLayout: ViewModifier {
    
    func body(content: Content) -> some View {
        content
            .listSectionSeparator(.hidden)
            .contentMargins(.top, ListLayout.topSpacing, for: .scrollContent)
            .listRowSpacing(ListLayout.rowSpacing)
            .scrollContentBackground(.hidden)
    }
}

extension View {
    
    /**
     CARD LIST LAYOUT
     Applies the CardListLayout to a List.
     */
    func cardListLayout() -> some View {
        modifier(CardListLayout())
    }
}

/**
 CARD ROW STYLE
 A list row drawn as its own rounded card. Light: white with the shared lifted shadow. Dark: elevated colour, no shadow.
 Used by the BookshelfView books and recommendations, the Wishlist and the Bookshops list. Only styles the row, so each
 list keeps its own content inside.
 */
struct CardRowStyle: ViewModifier {
    
    func body(content: Content) -> some View {
        
        content
            // CARD: padding inside the card, since the row's own insets are small
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background { CardBackgroundView() }
            .cardRowInsets()
    }
}

extension View {
    
    /**
     CARD ROW STYLE
     Applies the CardRowStyle to a list row.
     */
    func cardRowStyle() -> some View {
        modifier(CardRowStyle())
    }
}

/**
 CARD ROW INSETS
 Where a card row sits in the list: small insets so the row doesn't clip the card's shadow,
 clear row background and no separator. Used by CardRowStyle and by rows that draw their own card
 (the shelf's Shared Conflict uses it with .outlinedCard()).
 */
struct CardRowInsets: ViewModifier {
    
    func body(content: Content) -> some View {
        content
            .listRowInsets(
                EdgeInsets(
                    top: 4,
                    leading: ListLayout.cardSideInset,
                    bottom: 10,
                    trailing: ListLayout.cardSideInset
                )
            )
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
    }
}

extension View {
    
    /**
     CARD ROW INSETS
     Applies the CardRowInsets to a list row.
     */
    func cardRowInsets() -> some View {
        modifier(CardRowInsets())
    }
    
    /**
     CARD ALIGNED INSETS
     Side insets only, so a section header or empty state lines up with the card edges
     instead of the text inside the rows.
     */
    func cardAlignedInsets() -> some View {
        listRowInsets(.horizontal, ListLayout.cardSideInset)
    }
}

/**
 CARD SECTION CAPTION
 Small right-aligned text in a section header (e.g. the Wishlist count, the Bookshops "Updated" time),
 lined up with the card edges.
 */
struct CardSectionCaption: ViewModifier {
    
    func body(content: Content) -> some View {
        content
            .font(.caption)
            .foregroundStyle(Color.brandSecondaryText)
            .frame(maxWidth: .infinity, alignment: .trailing)
            // keeps the normal capitalisation (grouped list headers default to uppercase)
            .textCase(nil)
            .cardAlignedInsets()
    }
}

extension View {
    
    /**
     CARD SECTION CAPTION
     Applies the CardSectionCaption to header text.
     */
    func cardSectionCaption() -> some View {
        modifier(CardSectionCaption())
    }
}
