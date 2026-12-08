// Drives the demo app on a device or simulator through the Research Package UI
// that changed when moving off deprecated APIs: the single choice question
// (now a RadioGroup), closing a task once it is finished, the instruction step
// image and translating with a count.
//
// Run with
//
//   flutter test integration_test -d <device>
//
// or, to also save screenshots to build/screenshots/, with
//
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/app_test.dart -d <device>
import 'dart:io';

// TODO: move to package:material_ui with research_package (see its lib/ui.dart).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:research_package/research_package.dart';
import 'package:research_package_demo_app/main.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(
    () => ResearchPackage.ensureInitialized(
      permissionRequester: requestPermission,
    ),
  );

  // Android can only capture the Flutter surface once it is an image - which
  // is done once per test, and undone after it.
  var surfaceIsImage = false;
  setUp(() => surfaceIsImage = false);

  Future<void> screenshot(WidgetTester tester, String name) async {
    // pumpAndSettle can return before the end of an animation is on screen,
    // like a radio button being filled.
    await Future<void>.delayed(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    if (Platform.isAndroid && !surfaceIsImage) {
      await binding.convertFlutterSurfaceToImage();
      surfaceIsImage = true;
      await tester.pumpAndSettle();
    }
    await binding.takeScreenshot(name);
  }

  /// Starts the app and opens the example with the [title] on the home page.
  Future<void> openExample(WidgetTester tester, String title) async {
    await tester.pumpWidget(const RPDemoApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(title));
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
  }

  group('single choice question', () {
    // The radio button in the row of [choice].
    Finder radio(String choice) => find.descendant(
      of: find
          .ancestor(of: find.text(choice), matching: find.byType(InkWell))
          .first,
      matching: find.byType(Radio<RPChoice>),
    );

    String? groupValue(WidgetTester tester) => tester
        .widget<RadioGroup<RPChoice>>(find.byType(RadioGroup<RPChoice>))
        .groupValue
        ?.text;

    // The selection a screen reader announces, read from each radio button.
    void expectChecked(WidgetTester tester, String? choice) {
      for (final option in ['Yes', 'No']) {
        expect(
          tester.getSemantics(radio(option)),
          isSemantics(
            isInMutuallyExclusiveGroup: true,
            isChecked: option == choice,
          ),
          reason: '$option should ${option == choice ? '' : 'not '}be checked',
        );
      }
    }

    bool canProceed(WidgetTester tester) =>
        tester
            .widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'NEXT'))
            .onPressed !=
        null;

    testWidgets(
      'is answered with the radio buttons and closes the task when finished',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await openExample(tester, 'Survey (branching)');

        expect(find.text('Do you smoke?'), findsOneWidget);
        expect(find.byType(Radio<RPChoice>), findsNWidgets(2));
        expect(groupValue(tester), isNull);
        expectChecked(tester, null);
        expect(canProceed(tester), isFalse);
        await screenshot(tester, '1_unanswered');

        // Tapping a radio button selects its choice through the RadioGroup.
        await tester.tap(radio('Yes'));
        await tester.pumpAndSettle();
        expect(groupValue(tester), 'Yes');
        expectChecked(tester, 'Yes');
        expect(canProceed(tester), isTrue);
        await screenshot(tester, '2_yes');

        // Tapping another row moves the selection - only one is checked.
        await tester.tap(find.text('No'));
        await tester.pumpAndSettle();
        expect(groupValue(tester), 'No');
        expectChecked(tester, 'No');

        // Tapping the selected radio button keeps it selected...
        await tester.tap(radio('No'));
        await tester.pumpAndSettle();
        expect(groupValue(tester), 'No');
        expectChecked(tester, 'No');

        // ...while tapping its row clears the answer, as before.
        await tester.tap(find.text('No'));
        await tester.pumpAndSettle();
        expect(groupValue(tester), isNull);
        expectChecked(tester, null);
        expect(canProceed(tester), isFalse);

        await tester.tap(radio('No'));
        await tester.pumpAndSettle();
        expectChecked(tester, 'No');
        await screenshot(tester, '3_no');

        // "No" jumps straight to the completion step.
        await tester.tap(find.widgetWithText(ElevatedButton, 'NEXT'));
        await tester.pumpAndSettle();
        expect(find.text('Finished'), findsOneWidget);
        expect(
          find.text('How many cigarettes do you smoke a day?'),
          findsNothing,
        );
        await screenshot(tester, '4_finished');

        // Finishing the task closes it (RPTask.closeAfterFinished), back to
        // the home page, with "No" as the answer.
        await tester.tap(find.widgetWithText(OutlinedButton, 'DONE'));
        await tester.pumpAndSettle();
        expect(find.byType(RPUITask), findsNothing);
        expect(find.byType(HomePage), findsOneWidget);

        final answer = blocTask.lastTaskResult?.results['smokingQuestionId'];
        expect(answer, isA<RPStepResult>());
        final choices = (answer as RPStepResult).results['answer'];
        expect(choices, isA<List<RPChoice>>());
        expect((choices as List<RPChoice>).map((c) => c.text), ['No']);
        await screenshot(tester, '5_closed');

        semantics.dispose();
      },
    );
  });

  testWidgets('the instruction step shows its image', (tester) async {
    await openExample(tester, 'Survey (linear)');

    expect(find.text('Welcome!'), findsOneWidget);
    final image = tester.widget<Image>(
      find.descendant(
        of: find.byType(InstructionImage),
        matching: find.byType(Image),
      ),
    );
    expect(image.image, isA<AssetImage>());
    expect((image.image as AssetImage).assetName, 'assets/images/survey.png');

    // The asset is loaded and decoded - not replaced by an error widget.
    final rawImage = find.descendant(
      of: find.byType(InstructionImage),
      matching: find.byType(RawImage),
    );
    for (
      var i = 0;
      i < 50 && tester.widget<RawImage>(rawImage).image == null;
      i++
    ) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.widget<RawImage>(rawImage).image, isNotNull);
    expect(tester.takeException(), isNull);
    await screenshot(tester, '6_instruction_image');

    // Leave the survey through the close button.
    await tester.tap(find.byIcon(Icons.highlight_off));
    await tester.pumpAndSettle();
    await tester.tap(find.text('LEAVE'));
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('translating with a count adds it to the arguments', (
    tester,
  ) async {
    await tester.pumpWidget(const RPDemoApp());
    await tester.pumpAndSettle();
    final locale = RPLocalizations.of(tester.element(find.byType(HomePage)))!;

    // Without a count, {{count}} is not filled in...
    expect(locale.translate('{{count}} left'), '{{count}} left');
    expect(
      locale.translate('{{count}} of {{total}}', args: {'total': 7}),
      '{{count}} of 7',
    );
    // ...with one, it is - next to any other argument.
    expect(locale.translate('{{count}} left', count: 3), '3 left');
    expect(
      locale.translate('{{count}} of {{total}}', count: 3, args: {'total': 7}),
      '3 of 7',
    );
    // An argument named count wins over the count, as before.
    expect(
      locale.translate('{{count}} left', count: 3, args: {'count': 'three'}),
      'three left',
    );
  });
}
