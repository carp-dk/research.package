# Research Package

<p>
  <a href="https://carp.dk"><img align="right" width="166" height="70" src="images/carp-x-dtu-logo.svg" alt="CARP x DTU"></a>
  <a href="https://pub.dev/packages/research_package"><img src="https://img.shields.io/pub/v/research_package?logo=dart&amp;logoColor=white&amp;label=pub&amp;color=0175C2" alt="pub version"></a>
  <a href="https://pub.dev/packages/research_package/score"><img src="https://img.shields.io/pub/points/research_package" alt="pub points"></a>
  <a href="https://pub.dev/packages/research_package/score"><img src="https://img.shields.io/pub/likes/research_package" alt="pub likes"></a>
  <a href="https://img.shields.io/badge/platform-android%20%7C%20ios-lightgrey" alt="Android and iOS"></a>
  <br>
  <a href="https://github.com/carp-dk/research.package/actions/workflows/ci.yml"><img src="https://github.com/carp-dk/research.package/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <a href="https://github.com/carp-dk/research.package"><img src="https://img.shields.io/github/stars/carp-dk/research.package?logo=github" alt="GitHub stars"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/carp-dk/research.package?color=blue" alt="License: MIT"></a>
  <br clear="right">
</p>

Research Package is a [Flutter](https://flutter.dev) package for building research study apps on Android and iOS, made by the [Copenhagen Research Platform (CARP)](https://carp.dk) at the [Technical University of Denmark (DTU)](https://www.dtu.dk).

Research Package is a Flutter implementation of [Apple ResearchKit](https://github.com/ResearchKit/ResearchKit) (just like [ResearchStack](https://github.com/ResearchStack/ResearchStack) is for Android). Its goal is to let developers and researchers design and run cross-platform (iOS and Android) research studies from a single codebase.

Designed from the ground up for scientific and clinical studies (including IRB-ready participant onboarding), Research Package lets you:

- **Build surveys & questionnaires** from ready-made steps and seven answer formats (choices, sliders, image pickers, date/time pickers, numbers, text, and multi-question forms), such as the [WHO-5](https://www.psykiatri-regionh.dk/who-5/Documents/WHO-5%20questionaire%20-%20English.pdf) well-being index.
- **Branch dynamically** by skipping, jumping to, or filtering follow-up steps based on previous answers.
- **Obtain informed consent** section by section, request OS & health permissions in context, and collect a participant's name and drawn signature.
- **Run interactive active tasks** with built-in stage timing and gesture logging (used by [`cognition_package`](https://pub.dev/packages/cognition_package) for cognitive assessments).
- **Serialize tasks and results to JSON** so studies can be hosted on a server and timestamped answers exported cleanly.
- **Localize and theme every screen** with seven built-in languages, nested keys, interpolation, CLDR plurals, and standard Material theming.

> [!NOTE]
> Full guides, tutorials, and API references for all of these features are available in the [CARP Research Package documentation](https://docs.carp.dk/docs/flutter-plugins/research-package).

Research Package is part of the [Copenhagen Research Platform (CARP)](https://carp.dk), which also provides [CARP Mobile Sensing](https://pub.dev/packages/carp_mobile_sensing) for mobile and wearable sensing (connected via [`carp_survey_package`](https://pub.dev/packages/carp_survey_package)).
The [Pulmonary Monitor](https://github.com/carp-dk/pulmonary_monitor_app) app shows how mobile sensing and user surveys work together in a real study.

---

## Getting Started

Add `research_package` (and `flutter_localizations` for localized Material/Cupertino widgets) to your Flutter app:

```shell
flutter pub add research_package
flutter pub add "flutter_localizations@{sdk: flutter}"
```

Initialize the package at startup (registers JSON serialization and an optional permission requester) and add the localization delegates to your `MaterialApp`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:research_package/research_package.dart';

void main() {
  ResearchPackage.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    supportedLocales: const [Locale('en')],
    localizationsDelegates: [
      RPLocalizations.delegate, // loads package texts + assets/lang/<lang>.json
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
    ],
    home: const HomePage(),
  );
}
```

> If your app does not have its own `assets/lang/<lang>.json` translation files yet, use `RPLocalizationsDelegate(loaders: const [])` in place of `RPLocalizations.delegate`. See the full [Installation guide](https://docs.carp.dk/docs/flutter-plugins/research-package/installation) for asset setup and Android/iOS minimums.

### How It Works

Every study flow follows three simple pieces:

1. **Define a task** (`RPOrderedTask` or `RPNavigableOrderedTask`) containing a list of steps.
2. **Present it** with `RPUITask`, which renders one screen per step, tracks progress, and validates answers.
3. **Collect the result** in `onSubmit` as a single timestamped, JSON-serializable `RPTaskResult`.

```dart
final task = RPOrderedTask(
  identifier: 'dailyCheckIn',
  steps: [
    RPQuestionStep(
      identifier: 'stressNow',
      title: 'How stressed do you feel right now?',
      answerFormat: RPSliderAnswerFormat(
        minValue: 0,
        maxValue: 10,
        divisions: 10,
        suffix: ' / 10',
      ),
    ),
    RPCompletionStep(
      identifier: 'done',
      title: 'Thank you',
      text: 'Your answer has been saved.',
    ),
  ],
);

Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => RPUITask(
      task: task,
      onSubmit: (RPTaskResult result) => print(jsonEncode(result)),
      onCancel: (RPTaskResult? partialResult) => print('Task cancelled'),
    ),
  ),
);
```

See the [Quickstart](https://docs.carp.dk/docs/flutter-plugins/research-package/quickstart) and [Running Tasks](https://docs.carp.dk/docs/flutter-plugins/research-package/running-tasks) guides for complete runnable examples, lifecycle rules, and `closeAfterFinished` handling.

---

## Features & Capabilities

Expand any section below to explore screenshots, code examples, and details:

<details>
<summary><strong>Surveys, Steps &amp; Answer Formats</strong></summary>

Research Package gives you out-of-the-box UI screens for every common survey pattern. Participants cannot advance past a required question until they provide a valid answer, while `optional: true` adds a skip button.

| Single Choice | Image Choice | Slider | Multi-Question Form |
| :---: | :---: | :---: | :---: |
| <img src="images/survey-choice.png" width="180" alt="Single choice question screen"> | <img src="images/survey-image-choice.png" width="180" alt="Image choice mood screen"> | <img src="images/survey-slider.png" width="180" alt="Slider question screen"> | <img src="images/survey-form.png" width="180" alt="Multi-question form screen"> |

### Step Types

| Step | Purpose | Recorded Result |
| --- | --- | --- |
| `RPInstructionStep` | Intro or guidance screen with optional image, audio player, video player (asset or URL), and a *Learn more* page | None |
| `RPQuestionStep` | Asks a single question using any `RPAnswerFormat` | `RPStepResult` |
| `RPFormStep` | Groups multiple `RPQuestionStep`s onto one scrollable page, with optional timed auto-skip | Nested `RPStepResult` per question |
| `RPTimerStep` | Enforces a wait countdown (e.g., resting period), with optional chime and auto-advance | None |
| `RPCompletionStep` | Closing confirmation screen with a `DONE` button | None |
| `RPVisualConsentStep` | Walks through an `RPConsentDocument` one section per page and optionally requests OS permissions | `RPPermissionResult` (when asking) |
| `RPConsentReviewStep` | Displays the full consent text for agreement and optional name + finger-drawn signature | `RPConsentSignatureResult` |
| `RPActivityStep` | Base class for interactive tasks (e.g., reaction time or cognitive tests) with event logging | `RPActivityResult` |

### Answer Formats

| Answer Format | UI Input | Stored Value |
| --- | --- | --- |
| `RPChoiceAnswerFormat` | Single-choice radio list or multiple-choice checkboxes; supports per-choice info pages (`detailText`) and inline free-text options (`isFreeText`) | `List<RPChoice>` |
| `RPIntegerAnswerFormat` | Range-validated whole number input with optional unit `suffix` | `String` |
| `RPDoubleAnswerFormat` | Range-validated decimal number input with optional unit `suffix` | `String` |
| `RPSliderAnswerFormat` | Discrete or continuous slider card with optional `prefix` and `suffix` | `double` |
| `RPImageChoiceAnswerFormat` | Tappable image grid with selection highlight and caption | `RPImageChoice` |
| `RPDateTimeAnswerFormat` | Date, time of day, or combined date & time wheel picker | `String` |
| `RPTextAnswerFormat` | Free-text entry with optional `hintText`, `autoFocus`, and `disableHelpers` (disables autocorrect/suggestions for cognitive tests) | `String` |

For every parameter and behavior, see [Tasks and Steps](https://docs.carp.dk/docs/flutter-plugins/research-package/tasks-and-steps), [Answer Formats](https://docs.carp.dk/docs/flutter-plugins/research-package/answer-formats), and the [Creating a Survey tutorial](https://docs.carp.dk/docs/flutter-plugins/research-package/tutorials/creating-a-survey).

</details>

<details>
<summary><strong>Branching &amp; Conditional Navigation</strong></summary>

Use `RPNavigableOrderedTask` when later questions depend on earlier answers. Navigable tasks automatically provide history-aware `BACK` navigation — if a participant goes back and changes an answer, rules re-evaluate cleanly.

Three navigation rules are built in:

- **`RPStepJumpRule`** — Jumps to a step based on a selected choice's `value` (great for skip logic).
- **`RPDirectStepNavigationRule`** — Always jumps to a fixed step identifier (great for rejoining branches).
- **`RPStepReorganizerRule`** — Keeps only the follow-up steps matching the choices selected in a multiple-choice question.

```dart
final task = RPNavigableOrderedTask(
  identifier: 'smokingSurvey',
  steps: [smokingQuestion, cigarettesPerDayQuestion, completionStep],
)..setNavigationRuleForTriggerStepIdentifier(
    RPStepJumpRule(answerMap: {
      1: cigarettesPerDayQuestion.identifier, // Yes -> ask follow-up
      0: completionStep.identifier,           // No  -> skip to end
    }),
    smokingQuestion.identifier,
  );
```

See the [Branching guide](https://docs.carp.dk/docs/flutter-plugins/research-package/branching) for multi-branch examples, reorganizer rules, and JSON representation.

</details>

<details>
<summary><strong>Informed Consent &amp; Permissions</strong></summary>

Research Package provides a structured, IRB-friendly informed consent workflow built around `RPConsentDocument`.

| Visual Section | Data Collection List | Full Review | Name & Signature |
| :---: | :---: | :---: | :---: |
| <img src="images/consent-overview.png" width="180" alt="Visual consent overview screen"> | <img src="images/consent-data-collection.png" width="180" alt="Passive data collection consent screen"> | <img src="images/consent-review.png" width="180" alt="Consent document review screen"> | <img src="images/consent-signature.png" width="180" alt="Consent name and signature screen"> |

1. **Explain the study section by section** (`RPVisualConsentStep`) using 27 built-in `RPConsentSectionType`s — covering overview, privacy, time commitment, withdrawing, expandable data-collection lists (`PassiveDataCollection`, `UserDataCollection`, `HealthDataCollection`), permission rationales, or your own `Custom` sections with custom illustrations.
2. **Review and sign** (`RPConsentReviewStep`) by presenting the complete document, asking for explicit agreement (`AGREE` / `DISAGREE`), and optionally capturing the participant's name and finger-drawn signature (`RPConsentSignature`).

```dart
final document = RPConsentDocument(
  title: 'Sleep & Activity Study',
  sections: [
    RPConsentSection(
      type: RPConsentSectionType.Overview,
      summary: 'This study looks at how daily activity relates to sleep.',
      content: 'Full study details shown under "Learn more" and in the review.',
    ),
    RPConsentSection(
      type: RPConsentSectionType.Location,
      summary: 'We use your location to understand daily mobility patterns.',
      content: 'Coarse location data is stored pseudonymized.',
      permissions: [RPPermissionType.location],
    ),
  ],
)..addSignature(RPConsentSignature(identifier: 'participantSignature'));

final consentTask = RPOrderedTask(
  identifier: 'consentTask',
  steps: [
    RPVisualConsentStep(
      identifier: 'visualConsent',
      consentDocument: document,
      askPermission: true, // prompts in context when tapping NEXT
    ),
    RPConsentReviewStep(
      identifier: 'consentReview',
      title: 'Consent Review',
      consentDocument: document,
      reasonForConsent: 'By tapping AGREE, you consent to participate.',
    ),
    RPCompletionStep(
      identifier: 'done',
      title: 'Thank you',
      text: 'Your signed consent has been saved.',
    ),
  ],
);
```

### Asking for OS & Health Permissions in Context

When `askPermission: true` is set on `RPVisualConsentStep`, tapping **NEXT** on a section that declares `permissions` (or `healthDataTypes` for Apple HealthKit / Android Health Connect) triggers the native OS dialog right while the rationale is on screen — following Apple and Google's privacy guidelines:

- **No forced native plugins (v4.0+):** Research Package itself does not depend on `permission_handler` or `health` (so apps that don't read health data never link HealthKit or get rejected by App Store review). Instead, your app supplies a `permissionRequester` callback to `ResearchPackage.ensureInitialized(permissionRequester: ...)`. A complete, copy-ready implementation is included in [`example/lib/permissions.dart`](example/lib/permissions.dart).
- **App Review-friendly navigation:** Consent flows omit the close button in the top bar and hide `BACK` on sections with pending permission prompts so participants always see the prompt before moving on; they can decline the study at any time via **DISAGREE** on the review step.
- **Non-blocking results:** Every prompt outcome (`granted`, `denied`, `permanentlyDenied`, `restricted`, `unsupported`, `unknown`) is recorded in an `RPPermissionResult` on the task result without blocking the flow.

See [Informed Consent](https://docs.carp.dk/docs/flutter-plugins/research-package/informed-consent), [Permissions](https://docs.carp.dk/docs/flutter-plugins/research-package/permissions) (including Android manifest, iOS `Info.plist`, HealthKit, and Health Connect setup), the [Obtaining Consent tutorial](https://docs.carp.dk/docs/flutter-plugins/research-package/tutorials/obtaining-consent), and [Migrate to 4.0](https://docs.carp.dk/docs/flutter-plugins/research-package/migration).

</details>

<details>
<summary><strong>Interactive Activity Steps</strong></summary>

Beyond surveys and consent, you can subclass `RPActivityStep` to embed interactive, timed tests (such as reaction time, tapping, or memory tasks) directly inside any `RPOrderedTask`.

Override `stepBody(onResultChange, eventLogger)` to render your test widget. The injected `RPActivityEventLogger` timestamps each stage (`instructionStarted`, `testStarted`, `testEnded`, `resultsShown`) and logs participant gestures (`addCorrectGesture` / `addWrongGesture`) into an `RPActivityResult`.

For a library of ready-made cognitive assessments built on `RPActivityStep`, see [`cognition_package`](https://pub.dev/packages/cognition_package). For how to build your own, see the [Activity Steps guide](https://docs.carp.dk/docs/flutter-plugins/research-package/activity-steps).

</details>

<details>
<summary><strong>Structured Results &amp; JSON Serialization</strong></summary>

Every run produces a single `RPTaskResult` containing timestamps and a map of step results keyed by step identifier (`RPStepResult`, `RPConsentSignatureResult`, `RPPermissionResult`, and `RPActivityResult`). If a participant leaves early, `onCancel` receives the partial result collected so far.

Every model class — tasks, steps, answer formats, navigation rules, consent documents, and results — serializes cleanly to and from JSON. This lets you define or update study protocols on a backend server without shipping a new app release:

```dart
// Load a survey or consent flow from JSON (after ResearchPackage.ensureInitialized())
final task = RPOrderedTask.fromJson(
  jsonDecode(jsonString) as Map<String, dynamic>,
);

// Read a step answer in Dart
final stepResult = taskResult.getStepResultForIdentifier('stressNow');
if (stepResult is RPStepResult) {
  final answer = stepResult.results[RPStepResult.DEFAULT_KEY];
}

// Export the complete task result to JSON
final jsonOutput = jsonEncode(taskResult);
```

See [Results](https://docs.carp.dk/docs/flutter-plugins/research-package/results) and [JSON Surveys](https://docs.carp.dk/docs/flutter-plugins/research-package/json) for answer types, timestamps, JSON schemas, and registering custom step subclasses.

</details>

<details>
<summary><strong>Localization</strong></summary>

Research Package ships with built-in UI translations in **seven languages** — Chinese (Simplified, `zh`), Danish (`da`), English (`en`), French (`fr`), Hungarian (`hu`), Portuguese (`pt`), and Spanish (`es`).

Every text in a task can be either plain text or a translation key stored in `assets/lang/<languageCode>.json`. Unknown keys are returned unchanged, so you can mix literal strings and keys freely. `RPLocalizations` also supports:

- **Nested JSON keys** addressed with dot notation (`pages.task_list.title`)
- **`{{placeholder}}` interpolation** via `args`
- **CLDR pluralization** via `count` (`_zero`, `_one`, `_two`, `_few`, `_many`, `_other`)
- **Custom sources** via `RPLocalizationsDelegate` with `AssetLocalizationLoader`, `MapLocalizationLoader`, or your own network `LocalizationLoader`

```dart
final locale = RPLocalizations.of(context);
locale?.translate('home.greeting', args: {'name': 'Anna'}); // "Hello Anna"
locale?.translate('home.tasks', count: 3);                  // "3 tasks left"
```

See [Localization](https://docs.carp.dk/docs/flutter-plugins/research-package/localization) and the [Localizing an App tutorial](https://docs.carp.dk/docs/flutter-plugins/research-package/tutorials/localizing-an-app) for the full list of built-in keys, adding new languages, and dynamic reloading.

</details>

<details>
<summary><strong>Customization &amp; Theming</strong></summary>

All screens are built with Material widgets and inherit colors, typography, and button styles from your app's `ThemeData`. If you want the CARP look-and-feel shown in the screenshots, add [`carp_themes_package`](https://pub.dev/packages/carp_themes_package) and pass `theme: carpTheme` to your `MaterialApp`.

You can also customize the task chrome directly on `RPUITask`:

- Swap the top logo and bar color with `carouselBarImage` and `carouselBarBackgroundColor`, or replace the entire top bar via `carouselBarBuilder`.
- Customize the advance button with `nextButtonText` (task-wide or per-step via `RPStep.nextButtonText`) and `nextButtonStyle`, or replace the entire bottom bar via `bottomNavigationBuilder` using `RPTaskNavigation`.

See [Theming](https://docs.carp.dk/docs/flutter-plugins/research-package/theming) and [Running Tasks](https://docs.carp.dk/docs/flutter-plugins/research-package/running-tasks) for details, including dark theme notes.

</details>

---

## Documentation

Full guides, tutorials, and reference pages live at **[docs.carp.dk/docs/flutter-plugins/research-package](https://docs.carp.dk/docs/flutter-plugins/research-package)**:

| Topic | Guides & Tutorials |
| --- | --- |
| **Start here** | [Overview](https://docs.carp.dk/docs/flutter-plugins/research-package) · [Installation](https://docs.carp.dk/docs/flutter-plugins/research-package/installation) · [Quickstart](https://docs.carp.dk/docs/flutter-plugins/research-package/quickstart) |
| **Surveys** | [Tasks & Steps](https://docs.carp.dk/docs/flutter-plugins/research-package/tasks-and-steps) · [Answer Formats](https://docs.carp.dk/docs/flutter-plugins/research-package/answer-formats) · [Branching](https://docs.carp.dk/docs/flutter-plugins/research-package/branching) · [Creating a Survey Tutorial](https://docs.carp.dk/docs/flutter-plugins/research-package/tutorials/creating-a-survey) |
| **Consent & Permissions** | [Informed Consent](https://docs.carp.dk/docs/flutter-plugins/research-package/informed-consent) · [Permissions](https://docs.carp.dk/docs/flutter-plugins/research-package/permissions) · [Obtaining Consent Tutorial](https://docs.carp.dk/docs/flutter-plugins/research-package/tutorials/obtaining-consent) |
| **Data & Extensions** | [Results](https://docs.carp.dk/docs/flutter-plugins/research-package/results) · [JSON Surveys](https://docs.carp.dk/docs/flutter-plugins/research-package/json) · [Activity Steps](https://docs.carp.dk/docs/flutter-plugins/research-package/activity-steps) |
| **UI & Localization** | [Running Tasks](https://docs.carp.dk/docs/flutter-plugins/research-package/running-tasks) · [Theming](https://docs.carp.dk/docs/flutter-plugins/research-package/theming) · [Localization](https://docs.carp.dk/docs/flutter-plugins/research-package/localization) · [Localizing an App Tutorial](https://docs.carp.dk/docs/flutter-plugins/research-package/tutorials/localizing-an-app) |
| **Upgrading & API** | [Migrate to 4.0](https://docs.carp.dk/docs/flutter-plugins/research-package/migration) · [API Reference (pub.dev)](https://pub.dev/documentation/research_package/latest/) |

## Example Application

The [example app](example/) demonstrates informed consent (including OS and HealthKit / Health Connect permissions in [`example/lib/permissions.dart`](example/lib/permissions.dart)), linear surveys with every answer format, branching navigation rules, and multi-language localization.

## Who is backing this project?

Research Package is made by the [Department of Health Technology](https://www.healthtech.dtu.dk/) at the [Technical University of Denmark](https://www.dtu.dk/english) and is an important component in the [Copenhagen Research Platform (CARP)](https://carp.dk), which is used in a number of applications and studies.

## How can I contribute?

We are more than happy to take contributions and feedback.
Use the [Issues](https://github.com/carp-dk/research.package/issues) page to file an issue or feature request.
Besides general help for enhancement and quality assurance (bug fixing), we welcome input on new answer types.
See [CONTRIBUTING.md](CONTRIBUTING.md) for how to report issues, get help, and contribute code or translations,
and [CONTRIBUTORS.md](CONTRIBUTORS.md) for the people who have contributed so far.

## License

This software is copyright (c) the [Copenhagen Research Platform (CARP)](https://carp.dk/) at the [Technical University of Denmark (DTU)](https://www.dtu.dk).
This software is made available 'as-is' under an MIT [license](LICENSE).
