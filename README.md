# WARSHIP FITNESS v1
Static web app; no build step or dependencies.
1. Extract ZIP. In GitHub create a new repository named warship-fitness (private is fine).
2. Choose uploading an existing file, upload all extracted files at repository root, commit.
3. In Vercel choose Add New > Project, import repository, choose Other framework, leave build command and output directory defaults, deploy.
4. Open the generated HTTPS URL on your phone. iPhone Safari: Share > Add to Home Screen. Android Chrome: menu > Add to Home screen or Install app.
Data is stored locally per browser/origin. Clearing site data removes it. No accounts or cloud sync. Barcode camera detection requires native BarcodeDetector support, HTTPS and camera permission; manual barcode lookup uses Open Food Facts and requires internet. Manual nutrition entry works offline. Verify nutrition labels. Training plans are basic rule-based suggestions, not individualized coaching; goals are manually updated and do not automatically change the plan. The app contains 29 exercises. Weight is in pounds. No live camera or physical phone testing was performed. JavaScript syntax and simulated DOM logic smoke tests were run.

V3: 233 built-in movements, multi-category library with filters, restored Progress, per-exercise last-session and separate max amount/load, global stopwatch with laps. Existing warship-v1 local storage retained. Difficulty labels are heuristic; physical browser testing remains outstanding.

## V4
Serving-first barcode nutrition, live portion scaling, and immediate library filter events. If serving size is unavailable, defaults to 100 g or mL when indicated. No conversion between mass and volume without product-specific information. Existing local storage key retained.

## V5
History date browser, inline session logging, and removal of custom exercise creation controls. Existing custom exercises remain available.

## V6
Local-only release. Adds preferences, suggested progression, session timer, 90-second rest countdown, swaps, schematic recovery map, raw benchmark list, frequently logged foods and weight conversion. Existing weights remain stored in pounds. Accounts, friends, leaderboards and cloud sync are not implemented; require a configured secure backend. Test with `node test.cjs` (mock DOM smoke test, not a real browser).

## V11 dynamic fatigue
Each logged set adds fatigue points based on effort or RIR, reps or hold duration, and primary/secondary involvement. Points decay with a 24-hour half-life. Display is capped at 100; underlying load is not capped. Ready <20, recovering 20-64, fatigued >=65. Generator excludes recovering/fatigued muscles. Soreness and manual overrides remain supported. New logs store timestamps; older logs use calendar-day estimates. Rest-day input does not erase actual recorded training. This is a heuristic, not a validated recovery measurement. Community setup remains unchanged; preserve your existing community-config.js if configured.

V12: expanded exercise library and categories. Existing nine-group recovery model retained. Combined equipment is selected as a single equipment option.

V15: Session objectives, ordered phases, 18 conditioning templates. Interval logging uses existing single-set fields; no automatic interval timer.
