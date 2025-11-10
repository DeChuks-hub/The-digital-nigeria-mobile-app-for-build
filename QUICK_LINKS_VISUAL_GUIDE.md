# 🎨 Quick Links Visual Guide

## Home Screen - Quick Actions (Before vs After)

### BEFORE (3 Cards)
```
┌──────────────────────────────────────┐
│  Quick Actions                       │
│                                      │
│  ┌────────┐  ┌────────┐  ┌────────┐│
│  │  📅   │  │  👥   │  │  🎤   ││
│  │Agenda │  │Network│  │Speaker││
│  └────────┘  └────────┘  └────────┘│
└──────────────────────────────────────┘
```

### AFTER (6 Cards - 2 Columns)
```
┌──────────────────────────────────────┐
│  Quick Actions                       │
│                                      │
│  ┌─────────────┐  ┌─────────────┐  │
│  │  📅 Agenda │  │  👥 Network │  │
│  └─────────────┘  └─────────────┘  │
│                                      │
│  ┌─────────────┐  ┌─────────────┐  │
│  │  🎤 Speakers│  │ 🔴 Live Feed│  │
│  └─────────────┘  └─────────────┘  │
│                                      │
│  ┌─────────────┐  ┌─────────────┐  │
│  │ 🗺️ Venue Map│  │ 🏢 Exhibitor│  │
│  └─────────────┘  └─────────────┘  │
└──────────────────────────────────────┘
```

---

## 1. 🔴 Live Feed Screen

### Layout
```
┌─────────────────────────────────────────┐
│ ← Live Feed              🔴 LIVE        │ App Bar (Parallax)
├─────────────────────────────────────────┤
│                                         │ Animated particles
│     Gradient Background with Parallax   │ moving downward
│                                         │
├─────────────────────────────────────────┤
│                                         │
│  ╔═══════════════════════════════════╗ │
│  ║  [Image with Parallax Offset]     ║ │ Neumorphic Card
│  ║  🏷️ Event      🔴 LIVE            ║ │
│  ╠═══════════════════════════════════╣ │
│  ║ Opening Ceremony - Live Now!      ║ │
│  ║ 👤 Digital Nigeria • Just now     ║ │
│  ║ Join us for the grand opening...  ║ │
│  ║ 👁️ 2,458 watching               ⌄ ║ │
│  ╚═══════════════════════════════════╝ │
│                                         │
│  ╔═══════════════════════════════════╗ │
│  ║  [Image]         🏷️ Spotlight    ║ │
│  ╠═══════════════════════════════════╣ │
│  ║ Speaker Spotlight: Dr. Amina      ║ │
│  ║ 👤 Events Team • 5 minutes ago    ║ │
│  ║ Leading expert on digital...      ║ │
│  ║ ❤️ 342 likes                    ⌄ ║ │
│  ╚═══════════════════════════════════╝ │
│                                         │
└─────────────────────────────────────────┘
```

### Key Animations
- ✨ Parallax scrolling (header slower than content)
- 💫 Pulsing red "LIVE" badge with glow
- 🎭 Expandable cards (tap to reveal full content)
- 🌊 Ripple effects on stat chips
- 📊 Depth blur on images when collapsed

---

## 2. 🗺️ Venue Map Screen

### Layout
```
┌─────────────────────────────────────────┐
│ ← Venue Map                             │ Parallax Header
│    Geometric Pattern Background         │ with grid overlay
│                                         │
├─────────────────────────────────────────┤
│ Select Floor                            │
│ ████████▓▓▓▓░░░░                       │ Progress Bar
│                                         │
│ ┌─────────┐┌─────────┐┌─────────┐     │ Floor Chips
│ │ Ground  ││ First   ││ Second  │     │
│ │ Floor   ││ Floor   ││ Floor   │     │
│ │Main Hall││Conf Rm  ││Exhibit  │     │
│ └─────────┘└─────────┘└─────────┘     │
│                                         │
│ ┌─────────────────────────────────┐   │
│ │    Interactive Map (400px)      │   │
│ │                                  │   │
│ │     ●  📍 Main Hall A           │   │ Location Pins
│ │        💭 [Capacity: 1000]      │   │ with ripples
│ │                                  │   │
│ │  📍              📍             │   │
│ │                                  │   │
│ └─────────────────────────────────┘   │
│                                         │
│ Venue Highlights                        │
│ ┌────────┐ ┌────────┐ ┌────────┐     │ Parallax
│ │ Main   │ │Exhibit │ │Network │     │ Carousel
│ │ Hall A │ │ Hall   │ │ Lounge │     │
│ └────────┘ └────────┘ └────────┘     │
└─────────────────────────────────────────┘
```

### Key Animations
- 🌀 Wormhole transition (blur + scale when switching floors)
- 💧 Ripple waves from selected pins
- 🎯 3D parallax on highlight carousel
- 📍 Pop-up info cards on pin tap
- ⚡ Cubic easing on floor transitions

---

## 3. 🏢 Exhibitors & Sponsors Screen

### Layout
```
┌─────────────────────────────────────────┐
│ ← Exhibitors & Sponsors                 │ Gradient Header
│    Animated Circles Background          │ with parallax
│                                         │
├─────────────────────────────────────────┤
│ ┌─────┐┌──────┐┌──────┐┌────────┐     │ Category
│ │ All ││Platin││ Gold ││ Silver │     │ Filters
│ └─────┘└──────┘└──────┘└────────┘     │
│                                         │
│ 6 Partners                              │
│                                         │
│      ╔═════════════════════╗           │
│     ╔╩═══════════════════╗═╝           │ 3D Coverflow
│    ╔╩══════════════════╗═╝             │ Carousel
│   ╔╩════════════════╗═╝                │
│  ╔╩══════════════╗═╝                   │ (cards rotate
│ ╔╩════════════╗═╝                      │  in 3D space)
│ ║   🏢 LOGO   ║                        │
│ ║  Platinum   ║                        │
│ ╠═════════════╣                        │
│ ║ Shell       ║                        │
│ ║ Nigeria     ║                        │
│ ║             ║                        │
│ ║ Leading     ║                        │
│ ║ energy...   ║                        │
│ ║             ║                        │
│ ║ 📍 Booth 101║                        │
│ ║ ████▓░ 85%  ║ ← Capacity bar        │
│ ╚═════════════╝                        │
│                                         │
└─────────────────────────────────────────┘
```

### Key Animations
- 🎡 3D perspective rotation on swipe
- 💎 Neumorphic shadows (dual-tone lighting)
- 📊 Animated progress bars
- 🔄 Cubic category transitions
- 📈 Scale + fade on inactive cards
- 🎨 Color-coded tier gradients

---

## Animation Timings

```
┌──────────────────────────────────────┐
│ Animation Type        Duration       │
├──────────────────────────────────────┤
│ Card Expand          300ms          │
│ Pulse (Live)         1500ms (loop)  │
│ Wormhole Transition  800ms          │
│ Ripple Effect        1000ms         │
│ Parallax Scroll      Realtime       │
│ 3D Carousel Swipe    600ms          │
│ Progress Bar Fill    1000ms         │
│ Category Switch      400ms          │
└──────────────────────────────────────┘
```

---

## Color Coding

### Live Feed
- 🔴 Live Events: Red (#FF0000)
- 🟢 Updates: Green (#00A651)
- 🔵 Announcements: Navy Blue (#1A1F3A)

### Venue Map
- 🟢 Halls: Primary Green (#00A651)
- 🟡 Workshops: Accent Gold (#FDB913)
- 🔵 Exhibition: Navy Blue (#1A1F3A)
- 🟢 Networking: Dark Green (#006837)

### Exhibitors
- 🟢 Platinum: Primary Green
- 🟡 Gold: Gold/Blue mix
- ⚪ Silver: Light Green
- 🟡 Exhibitors: Accent Gold

---

## Interaction Flow

### Live Feed
```
User scrolls → Parallax effect activates
User taps card → Card expands with animation
User taps again → Card collapses smoothly
```

### Venue Map
```
User taps floor chip → Wormhole transition begins
Map blurs & scales → New floor loads
Map un-blurs → New locations appear
User taps pin → Ripple waves emanate
Info card pops up → User can read details
```

### Exhibitors
```
User swipes carousel → Cards rotate in 3D
Center card scales up → Focus effect
User taps category → Filter animates
Cards transition → New sponsors load
User taps card → Contact info expands
```

---

## Performance Notes

- All animations run at 60 FPS
- Hardware acceleration enabled
- Lazy loading for off-screen items
- Optimized rebuilds with hooks
- Smooth physics-based scrolling

---

**Visual hierarchy maintained across all screens**
**Consistent brand colors throughout**
**Intuitive gesture controls**
**Accessible tap targets (min 48px)**
