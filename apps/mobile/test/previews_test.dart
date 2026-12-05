import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:enznrinn/preview/app_previews.dart' as previews;

/// Every preview must build and lay out without throwing, at the size the
/// previewer gives it. This is the check the widget previewer itself cannot
/// give us in CI: the previewer renders lazily, so a broken preview only shows
/// up when someone scrolls to it.
void main() {
  final cases = <String, Widget Function()>{
    'dashboard liquid light': previews.previewDashboardLiquidLight,
    'dashboard liquid dark': previews.previewDashboardLiquidDark,
    'dashboard modern dark': previews.previewDashboardModernDark,
    'dashboard regular light': previews.previewDashboardRegularLight,
    'dashboard kharin': previews.previewDashboardKharin,
    'dashboard error': previews.previewDashboardError,
    'dashboard no blur': previews.previewDashboardNoBlur,
    'wishlist light': previews.previewWishlistLight,
    'wishlist dark': previews.previewWishlistDark,
    'diary light': previews.previewDiaryLight,
    'diary dark': previews.previewDiaryDark,
    'cycle light': previews.previewCycleLight,
    'cycle dark': previews.previewCycleDark,
    'settings light': previews.previewSettingsLight,
    'settings dark': previews.previewSettingsDark,
    'history light': previews.previewHistoryLight,
    'history dark': previews.previewHistoryDark,
    'target light': previews.previewTargetLight,
    'target dark': previews.previewTargetDark,
    'gallery light': previews.previewGlassGalleryLight,
    'gallery dark': previews.previewGlassGalleryDark,
    'gallery kharin': previews.previewGlassGalleryKharin,
  };

  for (final entry in cases.entries) {
    testWidgets('preview renders: ${entry.key}', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(entry.value());
      // Fixed pumps, not pumpAndSettle: the skeleton shimmer and the refresh
      // bar are intentionally endless animations, so "settled" never arrives.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      await tester.pump(const Duration(milliseconds: 60));

      expect(
        tester.takeException(),
        isNull,
        reason: '${entry.key} threw during build or layout',
      );
      // Something actually painted, rather than an empty frame.
      expect(find.byType(BackdropGroup), findsWidgets);
    });
  }
}
