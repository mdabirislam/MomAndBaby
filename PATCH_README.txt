Mom & Baby — Baby Image UI Refinement Patch

Apply this patch to the project after the Medical Artist image integration patch. Extract into the project root and allow overwrite of the listed files.

Changes:
- Home/Dashboard: replaces only the small baby trolley/child icon in the existing pregnancy hero with the current week's original foetus illustration. Its position remains the same; no other Home layout, progress, text, spacing, or card structure is intentionally changed. An icon fallback remains if an asset cannot load.
- Baby tab and Weekly Guide: replaces the two small side-by-side image cards with one large image at a time, with a simple two-option switcher (শিশুর ছবি / মায়ের গর্ভে).
- Adds fullscreen viewing with pinch-to-zoom, and preserves the original Medical Artist filenames and LMP-week mapping.
- Week 1–2 explanatory note remains visible in the image experience.

No pregnancy calculation, Hive schema/data, notification, tracking, navigation, weekly JSON content, or dependency is changed.

After applying, run:
1. dart format lib/features/baby/presentation/widgets/baby_development_images.dart lib/features/dashboard/presentation/dashboard_screen.dart
2. flutter analyze
3. flutter test

If analysis reports any issue, share the complete output before making further changes.
