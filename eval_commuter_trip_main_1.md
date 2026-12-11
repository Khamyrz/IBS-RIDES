# Evaluation — Attempt 1

## Overall Verdict: NEEDS REVISION

## Overall Assessment
The active-trip UI has a coherent, restrained map-first direction and the expanded trip card includes nearly all of the requested content. However, the restored active-trip state hides the entire sheet, leaving only a grabber; the reference’s defining bottom-sheet summary and its key trip information are therefore absent until the rider takes another action. This is a material mismatch in the primary screen composition, not a reason to abandon the visual direction.

Evaluation was based on the Flutter source and the requested widget test. I attempted the available widget inspector, but no Flutter app was connected for live viewport screenshots.

## Scores
| Criterion | Score | Status | Weight | Notes |
|-----------|-------|--------|--------|-------|
| Design Quality | 1/3 | FAIL | HIGH | The card itself is visually coherent, but it is hidden in the restored active-trip state. The map-only screen plus grabber does not deliver the brief’s map-and-bottom-sheet composition. |
| Originality | 2/3 | PASS | HIGH | The custom route/map stage, active marker behavior, and purpose-built trip card show deliberate product-specific decisions, though the visual language is familiar ride-tracking UI. |
| Craft | 2/3 | PASS | MEDIUM | The source shows a consistent type hierarchy, rounded surfaces, restrained accent treatment, ellipsized dynamic labels, and responsive map/sheet layout. The targeted widget test passes. |
| Functionality | 1/3 | PASS | MEDIUM | The card exposes contact, timeline, share, and safety actions when expanded, but those essentials are not discoverable from the restored state without opening the sheet. No recenter control is rendered during an active ride. |

## What's Working Well
- The map remains the main canvas, with active-trip route polylines, pickup/dropoff markers, and live-location markers preserved.
- The top pill derives its copy from trip status and ETA; it can show an arrival state or “Almost there” rather than hardcoding one reference state.
- The expanded card uses actual ride details for rider name, vehicle, pickup, destination, and ETA. It includes a completed/current trip timeline, contact controls, share-status, and safety actions.
- The requested widget test passes. It verifies restoration to the route, sheet expansion/collapse, trip details, sharing, and safety flow. `main.dart` integrates the dashboard for the commuter role.

## Issues Found
### Issue 1: Restored trip hides the requested bottom sheet
- **What**: When `_bookingPanelOpen` is false, the sheet starts at `_kSheetHidden`; the map stage then renders only `_MobileSheetGrabber`. The “Almost there” card, ETA, rider identity, timeline, and actions are all absent.
- **Where**: `frontend/lib/Commuter/dashboard.dart`, the `DraggableScrollableSheet` initial size around line 1816 and the hidden-sheet grabber around lines 1840–1855.
- **Why it matters**: The bottom sheet is a central element of the reference and the requested primary composition. A rider returning to an ongoing trip sees none of its core progress information until they discover and tap the grabber.
- **Suggested fix**: Restore active trips to a visible peek/collapsed sheet that exposes a compact “Almost there”/ETA summary and a clear affordance to expand into details. Preserve the map area and update the widget test to assert this visible default state.

### Issue 2: No map recenter control during an active trip
- **What**: The floating map controls, including “Center on my location,” are gated on `activeRide == null`; they disappear during the trip.
- **Where**: `frontend/lib/Commuter/dashboard.dart`, floating right-side buttons around lines 1725–1745.
- **Why it matters**: The user can lose the route/current-location framing while panning the map, and the brief calls for compact map controls on the tracking screen.
- **Suggested fix**: Keep a compact recenter control available for active rides, positioned clear of the top status pill and bottom sheet. Omit the rider-list control if it is not relevant during an active ride.

## Priority Fixes for Next Attempt
1. Make the active-trip sheet visibly peek by default and expose headline/ETA without requiring an extra tap.
2. Keep a recenter-map action available during an active trip.
3. Update the restoration widget test to verify the visible peek state while preserving expand/collapse, share, and safety coverage.

## Should the next attempt REFINE or PIVOT?
**REFINE.** The active-trip card and map direction are sound; the main issue is the default sheet state and one missing tracking control. Keep the existing visual language and adjust the initial composition rather than replacing the design.

## Validation and inspection
- Targeted test: `flutter test test/widget_test.dart --plain-name "restored Commuter active trip returns to the route with a collapsed action sheet"` — passed (`1` test).
- Live screenshot/device inspection: unavailable; the connected Dart DTD reported no active app connection.
- Second attempt warranted: **Yes**.
