---
title: 'Research Package: A Flutter framework for informed consent and surveys in mobile health research'
tags:
  - Flutter
  - Dart
  - mobile health
  - surveys
  - informed consent
  - digital phenotyping
authors:
  - name: Jakob E. Bardram
    orcid: 0000-0003-1390-8758
    corresponding: true
    affiliation: 1
  - name: Barnabas Homola
    orcid: 0009-0003-2490-8152
    affiliation: 2
  - name: Mads Vedel Saaby Christensen
    orcid: 0009-0009-6326-2802
    affiliation: 2
  - name: Panagiotis Giannoutsos
    orcid: 0009-0002-7353-2983
    affiliation: 1
  - name: Daniel Jakab
    orcid: 0009-0009-4498-0841
    affiliation: 1
  - name: Alireza Hajebrahimi
    orcid: 0009-0000-2440-2918
    affiliation: 1
affiliations:
  - index: 1
    name: Department of Health Technology, Technical University of Denmark, Denmark
    ror: 04qtj9h94
  - index: 2
    name: Department of Applied Mathematics and Computer Science, Technical University of Denmark, Denmark
    ror: 04qtj9h94
date: 1 December 2026
bibliography: paper.bib
---

<!--
  JOSS paper: 750–1750 words. Markdown + BibTeX only (compiled by Pandoc/Inara).
  Cite with [@key] or @key. Inline LaTeX math ($...$) is allowed.
  Build locally: `make` in this folder (requires Docker).
-->

# Summary

Many health studies use smartphones to collect data directly from participants.
Before taking part, participants must be informed about the study and give their
consent and, if the study collects sensor data, grant the app access to, for example,
location, Bluetooth, or health data. During the study, they often answer
questionnaires about their mood, symptoms, or quality of life. Research Package is an
open-source software library for building these parts of research apps, and for
extending them (\autoref{fig:screenshots}):

- **Informed consent**, with a visual consent flow, a review of the consent document,
  and a signature.
- **Permissions**, asked for while the participant reads why the study needs them.
- **Surveys** with many types of questions, such as multiple choice, sliders, images,
  dates, and free text, and branching between questions.
- **Localization** of consent and survey texts into the participant's language.
- **Extensibility**, so that new types of steps and tasks, such as cognitive tests,
  can be used together with the built-in ones.

![Examples of informed consent and survey screens made with Research
Package.\label{fig:screenshots}](screenshots.png){ width=80% }

Research Package is written in Dart for the [Flutter](https://flutter.dev) framework, so a study
app built with it runs on both Android and iOS from the same source code. Its design
follows Apple's [ResearchKit](https://github.com/ResearchKit/ResearchKit). Research Package is part of the Copenhagen
Research Platform (CARP) at the Technical University of Denmark, together with the
CARP Mobile Sensing framework [@bardram2020carp; @bardram2022patterns]. It has been
published on pub.dev since 2019, with more than 80 releases, and is documented at
[docs.carp.dk](https://docs.carp.dk/docs/flutter-plugins/research-package).

# Statement of need

Mobile health studies, such as digital phenotyping, ecological momentary assessment,
and the collection of patient-reported outcomes, start with onboarding: participants
give informed consent and grant the permissions the study needs. After that, the
study collects self-reports repeatedly over time. Studies usually recruit participants
regardless of which smartphone they use, so the study app must run on both iOS and
Android. Building it twice doubles the work, and the same questionnaire may then look
and behave differently across phones, which is a potential source of measurement bias.

Onboarding raises further problems that each study team would otherwise solve on its
own. Permission requests should be shown in the context that explains them, as
required by Apple's and Google's guidelines, and multi-site and international studies need the same
consent texts and questionnaires in several languages.

Research Package addresses these needs with a single, cross-platform implementation
in which consent, permissions, surveys, and localization work together. Because tasks
and results can be converted to and from JSON, a study can define and translate its surveys on a
server, change them without releasing a new version of the app, and upload the
results for analysis. Validated instruments, such as the WHO-5 Well-Being Index
[@topp2015who5], can be implemented as reusable survey definitions.

Studies often also need tasks that no general-purpose library can foresee, such as
cognitive tests or clinical examinations. A central design goal of Research Package is
therefore to be an extensible framework rather than a fixed set of features.
Developers can add their own types of steps and tasks, which run in the same flow as
the built-in consent and survey steps, and research groups can build and share
libraries of such tasks.

The target audience is research software engineers and app developers who build
mobile health study apps, and teams who build research platforms on Flutter.

# State of the field

ResearchKit is the reference framework for consent and surveys in
research apps, used in large studies such as mPower [@bot2016mpower], but it runs only
on iOS. [ResearchStack](https://github.com/ResearchStack/ResearchStack) brought the
same concepts to Android, but has seen little development in recent years. Using both
means maintaining two separate apps, and neither can be used from Flutter.

Mobile health platforms such as RADAR-base [@ranjan2019radar] and Beiwe
[@torous2016beiwe] include questionnaires in their own participant apps, but these
depend on each platform's server and cannot be reused as a library in another app.

In the Flutter ecosystem, [SurveyKit](https://pub.dev/packages/survey_kit) also offers surveys inspired by
ResearchKit, but does not cover informed consent or permissions. It was first released
in 2021, two years after Research Package.

Research Package was built as a new library rather than as a Flutter wrapper around
ResearchKit and ResearchStack. A pure Dart implementation gives identical behaviour
and appearance on both platforms, and new types of steps can be written once, in
Dart. Moreover, JSON serialization of tasks and results has been part of Research
Package's design from the start, whereas ResearchKit only made this a public feature
in version 3.4 in 2026.

# Software design

## Model and user interface

Research Package separates a **model** from a **user interface**
(\autoref{fig:architecture}). The model mirrors ResearchKit's main concepts:

- A **task** (`RPTask`) is a sequence of steps, shown in a fixed order or following
  navigation rules that depend on the participant's answers.
- A **step** (`RPStep`) is one screen, such as an instruction, a question, a form with
  several questions, or a consent step.
- An **answer format** (`RPAnswerFormat`) defines how a question is answered, such as
  by a choice, a number, a slider, free text, or a date.
- A **result** (`RPTaskResult`) holds the answers, timestamps, consent signature, and
  permission statuses collected in a task.

All model and result classes, including subclasses, can be serialized to and from JSON
using the [carp_serializable](https://pub.dev/packages/carp_serializable) package. The user interface is a
single Flutter widget, `RPUITask`, which shows a task one step at a time and returns
the `RPTaskResult` to the app through callbacks.

![The architecture of Research Package. The app provides the task definition,
translations, and a permission requester. `RPUITask` shows each step through the
widget that the step provides, and returns an `RPTaskResult` to the app. New types of
steps and tasks are added by subclassing.\label{fig:architecture}](architecture.png){ width=100% }

## OS permissions

Special-purpose consent sections explain what data the app collects from the phone
and hence which operating system permissions it needs, such as location, Bluetooth,
microphone, or access to health data. The consent step asks for each permission when
the participant moves on from the section that explains it. A denial is recorded but
does not block the consent flow. Following Apple's guidelines, the participant cannot
leave a section before its permissions have been asked for.

The request itself is made by the app, which provides a permission requester: a
callback function that asks the operating system for a given permission and returns
its status. Research Package calls this function at the right point in the consent
flow. In this way, Research Package decides *when* to ask, and the app decides *how*.
As a result, Research Package does not depend on any permission plugins, and each app
includes only the permissions it actually uses.

## Localization

Every text in a task can be a translation key. Translations are JSON files, one for
each language, and support nested keys, placeholders, and plural forms. The package's
own texts, such as button labels, are built in for seven languages and can be
overridden by the app's translations. Translations can be loaded from the app's assets
or from a study server, and reloaded at runtime.

## Extensions

Each step class provides its own Flutter widget, so `RPUITask` can show any step
without knowing its type in advance. A new type of step is made by subclassing
`RPStep`, or `RPActivityStep` for interactive tasks that produce their own results,
and providing a widget for it. Once registered for JSON serialization, the new step
can be used in task definitions and results like the built-in steps. Similarly, new
navigation behaviour can be added by subclassing `RPTask`.

# Research impact statement

Research Package has had impact both as a ready-made library for consent and survey
flows and as a foundation for building new, domain-specific tasks.

## Use in CARP apps

All mobile health apps built on CARP use Research Package's tasks, steps, and answer
formats as they are, and [CARP Survey Package](https://pub.dev/packages/carp_survey_package) lets CARP Mobile
Sensing schedule Research Package tasks and store their results with the sensor data.
For example, DiaFocus [@bardram2023diafocus], an app for people with type 2 diabetes,
uses Research Package for informed consent and diabetes-related questionnaires.
mCardia [@kumar2022mcardia], an app for screening for heart arrhythmia, uses it for
informed consent, and the EFT app [@persson2024eft] for micro-interventions based on
episodic future thinking. The general-purpose CARP Studies app [@bardram2025cams] uses
it for onboarding, consent, and surveys.

## Use by other research groups

Research groups outside CARP have used Research Package extensively and implemented
many standardized questionnaires as Research Package tasks, for example in m-Path Sense
[@niemeijer2023mpathsense] at KU Leuven, which combines experience sampling with
mobile sensing, and in the mQoL Lab platform [@berrocal2020mqol] at the University of
Geneva. [MyCap](https://projectmycap.org) [@harris2022mycap] from Vanderbilt University
Medical Center uses Research Package to collect participant-reported outcomes on mobile
devices for studies run in REDCap. As of December 2026, Research Package has about 1,700
downloads a month on pub.dev.

## Domain-specific tasks

[Cognition Package](https://pub.dev/packages/cognition_package) extends `RPActivityStep` to provide 14
cognitive tests, covering attention, memory, motor speed, and executive function,
which can be combined with questionnaires and consent in a single task. The Neuropathy
Tracker [@bardram2025neuropathy] uses the same mechanism for a self-administered
neurological examination at home.

# AI usage disclosure

Generative AI tools were used in the development of Research Package and in the
preparation of this paper:

- **GitHub Copilot** and, to a small extent, **ChatGPT** (OpenAI, GPT-3.5) were used
  for code suggestions in 2022–2023. Copilot was also used to translate the consent
  section texts, and generative AI was used to translate the package's texts into
  Danish.
- **Claude Code** (Anthropic, Claude Opus 5.5) and **Gemini** (Google, Gemini 4 Neon)
  were used for coding tasks, including improving tests and setting up continuous
  integration. Claude Code was also used to draft and edit this paper, and to check its
  references against Crossref.
- **Claude** (Anthropic, Claude Fable 5.2) was used to write and update documentation.
<!-- TODO: AI use by Daniel Jakab and Jakob E. Bardram, if any. -->

The authors reviewed, edited, and tested all AI-generated code, documentation, and
text, and take full responsibility for the content of the software and this paper.

# Conflict of interest

The authors declare no competing interests.

# Acknowledgements

We thank Igor Matias, Miklós Havlik, Lucia Montesinos, Ossi Kallunki, Aamir
Farooq, Ted Hill, Mario E. Bermonti-Pérez, and everyone else who has contributed code,
translations, bug reports, and feedback to Research Package.
Research on the Copenhagen Research Platform (CARP) is supported by the Copenhagen
Center for Health Technology (CACHET), the Innovation Fund Denmark, and the Novo Nordisk
Foundation. Parts of Research Package were developed in the iPDM-GO project, which
received funding from EIT Health. EIT Health is supported by the European Institute of
Innovation and Technology (EIT), a body of the European Union that receives support
from the European Union's Horizon Europe research and innovation program.
<!-- TODO: grant numbers, if any should be listed. -->
The funders had no role in the design of the software or in the writing of this paper.

# References
