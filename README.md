<p align="center">
  <img src=".github/assets/banner.svg" width="100%" alt="fixin Admin. The tools behind fixin: accounts, plans, engines and messages. Swift, SwiftUI for iPad and Mac, React on the web.">
</p>

<p align="center">
  <img alt="Swift and SwiftUI" src="https://img.shields.io/badge/Swift-SwiftUI-3E48DA?style=flat-square&logo=swift&logoColor=white">
  <img alt="Apple frameworks only, no third-party packages" src="https://img.shields.io/badge/dependencies-Apple%20frameworks%20only-3E48DA?style=flat-square">
  <img alt="Web admin in React 19 and TypeScript" src="https://img.shields.io/badge/web-React%2019%20%2B%20TypeScript-3E48DA?style=flat-square&logo=react&logoColor=white">
  <img alt="Runs on Mac, iPad and in the browser" src="https://img.shields.io/badge/runs%20on-Mac%20%C2%B7%20iPad%20%C2%B7%20browser-3E48DA?style=flat-square">
  <img alt="Internal tool, not distributed" src="https://img.shields.io/badge/internal%20tool-not%20distributed-24292F?style=flat-square">
</p>

fixin diagnoses repair problems from a photo, right on the phone. Behind that, someone has to check every engine before it ships, keep the repair guides in order, look after accounts and tell people when something changes. **fixin Admin is the set of in-house tools for that work.** Native apps for Mac and iPad handle the engine side: running engines on test photos, checking every model, packaging new engines and editing the repair-guide templates. An admin area inside fixin Web handles the people side: accounts, invitations, announcements, push notifications and site settings.

> [!NOTE]
> This is a presentation repo. fixin Admin is internal tooling that is never distributed to customers, and its source code is private. This page describes what it does and how it's built.

## What it does

**On the Mac and iPad**

- **Starts at a dashboard.** Live tiles show where each tool stands, such as how many models give exactly the labels their manifest declares or how much of the training checklist is ticked, and open that tool in one click.
- **Runs the engines on a test photo.** The bundled engine diagnoses a photo on the device itself. A benchmark runs every bundled model on the same photo so they can be compared.
- **Works through results in bulk.** Diagnose many photos at once, then go through them in a review queue: mark a result right or wrong, correct its label, add a note or accept a suggested label, one at a time or in bulk. Running counts show how many have been reviewed and relabeled.
- **Checks every model against its manifest.** The Model Outputs audit confirms that each of the 118 compiled Core ML model files emits exactly the labels its manifest declares.
- **Inspects and packages engines.** Open a model file to read its format, inputs and outputs, heads, release details and evaluation status, then package it for release. The inspector reopens the last session.
- **Keeps the training checklist.** One row per output label, ticked and annotated as work progresses, with filters, export and import. It replaced a hand-kept spreadsheet and syncs between the Mac and the iPad through iCloud.
- **Edits the repair-guide templates.** An in-place editor for the template library behind fixin's repair guides. On the Mac, quitting with unsaved edits asks first: Save All, Cancel or Discard.

**In fixin Web**

- **Accounts.** Search, create, edit and ban accounts, change an account's plan, invite people by email and manage invite codes. An overview opens with account counts and active alerts.
- **An audit log.** Read-only, searchable and exportable as CSV.
- **Messages.** Announcements to everyone or to chosen plans. Account notices by email, previewed exactly as they will arrive. Push notifications to iPhone and Android, with a live preview of who will get them and a history of past sends. An inbox for the contact form.
- **Engines for fixin Web.** Upload and manage model files, choose each plan's default engine, and try one photo on up to three engines side by side.
- **Site settings.** Show or hide pages and switch features on or off without a deploy.

## How it fits together

<p align="center">
  <img src=".github/assets/architecture.svg" width="100%" alt="Architecture diagram. Operator's tools: the Mac and iPad apps (SwiftUI, Apple frameworks only) and the admin area in fixin Web (React, in the browser). The Mac and iPad apps run the bundled Core ML engines on the device and check every model against its manifest; results go to a local review list of photos, predictions and corrected labels, and checked engines are packaged for the signed catalog that the fixin apps update from. The two native apps share a training checklist through iCloud. The web admin talks to the fixin API (TypeScript, Node.js, Express), which keeps accounts, plans and settings in PostgreSQL and files in S3, and sends push notifications to iPhone and Android and notices by email.">
</p>

The native apps own the engine side, where the work happens in Core ML and in files on disk. The web admin owns the people side, next to the API the fixin apps already use. The two overlap very little.

## Three surfaces

| | Surface | What it's for | Built with |
| :---: | --- | --- | --- |
| <img src=".github/assets/icon-mac.png" width="56" alt="fixin Admin for Mac icon: three slider controls between blue square brackets"> | **fixin Admin for Mac** | The original tool: engine checks and packaging, guide templates, the training checklist | SwiftUI and AppKit |
| <img src=".github/assets/icon-ipad.png" width="56" alt="fixin Admin for iPad icon: a white keyhole between blue square brackets"> | **fixin Admin for iPad** | A port of the Mac app with the same tools, reworked for touch, portrait and Stage Manager | SwiftUI and UIKit |
| | **Admin area in fixin Web** | Accounts, messages, engine defaults for the web and site settings | React and TypeScript |

## Engineering highlights

- **A careful port from Mac to iPad.** Files the two apps share are kept identical, with platform differences fenced in `#if os(macOS)` blocks. Files that exist only on the iPad say why they exist: folder access through the Files picker, a wrapping layout for portrait and Stage Manager widths, and saves flushed when the app goes to the background.
- **Apple frameworks only.** Neither native app uses a third-party package. That is about 28,000 lines of Swift on the Mac and about 31,500 on the iPad, built on SwiftUI, Core ML, Vision, ImageIO and CloudKit.
- **Swift concurrency on purpose.** Both apps run on the main actor by default and move heavy work off it explicitly with `@concurrent`. The comments record why: loading every model used to freeze the whole window, until that work moved off the main actor. Dashboard summaries are worked out concurrently.
- **Offline-first sync that always agrees.** The training checklist travels between Mac and iPad as one iCloud record of compressed JSON, about 22 KB against iCloud's 1 MB record limit. Merging is per row: the newest edit wins, an untick leaves a tombstone so an older tick can't come back, and exact ties break the same way on both devices. Both converge on the same checklist, whichever syncs first. Timestamps keep milliseconds, so edits made in the same second still order correctly.
- **Fast where it counts.** Photos are decoded off the main thread and downsampled with ImageIO to the size they're shown at. Model audits run once per session. The dashboard cards use flat fills instead of six live blurs: over that background they look the same and cost far less to draw.
- **Built not to surprise the operator.** Quitting with unsaved guide edits asks first. On iPad, auto-lock stays off while any long job runs, counted so the first job to finish doesn't switch it back on under the others. On the web, push sends are never retried automatically, so nobody gets the same notification twice; the email preview is the real email; and the audit log can't be edited.
- **One manifest, one set of labels.** The model, audit and checklist screens all read the same manifest, so every check speaks the same taxonomy.
- **The web admin on the fixin design system.** Its colour tokens match the Android app's brand colours exactly. Across its 20 pages there are 247 `aria-*` attributes and 41 `role` attributes, contact-form rows that were click-only are now keyboard-reachable buttons, and card links keep middle-click and open-in-new-tab.

## Tech stack

| | |
| --- | --- |
| **Mac app** | Swift, SwiftUI and AppKit; macOS 26.2 or later |
| **iPad app** | Swift, SwiftUI, UIKit and PhotosUI; iPadOS 27 or later, iPad only |
| **Apple frameworks** | Core ML, Vision, ImageIO, CloudKit, PDFKit, Accelerate, Combine |
| **Swift settings** | Approachable concurrency, main-actor default isolation, `@concurrent` for heavy work |
| **Web admin** | React 19, TypeScript, Vite, Tailwind CSS 4, wouter, TanStack Query, Radix and shadcn/ui, Lucide icons |
| **Backend** | The fixin API: TypeScript on Node.js and Express, Drizzle, PostgreSQL, AWS S3 |
| **Build** | Xcode with Xcode Cloud workflows; a pnpm workspace for the web |

## Selected code

A few short excerpts from the private source, trimmed in places. More in [samples/](samples/).

- Merging the training checklist per row, so Mac and iPad always agree ([`ChecklistMerge.swift`](samples/ChecklistMerge.swift))
- A wrapping SwiftUI Layout for narrow iPad widths ([`WrappingHStack.swift`](samples/WrappingHStack.swift))
- The dashboard card ([`DashboardTile.swift`](samples/DashboardTile.swift))
- Asking before quitting with unsaved edits ([`QuitGuard.swift`](samples/QuitGuard.swift))
- A routed card link that keeps middle-click and open-in-new-tab ([`PanelLink.tsx`](samples/PanelLink.tsx))

## More from fixin

| | |
| --- | --- |
| [fixin-showcase](https://github.com/AM-Solutions-LLC/fixin-showcase) | What fixin is and how it all fits together |
| [fixin-ios-showcase](https://github.com/AM-Solutions-LLC/fixin-ios-showcase) | fixin for iPhone and iPad |
| [fixin-android-showcase](https://github.com/AM-Solutions-LLC/fixin-android-showcase) | fixin for Android |
| [fixin-core-showcase](https://github.com/AM-Solutions-LLC/fixin-core-showcase) | fixin Core for Windows |
| [fixin-web-showcase](https://github.com/AM-Solutions-LLC/fixin-web-showcase) | fixin Web and the API the apps share |
| [fixin-engines-showcase](https://github.com/AM-Solutions-LLC/fixin-engines-showcase) | The on-device diagnosis engines |
| [fixin-simulators-showcase](https://github.com/AM-Solutions-LLC/fixin-simulators-showcase) | A software car for testing fixin without leaving the desk |

---

<sub>© 2026 AM Solutions, LLC, Seattle, WA. All rights reserved. fixin Admin's source code is not public, and the text and images in this repository may not be reused without permission; see <a href="LICENSE">LICENSE</a>. Apple, Mac, iPad, iPhone, iCloud, Android and the other product names here are trademarks of their owners.</sub>
