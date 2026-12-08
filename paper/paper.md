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
    # orcid: TODO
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
    name: Department of Applied Mathematics and Computer Science (DTU Compute), Technical University of Denmark, Denmark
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

Many health studies now use smartphones to collect data directly from participants.
Before taking part, participants must be informed about the study and give their
consent. For a study that collects data from the phone's sensors, they must also grant
the app access to, for example, location, Bluetooth, or health data. During the study,
they often answer questionnaires about their mood, symptoms, or quality of life.
Research Package is an open-source software library for building these
parts of research apps, and for extending them:

- **Informed consent**, with a visual consent flow, a review of the consent document,
  and a signature.
- **Permissions**, which the consent flow asks for while the participant reads why the
  study needs them.
- **Surveys** with many types of questions, such as multiple choice, sliders, images,
  dates, and free text, and branching between questions.
- **Localization** of both consent and survey texts into the participant's language.
- **Extensibility**, so that new types of steps and tasks, such as cognitive tests,
  can be added and used together with the built-in ones.

The answers are collected in a structured format that can be stored and analysed.

Research Package is written in Dart for the Flutter framework [@flutter]. A study app
built with it runs on both Android and iOS from the same source code. Its design
follows Apple's ResearchKit [@researchkit], which established the core concepts for
consent and surveys in research apps on iOS. Research Package is part of the
Copenhagen Research Platform (CARP) at the Technical University of Denmark, together
with the CARP Mobile Sensing framework [@bardram2020carp; @bardram2022patterns]. It has
been published on pub.dev since 2019, with more than 80 releases, and is documented at
docs.carp.dk [@rpdocs].

# Statement of need

Mobile health studies, such as digital phenotyping, ecological momentary assessment,
and the collection of patient-reported outcomes, start with onboarding: participants
must give informed consent and, if the study uses the phone's sensors, grant the
permissions it needs. After that, the study collects self-reports repeatedly over time.
Researchers usually need to recruit participants regardless of which smartphone they
use, which means building their study app for both iOS and Android. Building it twice
doubles the work, and the same questionnaire may then look and behave differently
depending on the participant's phone, which is a potential source of measurement bias.

Onboarding raises further problems that each study team would otherwise have to solve
on its own. Permission requests should be shown in the context that explains them,
and Apple's guidelines require that a screen which explains a permission request does
not let the user leave without seeing the system's permission dialog. Multi-site and
international studies need the same consent texts and questionnaires in several
languages, often with grammatical rules such as plurals.

Research Package addresses these needs with a single, cross-platform implementation
in which consent, permissions, surveys, and localization work together. Because
consent flows, surveys, and results can be converted to and from JSON, a study can
define its surveys on a server, change them without releasing a new version of the
app, and upload the results for analysis.
Validated instruments, such as the WHO-5 Well-Being Index [@topp2015who5], can be
implemented as reusable task definitions.

Studies often also need tasks that no general-purpose library can foresee, such as
cognitive tests, motor tasks, or clinical examinations, which are specific to a
domain or even to a single study. A central design goal of Research Package is
therefore to be an extensible software framework rather than a fixed set of
features. Developers can add their own types of steps and tasks, which run in the
same flow as the built-in consent and survey steps, and whose results are collected
and serialized in the same way. This lets a study combine consent, questionnaires,
and domain-specific tasks in a single app, and lets research groups build and share
libraries of new tasks on top of Research Package.

The target audience is research software engineers and app developers who build
mobile health study apps, and teams who build research platforms on Flutter.

# State of the field

ResearchKit [@researchkit] is the reference framework for consent and surveys in
research apps, but it runs only on iOS. ResearchStack [@researchstack] brought the
same concepts to Android, but has seen little development in recent years. Using both
means maintaining two separate apps, and neither can be used from a cross-platform
framework such as Flutter.

Several mobile health platforms, such as RADAR-base [@ranjan2019radar] and Beiwe
[@torous2016beiwe], include questionnaires in their own participant apps. These
questionnaire features are part of each platform and depend on its server, so they
cannot be reused as a library in another app.

In the Flutter ecosystem, SurveyKit [@surveykit] also offers surveys inspired by
ResearchKit. It focuses on surveys and does not cover informed consent or the
permissions asked for during onboarding, and was first released in 2021, two years
after Research Package.

Research Package was built as a new library rather than as a Flutter wrapper around
ResearchKit and ResearchStack. A pure Dart implementation gives identical behaviour
and appearance on both platforms, without a native code path for each, and new types
of steps can be written once, in Dart. Moreover, JSON serialization of tasks and
results has been part of Research Package's design from the start, whereas
ResearchKit only made this a public feature in version 3.4 in 2026 [@researchkit].

# Software design

## Model and user interface

Research Package separates a **model** from a **user interface**
(\autoref{fig:architecture}). The model mirrors ResearchKit's main concepts:

- A **task** (`RPTask`) is a sequence of steps. An `RPOrderedTask` presents its steps
  in a fixed order. An `RPNavigableOrderedTask` adds navigation rules, which can jump
  to another step depending on an answer, go to a fixed next step, or keep only the
  steps that match the participant's choices.
- A **step** (`RPStep`) is one screen, such as an instruction, a question, a form with
  several questions, or one of the two consent steps.
- An **answer format** (`RPAnswerFormat`) defines how a question is answered. The
  formats are choice (single or multiple), image choice, integer, decimal, slider,
  text, and date and time.
- A **result** (`RPTaskResult`) holds one result for each step, including the answers,
  timestamps, a consent signature, and the status of each permission asked for.

All model and result classes can be serialized to and from JSON, including
subclasses, using the carp_serializable package [@carpserializable].
The user interface is a single Flutter widget, `RPUITask`, which shows a task one step
at a time and returns the collected `RPTaskResult` to the app through the `onSubmit`
and `onCancel` callbacks.

![The architecture of Research Package. The app or a study server provides the task
definition, translations, and a permission requester. `RPUITask` shows the steps of a
task through the widgets that the steps provide, and returns an `RPTaskResult` to the
app. New types of steps and tasks are added by subclassing, as in Cognition Package
and the Neuropathy Tracker.\label{fig:architecture}](architecture.png){ width=100% }

## OS permissions

Special-purpose consent sections can explain what data an app is collecting from the phone and hence which operating system permissions it needs, such as location, Bluetooth, microphone, or access to health data. The consent step asks for each permission when the participant moves on
from the section that explains it. A denial is recorded but does not block the
consent flow; the app reads the recorded statuses to know what it may collect. The
navigation of a consent flow follows Apple's guidelines: there is no close button,
and the participant cannot go back past a section until its permissions have been
asked for.

The actual request is made by the app. When the app uses Research Package, it
provides a permission requester: a callback function that asks the operating system
for a given permission and returns its status. Research Package calls this function
at the right point in the consent flow. In this way, Research Package decides *when*
to ask, and the app decides *how*. As a result, Research Package is free of platform
plugins, and each app includes only the permissions it actually uses.

## Localization

Every text in a task, such as a question, a choice, or a consent
section, can be a translation key. Translations are JSON files, one for each language,
and can use nested keys, placeholders, and plural forms based on the language's
plural rules. The package's own texts, such as button labels, are built in for seven
languages. The app's translations are loaded after them and can override them.
Translations can be loaded from the app's assets or from other sources, for example
a study server, and reloaded at runtime.

## Extensions

Research Package is designed as a framework that can be extended
with new types of tasks and steps. Each step class provides its own Flutter widget,
so `RPUITask` can show any step without knowing its type in advance. A new type of
step is made by subclassing `RPStep`, or `RPActivityStep` for interactive tasks that
produce their own results, and providing a widget for it. Once the new class is
registered for JSON serialization, it can be used in task definitions and results
like the built-in steps. Similarly, new navigation behaviour can be added by
subclassing `RPTask`. The Research impact statement describes libraries that have
been built in this way.

# Research impact statement

Research Package has had impact both as a ready-made library for consent and survey
flows, in CARP's own apps and in those of other research groups, and as a foundation
for building new, domain-specific tasks.

## Use in CARP apps

All mobile health apps built on CARP use Research Package's
existing tasks, steps, and answer formats as they are. In these apps, CARP Survey
Package [@carpsurveypackage] lets CARP Mobile Sensing schedule Research Package tasks
as part of a study and store their results together with the sensor data. For example, DiaFocus
[@bardram2023diafocus], an app for people with type 2 diabetes, uses Research Package
for informed consent and for a range of diabetes-related questionnaires. mCardia
[@kumar2022mcardia], an app for screening for heart arrhythmia, uses it for informed
consent, and the EFT app [@persson2024eft] uses it for micro-interventions based on
episodic future thinking. The general-purpose CARP Studies app [@bardram2025cams] uses
it for onboarding, consent, and surveys in digital phenotyping studies.

## Use by other research groups

Research groups outside CARP have also used Research Package extensively, and have
implemented many standardized questionnaires as Research Package tasks. Examples are
m-Path Sense [@niemeijer2023mpathsense] at KU Leuven, which combines experience
sampling with mobile sensing, and the mQoL Lab platform [@berrocal2020mqol] for
quality-of-life studies at the University of Geneva. As of December 2026, Research
Package has about 1,700 downloads a month on pub.dev, and a search of public GitHub
repositories found more than ten open-source projects from other groups that depend
on it.

## Domain-specific tasks

Research Package can be extended with new types of steps
through its `RPActivityStep` class. Cognition Package [@cognitionpackage] uses this to
provide 14 cognitive tests, covering attention, memory, motor speed, and executive
function, which can be combined with questionnaires and consent in a single task. The
Neuropathy Tracker [@bardram2025neuropathy] uses the same mechanism for a
self-administered neurological examination at home: the examination's steps are
custom activity steps that run in Research Package's step-by-step flow.

# AI usage disclosure

Generative AI tools were used in the development of Research Package and in the
preparation of this paper:

- **GitHub Copilot** was used in 2025 to translate the titles of the consent section
  types into the built-in languages.
  <!-- TODO: Copilot model/version, if known. -->
- **Claude Code** (Anthropic), with the Claude Opus 5.5 model, was used in December
  2026 to fix failing tests, set up continuous integration and code formatting, write
  the community guidelines and the citation file, and update documentation links. It
  was also used to draft and edit this paper, and to check its references against
  Crossref.
<!-- TODO: any other AI use, e.g. in the code for version 4.0 or in the documentation
     at docs.carp.dk? -->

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
<!-- TODO: confirm the statement about the funders' role. -->

# References
