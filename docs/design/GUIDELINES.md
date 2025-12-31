# Design Guidelines: Branch Management System

## 1. Core Philosophy
**"The cockpit, not the brochure."**
This application is a professional tool for high-level managers. It prioritizes information density and operational speed over whitespace and simplified touch targets.

## 2. Platform constraints
*   **Target Device:** Desktop / Laptop (Mouse & Keyboard).
*   **Resolution:** Optimized for 1920x1080 and above.
*   **Responsiveness:** Fluid scaling for desktop sizes. **No mobile/tablet specific layouts.**

## 3. Visual Language ("Modern Power Tool")
*   **Theme:** Light Mode (Clean, professional, high contrast).
*   **Style:** Clean, flat base with subtle "Glassmorphism" for floating panels/modals.
*   **Typography:**
    *   **Font:** Inter or Roboto (System UI stack).
    *   **Size:** Base 13px/14px (smaller than consumer standard 16px).
    *   **Headings:** Functional, not decorative.

## 4. Component Standards
### Data Tables (The Core)
*   **Density:** Compact rows (32px - 40px height).
*   **Interactivity:**
    *   Sticky Headers.
    *   Resizable Columns.
    *   Right-click context menus (View Details, Simulate Move).
    *   Inline Editing where applicable.

### Navigation
*   **Sidebar:** Collapsible high-density tree view for the Organization Hierarchy.
*   **Tabs:** Used extensively to context-switch without losing state.

### Input/Controls
*   **Density:** Inputs should be compact. Labels can be inline or floating to save vertical space.
*   **Keyboard Support:** Hotkeys for common actions (Ctrl+S to save simulation, Esc to clear selection).

## 5. "Power User" Features
*   **Multi-Selection:** Shift+Click / Cmd+Click for bulk operations.
*   **Split Views:** Ability to see "Source" and "Target" side-by-side during simulations.
*   **Audit Logic:** Hovering over a metric changed by simulation shows the "Before/After" delta immediately.
