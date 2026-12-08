# Contributing to Research Package

Thank you for your interest in Research Package! Contributions of all kinds are welcome —
bug reports, feature requests, documentation, translations, and code.

Research Package is part of the [Copenhagen Research Platform (CARP)](https://carp.dk) and is
maintained at the Technical University of Denmark (DTU). It is released under the
[MIT License](LICENSE); by contributing, you agree that your contributions are licensed under the
same terms.

## Reporting bugs and requesting features

Please use [GitHub Issues](https://github.com/carp-dk/research.package/issues).
Before opening a new issue, search the existing ones to see if it has already been reported.

A good bug report includes:

- the version of `research_package`, Flutter (`flutter --version`), and the platform
  (Android/iOS, OS version, device or emulator),
- a minimal code snippet or task/step definition (e.g. JSON) that reproduces the problem,
- what you expected to happen and what actually happened, including any error messages or
  stack traces.

For feature requests, describe the use case — e.g. the kind of study, survey, or consent flow you
are building — and not just the proposed solution.

## Getting help

If you have questions on how to use Research Package, first check:

- the [README](README.md) and the [example app](example/),
- the [API documentation](https://pub.dev/documentation/research_package/latest/) on pub.dev,
- the tutorials on the [CARP website](https://carp.dk/research-package-api/).

If this does not answer your question, open an issue on GitHub.

## Contributing code

1. **Discuss first.** For anything beyond a small fix, please open an issue describing the change
   before starting work, so we can agree on the approach.
2. **Fork and branch.** Fork the repository and create a branch from `master`, e.g.
   `fix/slider-step-label` or `feat/new-answer-format`.
3. **Make your changes** following the guidelines below.
4. **Open a pull request** against `master`. Describe what the change does and why, and link the
   related issue. A maintainer will review it and may ask for changes.

### Development setup

```bash
git clone https://github.com/<your-username>/research.package.git
cd research.package
flutter pub get
```

The [example app](example/) shows all task and step types and is the easiest way to try out a
change:

```bash
cd example
flutter run
```

### Guidelines

- **Code style.** Format with `dart format .` and make sure `flutter analyze` reports no issues.
  Lint rules are defined in [analysis_options.yaml](analysis_options.yaml).
- **Tests.** Add or update tests in [test/](test/) for your change, and make sure all tests pass:

  ```bash
  flutter test
  ```

- **JSON serialization.** The model classes use `json_serializable`. If you change a model class,
  regenerate the serialization code and commit the result:

  ```bash
  dart run build_runner build --delete-conflicting-outputs
  ```

- **Documentation.** Document public APIs with Dart doc comments (`///`), and update the
  [README](README.md) if the change affects how the package is used.
- **Changelog.** Add an entry to [CHANGELOG.md](CHANGELOG.md) describing the change, and clearly
  mark breaking changes.
- **Keep pull requests focused.** One feature or fix per pull request makes review much easier.

## Contributing translations

Research Package supports localization of its built-in UI texts. Translations live in
[assets/lang/](assets/lang/) as one JSON file per language (`<languageCode>.json`), currently
Danish, English, Spanish, French, Hungarian, Portuguese, and Chinese.

To add a new language, copy `en.json` to `<languageCode>.json`, translate the values (not the keys),
and open a pull request. Corrections to existing translations are also very welcome. See the
"Localization" section in the [README](README.md) for details on nested keys and interpolation.

## Releasing

Releases are automatic. To release, bump `version` in `pubspec.yaml` and add a `## <version>`
section to [CHANGELOG.md](CHANGELOG.md) in your pull request; CI fails if the section is missing.
Once the pull request is merged into `master` and CI passes on the merge, the release workflow
tags the merged commit `v<version>`, publishes it to pub.dev, and creates a GitHub release with the
CHANGELOG section as its notes. A merge that leaves the version unchanged releases nothing.

If publishing fails, re-run the failed jobs of the "Publish" workflow run in the Actions tab.

## Contributors

See [CONTRIBUTORS.md](CONTRIBUTORS.md) for the people who have contributed to Research Package.
