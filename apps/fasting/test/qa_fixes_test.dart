// Device-QA classes of problems: alerts without permission (and a start
// toast promising one), labels squeezed for no reason, fixed-ratio cards
// that clip at large text, the main button pushed off short screens.
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:fasting_app/demo.dart';
import 'package:fasting_app/l10n/gen/app_localizations.dart';
import 'package:fasting_app/state/providers.dart';
import 'package:fasting_app/ui/edit_fast_sheet.dart';
import 'package:fasting_app/ui/plan_sheet.dart';
import 'package:fasting_app/ui/stat_grid.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

/// Notifications the user refuses. The system takes a moment to answer,
/// as when it really shows its permission dialog (an instant answer means
/// it no longer asks).
class _Refusing extends FakeNotificationService {
  _Refusing() : super(enabled: false, grantOnRequest: false);

  @override
  Future<bool> requestPermission() {
    sleep(const Duration(milliseconds: 300));
    return super.requestPermission();
  }
}

Finder _switch(String title) => find.descendant(
  of: find.ancestor(
    of: find.text(title),
    matching: find.byType(SettingsSwitchTile),
  ),
  matching: find.byType(Switch),
);

void main() {
  testWidgets('alerts: never on without notifications; refusals say why and '
      'lead to the settings', (tester) async {
    final notifications = _Refusing();
    final services = await createServices(tester, notifications: notifications);
    final container = await launchApp(tester, services);
    await tester.tap(find.text('Settings'));
    await pumpFrames(tester, 12);
    await reveal(tester, find.text('Time-to-fast reminder'));
    await tester.ensureVisible(find.text('Time-to-fast reminder'));
    await pumpFrames(tester, 2);

    // "Complete" and "time to fast" are on by default, but notifications
    // were never allowed: both show off, with the reason.
    final profile = container.read(currentProfileProvider);
    expect(profile.notifyComplete && profile.notifyStart, isTrue);
    for (final title in [
      'Fast complete alert',
      'Halfway nudge',
      'Time-to-fast reminder',
    ]) {
      expect(tester.widget<Switch>(_switch(title)).value, isFalse);
    }
    expect(
      find.text('Notifications are blocked for this app'),
      findsNWidgets(2),
    );

    // Turning one on asks; a refusal keeps it off and says why.
    await tap(tester, find.text('Halfway nudge'), 12);
    expect(notifications.permissionRequests, 1);
    expect(tester.widget<Switch>(_switch('Halfway nudge')).value, isFalse);
    expect(container.read(currentProfileProvider).notifyHalfway, isFalse);
    expect(
      find.text(
        'Fasting alerts need notifications. Allow them when your phone asks.',
      ),
      findsOneWidget,
    );

    // The phone stopped asking: where to allow them, one tap away.
    await tap(tester, find.text('Halfway nudge'), 12);
    expect(find.text('Notifications are off'), findsOneWidget);
    expect(
      find.textContaining('Settings › Apps › Window › Notifications'),
      findsOneWidget,
    );
    await tap(tester, find.text('Open settings'), 12);
    expect(notifications.settingsOpened, 1);

    // Allowed: the switch turns on, and the defaults show on again.
    notifications.grantOnRequest = true;
    await tap(tester, find.text('Halfway nudge'), 12);
    for (final title in [
      'Fast complete alert',
      'Halfway nudge',
      'Time-to-fast reminder',
    ]) {
      expect(tester.widget<Switch>(_switch(title)).value, isTrue);
    }

    // Turned off in the system settings: back in the app they show off.
    notifications.enabled = false;
    await resume(tester);
    expect(tester.widget<Switch>(_switch('Halfway nudge')).value, isFalse);
    expect(
      find.text('Notifications are blocked for this app'),
      findsNWidgets(3),
    );
    await unmount(tester);
  });

  testWidgets('starting a fast with notifications refused does not promise '
      'an alert', (tester) async {
    final notifications = _Refusing();
    final services = await createServices(tester, notifications: notifications);
    await launchApp(tester, services);
    await tap(tester, find.text('Start fasting'), 16);
    expect(notifications.permissionRequests, 1);
    expect(
      find.textContaining('Notifications are off, so no alert at'),
      findsOneWidget,
    );
    expect(find.textContaining('Goal at'), findsNothing);
    await unmount(tester);

    // Allowed: the usual promise.
    final allowed = await createServices(
      tester,
      notifications: FakeNotificationService(),
    );
    await launchApp(tester, allowed);
    await tap(tester, find.text('Start fasting'), 16);
    expect(find.textContaining('Fast started. Goal at'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('stage names use the row: "Deep fast" stays on one line', (
    tester,
  ) async {
    final services = await createServices(tester);
    await launchApp(tester, services, size: const Size(360, 740));
    final title = find.text('Deep fast');
    await reveal(tester, title);
    final style = DefaultTextStyle.of(tester.element(title)).style
        .merge(Theme.of(tester.element(title)).textTheme.titleSmall);
    expect(
      tester.getSize(title).height,
      lessThan(1.5 * style.fontSize! * (style.height ?? 1.2)),
    );
    await unmount(tester);
  });

  for (final lang in ['de', 'tr']) {
    testWidgets('$lang, 360 × 640, text × 1.3: every screen and sheet fits', (
      tester,
    ) async {
      final services = await createServices(
        tester,
        locale: lang,
        notifications: FakeNotificationService(),
      );
      await tester.runAsync(() => seedFastingDemo(services));
      await launchApp(
        tester,
        services,
        size: const Size(360, 640),
        textScale: 1.3,
      );
      final l10n = lookupAppLocalizations(Locale(lang));
      // Tab labels grow with the text only up to 110 %.
      expect(
        MediaQuery.textScalerOf(tester.element(find.text(l10n.navSettings)))
            .scale(10),
        closeTo(11, 0.01),
      );
      // The ring gives up height on a short screen.
      expect(
        tester.getSize(find.byType(ProgressRing).first).height,
        lessThanOrEqualTo(640 * 0.32),
      );
      Future<void> scrollThrough() async {
        for (var i = 0; i < 6; i++) {
          await tester.drag(pageScrollable, const Offset(0, -400));
          await pumpFrames(tester, 3);
        }
      }

      Future<void> scrollBack() async {
        await tester.drag(pageScrollable, const Offset(0, 4000));
        await pumpFrames(tester, 4);
      }

      await scrollThrough();
      await scrollBack();
      // The plan sheet's cards and the start-time sheet.
      await tap(tester, find.byTooltip(l10n.changePlan), 10);
      expect(find.byType(PlanSheet), findsOneWidget);
      await back(tester);
      await tap(tester, find.text(l10n.editStart), 10);
      expect(find.byType(EditFastSheet), findsOneWidget);
      await back(tester);
      for (final tab in [l10n.navHistory, l10n.navSettings]) {
        await tester.tap(find.text(tab));
        await pumpFrames(tester, 16);
        await scrollThrough();
      }
      await unmount(tester);
    });
  }

  testWidgets('plan taglines never break a word in two', (tester) async {
    Future<Size> layout(String text, double width) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(
              width: width,
              child: WholeWordsText(
                text,
                maxWidth: width,
                style: const TextStyle(fontSize: 14, height: 1),
              ),
            ),
          ),
        ),
      );
      return tester.getSize(find.text(text));
    }

    // One word wider than the card: it shrinks onto one line instead of
    // breaking ("Fortgeschritt/en").
    expect((await layout('Fortgeschritten', 100)).height, lessThan(14));
    // Words that fit wrap between them, at full size.
    await layout('Eine Mahlzeit am Tag', 120);
    expect(
      tester.widget<Text>(find.text('Eine Mahlzeit am Tag')).style!.fontSize,
      14,
    );
  });

  test('Turkish: the start tile fits ("Başladı"), alerts read naturally', () {
    final tr = lookupAppLocalizations(const Locale('tr'));
    expect(tr.started, 'Başladı');
    expect(tr.notifyComplete, 'Hedef bildirimi');
    expect(tr.planChangedToast('18:6'), 'Plan 18:6 olarak değiştirildi');
  });
}
