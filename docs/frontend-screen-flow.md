# Combinezone - Frontend Screen Flow & Color System

## Color System

```swift
// Colors.swift

enum AppColors {

    // Pinterest Primary Red

    static let primaryRed = Color(hex: "#E60023")      // Pinterest Red

    static let primaryRedRGB = (230, 0, 35)

    

    // Pinterest 2025 Trend Colors

    static let cherryRed = Color(hex: "#C41E3A")       // Cherry Red

    static let butterYellow = Color(hex: "#F4D03F")    // Butter Yellow

    static let auraIndigo = Color(hex: "#4B0082")      // Aura Indigo

    static let dillGreen = Color(hex: "#7CB342")       // Dill Green

    static let alpineOat = Color(hex: "#E8DCC8")       // Alpine Oat

    

    // UI System Colors

    static let background = Color(hex: "#FFFFFF")      // White

    static let backgroundSecondary = Color(hex: "#F7F7F7") // Light Gray

    static let textPrimary = Color(hex: "#211922")     // Almost Black

    static let textSecondary = Color(hex: "#5F5F5F")   // Medium Gray

    static let border = Color(hex: "#EFEFEF")          // Light Border

    

    // Status Colors

    static let success = Color(hex: "#7CB342")         // Dill Green

    static let error = Color(hex: "#E60023")           // Pinterest Red

    static let warning = Color(hex: "#F4D03F")         // Butter Yellow

    static let info = Color(hex: "#4B0082")            // Aura Indigo

}
```

## Screen Architecture (10 Core Screens)

### 1. Onboarding Flow (3 Screens)

#### 1.1 Splash Screen

```
┌─────────────────────────────────────┐
│                                     │
│          [Combinezone Logo]         │
│                                     │
│     "Find Any Product From          │
│      A Single Photo"                │
│                                     │
│          [Loading spinner]          │
│                                     │
└─────────────────────────────────────┘
```

**Colors:** alpineOat background, primaryRed logo  
**Duration:** 1.5 seconds  
**Flow:** DeviceCheck → Main Screen or Welcome

#### 1.2 Welcome Screen (First Launch)

```
┌─────────────────────────────────────┐
│  [Skip]                             │
│                                     │
│   [Hero Image: Clothing search]    │
│                                     │
│   "Snap. Search. Shop."             │
│                                     │
│   "See someone's sneakers?          │
│    Find them in seconds."           │
│                                     │
│         ○ ● ○                       │ (3 slides)
│                                     │
│   [Get Started - Full Width]        │
│                                     │
└─────────────────────────────────────┘
```

**Colors:**
- Background: background
- CTA Button: primaryRed
- Text: textPrimary
- Pagination dots: cherryRed (active), border (inactive)

**Workflow:**
1. User reads 3 slides (swipe)
2. "Get Started" → Camera Screen
3. "Skip" → Camera Screen

#### 1.3 Permissions Screen

```
┌─────────────────────────────────────┐
│         [Close X]                   │
│                                     │
│    [Camera Icon - Large]            │
│                                     │
│  "Camera Access Required"           │
│                                     │
│  "We need camera access to          │
│   identify products from photos"    │
│                                     │
│                                     │
│  [Allow Camera Access]              │
│  [Not Now]                          │
│                                     │
└─────────────────────────────────────┘
```

**Colors:**
- Icon: auraIndigo
- Allow button: primaryRed
- Not Now: textSecondary

**Workflow:**
1. "Allow" → System permission dialog → Camera Screen
2. "Not Now" → Home Screen (camera disabled)

### 2. Main App Flow (7 Screens)

#### 2.1 Camera Screen (Main Screen)

```
┌─────────────────────────────────────┐
│ [Flash]  [Combinezone]      [Menu]  │
│                                     │
│                                     │
│         [Camera Viewfinder]         │
│                                     │
│                                     │
│                                     │
│                                     │
│                                     │
│ [Gallery]    [Capture]   [Credits:8]│
│                                     │
└─────────────────────────────────────┘
```

**Colors:**
- Capture button: primaryRed (circular, 72x72)
- Credits badge: auraIndigo background, background text
- Top bar: Gradient overlay (black to transparent)

**Workflow:**
1. Camera opens
2. User taps "Capture" → Confirm Screen
3. "Gallery" → Gallery picker → Confirm Screen
4. "Menu" → Profile Screen

**Best Practice:**
- Capture button minimum 44px tap target
- Single-column layout
- Bottom 1/3 interactive elements

#### 2.2 Confirm & Edit Screen

```
┌─────────────────────────────────────┐
│ [< Back]           [Search 1 credit]│
│                                     │
│   ┌─────────────────────────────┐   │
│   │                             │   │
│   │   [Cropped Image Preview]   │   │
│   │   with bounding box         │   │
│   │                             │   │
│   └─────────────────────────────┘   │
│                                     │
│  Category: [Sneaker ▾]              │
│                                     │
│  Refine crop (optional):            │
│  [────────────●──────────]          │
│   Zoom: 1.5x                        │
│                                     │
│  [Search Similar Products]          │
│                                     │
└─────────────────────────────────────┘
```

**Colors:**
- Search button: primaryRed (full-width, 48px height)
- Category dropdown: border, textPrimary
- Slider: dillGreen track, primaryRed thumb

**Workflow:**
1. User can adjust crop (pinch-to-zoom)
2. Can change category (dropdown)
3. "Search Similar Products" → Loading → Results Screen
4. "< Back" → Camera Screen

**Validation:**
- If credits < 1 → Credits Screen modal

#### 2.3 Loading Screen (Overlay)

```
┌─────────────────────────────────────┐
│                                     │
│          [Animated Spinner]         │
│                                     │
│       "Searching products..."       │
│                                     │
│       "Checking 1000+ sources"      │
│                                     │
│          [Progress: 47%]            │
│                                     │
└─────────────────────────────────────┘
```

**Colors:**
- Overlay: textPrimary 0.6 opacity
- Spinner: primaryRed
- Progress bar: butterYellow

**Workflow:**
1. API call in progress (1-3 seconds)
2. Success → Results Screen
3. Error → Error Sheet

**Best Practice:** Show progress indicator

#### 2.4 Results Screen

```
┌─────────────────────────────────────┐
│ [< Back]   20 Results    [Filter ⚙]│
│                                     │
│ [Your Search]                       │
│  ┌─────┐                            │
│  │ img │  Original image            │
│  └─────┘                            │
│ ─────────────────────────────────── │
│                                     │
│ Sort by: [Similarity ▾] [Price ▾]   │
│                                     │
│ ┌─────────┐  ┌─────────┐            │
│ │         │  │         │            │
│ │  [img]  │  │  [img]  │            │ (Grid 2 columns)
│ │         │  │         │            │
│ │ $89.99  │  │ $124.50 │            │
│ │ Amazon  │  │ Trendyol│            │
│ │ 92% ★   │  │ 88% ★   │            │
│ └─────────┘  └─────────┘            │
│                                     │
│ [Load More Results]                 │
│                                     │
│ [Search Again] [Save Search]        │
│                                     │
└─────────────────────────────────────┘
```

**Colors:**
- Product cards: background, shadow border
- Price: cherryRed (bold)
- Similarity badge: dillGreen background
- Sort dropdowns: textSecondary
- "Search Again": primaryRed
- "Save Search": auraIndigo outline

**Workflow:**
1. User taps product card → Product Detail Sheet
2. "Filter" → Filter Sheet (price, source, similarity)
3. "Save Search" → Save to History
4. "Search Again" → Camera Screen
5. "< Back" → Camera Screen

**Best Practice:**
- Grid layout (2 column)
- Sticky header
- Infinite scroll or pagination

#### 2.5 Product Detail Sheet (Bottom Sheet)

```
┌─────────────────────────────────────┐
│            [Drag Handle]            │
│                                     │
│   ┌─────────────────────────────┐   │
│   │                             │   │
│   │   [Product Image Large]     │   │
│   │   Swipeable gallery         │   │
│   └─────────────────────────────┘   │
│                                     │
│  Nike Air Max 270                   │
│  $124.99 • Amazon                   │
│  ★★★★☆ 4.3 (234 reviews)           │
│                                     │
│  Similarity: 92%                    │
│  [─────────────────●───]            │
│                                     │
│  [Open in Browser]                  │
│  [Share Link]                       │
│                                     │
└─────────────────────────────────────┘
```

**Colors:**
- Sheet background: background
- "Open in Browser": primaryRed (full-width)
- "Share": textSecondary outline
- Similarity bar: dillGreen filled, border unfilled

**Workflow:**
1. "Open in Browser" → SFSafariViewController (Amazon/Trendyol)
2. "Share" → iOS Share Sheet
3. Swipe down → Results Screen

#### 2.6 History Screen

```
┌─────────────────────────────────────┐
│ [< Profile]        History          │
│                                     │
│  [Search Bar] 🔍                    │
│                                     │
│  Today ────────────────────────     │
│                                     │
│  ┌─────┬──────────────────────┐    │
│  │ img │ Sneaker search       │    │
│  │     │ 20 results • 2:34 PM │    │
│  └─────┴──────────────────────┘    │
│                                     │
│  Yesterday ────────────────────     │
│                                     │
│  ┌─────┬──────────────────────┐    │
│  │ img │ Hoodie search        │    │
│  │     │ 15 results • Nov 6   │    │
│  └─────┴──────────────────────┘    │
│                                     │
│  [Clear All History]                │
│                                     │
└─────────────────────────────────────┘
```

**Colors:**
- Section headers: textSecondary (uppercase, 12pt)
- History cards: backgroundSecondary
- Clear button: error text

**Workflow:**
1. Tap history item → Results Screen (cached)
2. Search bar → Filter history
3. "Clear All" → Confirmation alert

#### 2.7 Profile/Menu Screen

```
┌─────────────────────────────────────┐
│          [X Close]                  │
│                                     │
│   [Profile Avatar or Guest Icon]    │
│   Guest User                        │
│   guest@combinezone.app             │
│                                     │
│ ──────────────────────────────────  │
│                                     │
│  Credits: 8 remaining               │
│  [Buy More Credits →]               │
│                                     │
│ ──────────────────────────────────  │
│                                     │
│  📜 Search History                  │
│  ⚙️  Settings                       │
│  ℹ️  Help & Support                 │
│  ⭐ Rate Us                         │
│  🔐 Sign In with Apple              │
│                                     │
│ ──────────────────────────────────  │
│                                     │
│  Privacy Policy  •  Terms           │
│  Version 1.0.0                      │
│                                     │
└─────────────────────────────────────┘
```

**Colors:**
- Credits badge: butterYellow background
- "Buy More": primaryRed
- Menu items: textPrimary, textSecondary subtitle
- "Sign In with Apple": Apple black button

**Workflow:**
1. "Buy More Credits" → Credits Screen
2. "Search History" → History Screen
3. "Settings" → Settings Screen
4. "Sign In with Apple" → Apple Auth → Merge account

### 3. Support Screens (3 Screens)

#### 3.1 Credits/Pricing Screen

```
┌─────────────────────────────────────┐
│ [< Back]      Buy Credits           │
│                                     │
│  Current Balance: 8 credits         │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │  10 Credits                     │ │
│ │  $0.99                          │ │
│ │  [Buy Now]                      │ │
│ └─────────────────────────────────┘ │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │  50 Credits        POPULAR      │ │
│ │  $3.99 (20% off)                │ │
│ │  [Buy Now]                      │ │
│ └─────────────────────────────────┘ │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │  100 Credits       BEST VALUE    │ │
│ │  $6.99 (30% off)                │ │
│ │  [Buy Now]                      │ │
│ └─────────────────────────────────┘ │
│                                     │
│  • 1 credit = 1 product search     │
│  • No expiration                    │
│  • Secure payment via Apple        │
│                                     │
│  [Restore Purchases]                │
│                                     │
└─────────────────────────────────────┘
```

**Colors:**
- Popular badge: butterYellow background, textPrimary
- Best Value: dillGreen background
- Buy buttons: primaryRed
- Cards: backgroundSecondary with border

**Workflow:**
1. "Buy Now" → Apple StoreKit IAP
2. Purchase success → Backend /update-credits
3. Success alert → Profile Screen
4. "Restore Purchases" → StoreKit restore

**Best Practice:** Progress indicator during purchase

#### 3.2 Settings Screen

```
┌─────────────────────────────────────┐
│ [< Back]        Settings            │
│                                     │
│  GENERAL                            │
│  Language              [English ▾]  │
│  Theme                 [System ▾]   │
│                                     │
│  SEARCH                             │
│  Default Category      [Sneaker ▾]  │
│  Auto-save searches    [Toggle ON]  │
│                                     │
│  NOTIFICATIONS                      │
│  Search complete       [Toggle OFF] │
│  Price drops           [Toggle OFF] │
│                                     │
│  PRIVACY                            │
│  Clear search history               │
│  Delete account                     │
│                                     │
└─────────────────────────────────────┘
```

**Colors:**
- Section headers: textSecondary
- Toggles: dillGreen (on), border (off)
- Destructive actions: error

#### 3.3 Error/Empty States

```
┌─────────────────────────────────────┐
│                                     │
│          [Sad Icon]                 │
│                                     │
│       "No Results Found"            │
│                                     │
│   "Try adjusting your search or     │
│    taking a clearer photo"          │
│                                     │
│   [Search Again]                    │
│                                     │
└─────────────────────────────────────┘
```

**Colors:**
- Icon: textSecondary
- Text: textPrimary, textSecondary
- Button: primaryRed

## Complete User Flow Diagram

```
┌─────────────────┐
│  Splash Screen  │
│   (1.5s load)   │
└────────┬────────┘
         │
         ├─ New User ──────────────────┐
         │                             │
         │                             ▼
         │                  ┌──────────────────┐
         │                  │ Welcome Screen   │
         │                  │  (3 slides)      │
         │                  └────────┬─────────┘
         │                           │
         │                           ▼
         │                  ┌──────────────────┐
         │                  │ Permissions       │
         │                  └────────┬─────────┘
         │                           │
         ├─ Returning User ───────────┤
         │                           │
         ▼                           ▼
┌──────────────────────────────────────────┐
│         Camera Screen (Main)             │
│  [Gallery] [Capture] [Menu]              │
└─┬────────────────────────────────────┬───┘
  │                                    │
  │ Capture                           Menu
  │                                    │
  ▼                                    ▼
┌──────────────────┐          ┌──────────────────┐
│ Confirm & Edit   │          │  Profile Screen  │
│ Screen           │          │                  │
└────────┬─────────┘          └─┬────────┬───────┘
         │                      │        │
         │ Search               │        │
         │ (1-3s)              History  Credits
         │                      │        │
         ▼                      ▼        ▼
┌──────────────────┐    ┌────────┐  ┌────────┐
│ Loading Screen   │    │History │  │Credits │
└────────┬─────────┘    │Screen  │  │Screen  │
         │              └────────┘  └────┬───┘
         │                                │
         │                              IAP
         │                                │
         ▼                                │
┌──────────────────┐                     │
│ Results Screen   │◄────────────────────┘
│  (20 products)   │
└────────┬─────────┘
         │
         │ Tap product
         │
         ▼
┌──────────────────┐
│ Product Detail   │
│ Bottom Sheet     │
└────────┬─────────┘
         │
         │ Open Browser
         │
         ▼
┌──────────────────┐
│ Safari           │
│ (Amazon/Trendyol)│
└──────────────────┘
```

## Screen Transition Animations

```swift
// NavigationTransitions.swift

enum Transition {

    case camera        // Modal from bottom (default)

    case results       // Push from right

    case detail        // Sheet from bottom (drag dismiss)

    case profile       // Slide from left

    

    var animation: Animation {

        switch self {

        case .camera:

            return .spring(response: 0.3, dampingFraction: 0.8)

        case .results:

            return .easeInOut(duration: 0.25)

        case .detail:

            return .interactiveSpring()

        case .profile:

            return .easeOut(duration: 0.2)

        }

    }

}
```

## Component Library (Reusable)

### Button Styles

```swift
// Primary CTA (Full-width)
Button("Search Similar Products") {}
    .buttonStyle(PrimaryButtonStyle())
    .frame(maxWidth: .infinity, minHeight: 48)

// Secondary (Outline)
Button("Save Search") {}
    .buttonStyle(SecondaryButtonStyle())

// Destructive
Button("Delete Account") {}
    .buttonStyle(DestructiveButtonStyle())
```

### Card Components

```swift
// Product Card
ProductCard(
    imageURL: result.image_url,
    price: "$89.99",
    source: "Amazon",
    similarity: 0.92
)

// History Card
HistoryCard(
    imageURL: job.image_url,
    title: "Sneaker search",
    resultCount: 20,
    timestamp: "2:34 PM"
)
```

## Accessibility (A11y)

```swift
// VoiceOver support
Text("Search")
    .accessibilityLabel("Search for similar products")
    .accessibilityHint("Initiates product search")

// Dynamic Type support
Text(product.price)
    .font(.system(size: 16, weight: .bold))
    .dynamicTypeSize(.large)

// Color contrast (WCAG AA)
// Primary Red (#E60023) on White = 6.12:1 ✅
// Text Primary (#211922) on White = 15.94:1 ✅
```

## Summary: 10 Screens

| # | Screen | Purpose | Entry Point |
|---|--------|---------|-------------|
| 1 | Splash | Loading + DeviceCheck | App launch |
| 2 | Welcome | Onboarding (first time) | After splash (new user) |
| 3 | Permissions | Camera access | After welcome |
| 4 | Camera | Main screen, capture photo | Default |
| 5 | Confirm & Edit | Crop, category select | After capture |
| 6 | Loading | Search progress | During API call |
| 7 | Results | Product grid | After search |
| 8 | Product Detail | Individual product info | Tap result card |
| 9 | History | Past searches | Profile → History |
| 10 | Profile/Menu | Settings, credits, auth | Camera → Menu |

**Bonus Screens (Modals/Sheets):**
- Credits/Pricing (Modal)
- Settings (Push)
- Error States (Alert/Sheet)
- Filter Sheet (Bottom sheet)

These 10 screens complete a minimal but functional MVP. The Pinterest color palette provides a modern, visually-focused shopping experience.

