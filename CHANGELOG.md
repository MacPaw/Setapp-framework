## [5.6.0] - 2026-12-11

### New
* [SetappAI] Added a decisions API — `setappAI.decisions.create(parameters:timeoutInterval:)`. Ask a decision model (such as `typesafe/jev-1.13` or `liquid/d1.1`) yes-or-no, choice, and score questions about a given state, and get back the answers along with their probabilities. The SetappAI sample app shows this in a new Decisions section.
* [SetappAI] Added a web search API — `setappAI.webSearch.search(parameters:timeoutInterval:)`. Search the web with a search model (such as `exa/exa` or `brave/brave`) and get the provider's response. Provider options and the response are open JSON, so new providers and models work without a Setapp Framework update. The SetappAI sample app shows this in a new Web Search section.

### Updated
* [Distribution] CocoaPods support has been dropped — `Setapp.podspec` is removed, and new versions are no longer published to CocoaPods trunk. Use Swift Package Manager, Carthage, or manual integration instead.
* [macOS, Mac Catalyst] Apps signed with the `com.apple.security.cs.disable-library-validation` entitlement now pass the integrity check and can bundle third-party dylibs.
* [macOS, Mac Catalyst] The integrity check at launch now fails release builds that lack the hardened runtime or a team identifier.
* [macOS, Mac Catalyst] Debug builds must be signed with a development team — ad-hoc ("Sign to Run Locally") builds now quit at launch.
* [macOS, Mac Catalyst] An app that bundles the Setapp Framework but never starts it now quits with the integrity alert at launch.
* [macOS, Mac Catalyst] `requestPendingUpdate` and `applyPendingUpdate` now fail with a new `SetappUpdateError`, whose `code` tells a missing write permission apart from other failures. The original Setapp error is still available under `NSUnderlyingErrorKey`.
* [Electron] The sample app now uses Electron 45, electron-builder 26, and Electron Forge 8, and requires macOS 13 and Node.js 22.22.2+, 24.15+, or 26+. The Node.js wrapper no longer installs `rimraf` for consumers.

### Fixed
* [iOS] Logs and returned network errors no longer contain the activation token, and log files written by earlier versions are removed once at launch.
* [iOS] `SetappSubscription.isActive` now correctly turns `false` once a subscription has expired — including offline and in app extensions. `start(with:)` publishes the subscription right away, and the Setapp Framework renews the license a few days before it expires, so extensions sharing a keychain access group with the app pick up the renewed license too.
* [iOS] Resetting Setapp from the diagnostics menu or with `SetappManager.reset()` now deletes only the Setapp Framework's own keychain items, keeping your app's data intact.
* [SetappAI] Responses no longer fail to decode when a reasoning item comes without `summary`. Image and file inputs now keep `image_url`, `file_id`, and `file_url`, and responses keep `previous_response_id` after decoding.
* [macOS, Mac Catalyst] Integrity checks are now faster and more reliable — the Setapp Framework no longer hashes every loaded library at launch, trusts Apple libraries via Apple's root certificate, and reports a library with a broken or ad-hoc signature immediately.
* [macOS, Mac Catalyst] The Setapp Framework now verifies the Setapp Agent's code signature before communicating with it, and reports a rejected Agent immediately instead of after a timeout.

## [5.5.6] - 2026-11-10

### Fixed
* [Mac Catalyst] Mac Catalyst apps no longer show the Local Network permission prompt on macOS 15 and later.
* [macOS, iOS] Debug and test runs from Xcode no longer fail the Setapp Framework's integrity check.

## [5.5.5] - 2026-10-30

### Fixed
* [macOS, iOS] A few behind-the-scenes improvements to keep things running smoothly.

## [5.5.4] - 2026-10-23

### New
* [SetappAI] Added v2 audio transcription — `setappAI.audio.transcribeV2(parameters:timeoutInterval:)` and its siblings. You can now transcribe audio using OpenAI and ElevenLabs models, pass a source URL instead of raw audio, and stream results as they come in. The v1 transcription methods are deprecated and will be removed around November 20, 2026.
* [SetappAI] Added v2 video generation — `setappAI.videos.generateV2(parameters:timeoutInterval:)`, `retrieveV2(videoID:timeoutInterval:)`, and `contentV2(videoID:timeoutInterval:)`. You can now generate video with models from several providers, with each model's options available in `SetappAIAPI.Model.params` and raw values in `params.raw`. The v1 video methods are deprecated and will be removed around November 20, 2026.
* [macOS] The startup integrity check now fails for non-Electron apps signed with the `com.apple.security.cs.disable-library-validation` entitlement. This closes a gap that could let a tampered app pass the check.

### Updated
* [macOS] `LicenseValidationStatus` is no longer exposed in the generated `Setapp-Swift.h` header. If your Objective-C code references it there, update it accordingly.

## [5.5.3] - 2026-10-15

### Fixed
* [iOS] App activation via QR code now works on the first scan after a reinstall. Previously, it could require scanning the QR code more than once.

## [5.5.2] - 2026-10-12

### New
* [SetappAI] Added text-to-speech to the audio API — `setappAI.audio.voices(parameters:)` lists the available voices, and `setappAI.audio.speech(parameters:)` streams synthesized speech.

## [5.5.1] - 2026-09-29

### New
* [SetappAI] Added a links API — `setappAI.links.purchaseURL(clientID:returnURL:)`. It lets you pass a return URL so the user comes back to your app after completing the AI credit purchase.

### Fixed
* [SetappAI] Fixed video generation errors from Vertex AI (Veo) models. The provider's error message and numeric error code were previously lost during decoding and are now correctly passed through.

## [5.5.0] - 2026-09-16

### New
* Added `requestPendingUpdate(completionHandler:)` and `applyPendingUpdate(completionHandler:)` on macOS. Your app can now check whether Setapp has a newer version ready to install and trigger the update on its own schedule — without waiting for the user to update manually.

## [5.4.0] - 2026-09-10

### New
* [SetappAI] Added a links API — `setappAI.links.all()` returns all web pages the AI service directs users to, and `setappAI.links.purchaseURL()` returns the credits purchase page directly. No authorization required, so it works even for users without an active subscription.
* Added `openWithAuth(url:)` on iOS and macOS. It opens a Setapp URL with the user already signed in on the web, so they don't need to authenticate again mid-flow. Only Setapp URLs are accepted.

### Updated
* **Breaking change:** `SetappError.ErrorCode` cases `.blocked` and `.blockedAfterTrial` have been replaced with `.inactiveLicense` and `.trialAlreadyUsed`, and their numeric codes have changed from 1708/1709 to 1710/1711. Code that handles them by name won't compile until you update it. Code that compares the old numeric codes will still build but silently stop matching. The Setapp Framework will still show its default alerts either way.
* [SetappAI] On macOS, the credits purchase page now opens with the user already signed in — previously, users had to sign in manually before they could buy credits.

### Fixed
* Fixed integrity checks that could incorrectly fail for a valid app due to a single Mach-O header flag being misread as a sign of tampering.
* [iOS] Fixed an issue where the AI vendor token was not cleared when the user switched accounts, which could leave the previous user's token active.

## [5.3.6] - 2026-08-14

### New
* Credit balances are now cached — repeated calls to `setappAI.credits.balances()` no longer send a network request every time. Use `setappAI.credits.balances(forceUpdate: true)` when you need the latest balance from the server.

### Updated
* The `scope` argument has been removed from `requestAuthorizationCode` — the Setapp Framework now handles the `application.access` scope automatically. The `VendorAuthorizationScope` and `SCVendorAppScope` types are no longer public, so update your calls to `requestAuthorizationCode(clientID:completionHandler:)`.

## [5.3.4] - 2026-08-07

### Updated
* [SetappAI] The Buy Credits prompt now can take users directly to the credits purchase page.

### Fixed
* [Electron] Fixed integrity checks that could fail in Electron apps if the Setapp Frameworks was statically linked into the `.node` addon.

## [5.3.3] - 2026-07-23

### New
* [SetappAI] Added a new credits API — `setappAI.credits.balances()`. It allows you to check a user’s remaining AI credit balance and display it in your app.

### Fixed
* [macCatalyst] Fixed a crash on launch that could affect Mac Catalyst apps running on macOS 15 and earlier.

## [5.3.2] - 2026-06-24

### Updated
* [SetappAI] The model/info endpoint now returns context window information for each available model.

### Fixed
* Some apps using the Setapp AI Swift SDK could trigger a macOS keychain password prompt — an "[App] wants to use your confidential information stored in setapp-auth" dialog. This prompt is no longer shown.
* Fixed streaming failures that could occur with Gemini and Anthropic responses when certain optional fields were missing from the response.

## [5.3.1] - 2026-06-10

### Fixed
* [SetappAI] Fixed an issue where the AI Image Edit API was inaccessible due to a missing public initializer in `SetappAIAPI.Images.Edit.Parameters`. You can now call it as expected.
* Updated Setapp logo in the Setapp Framework pop-up alerts for iOS apps.

## [5.3.0] - 2026-05-27

### New
* [SetappAI] Apps can now generate video clips from text prompts.

## [5.2.1] - 2026-04-28

### New

### Updated
* [Setapp Mobile] Removed the activation code and public method previously used for Setapp Mobile apps. This completes the Setapp Mobile sunset and cleans up the remaining legacy code from the Setapp Framework.

### Fixed
* [SetappAI] Fixed SSE event parsing errors for optional fields sequenceNumber and logprobs when using Anthropic models. The issue caused text streaming to fail entirely, making the model appear non-functional to users.

## [5.2.0] - 2026-04-22

### New
* Setapp AI API now supports audio transcription capability.

### Fixed
* [SetappAI] Fixed issue where multiple simultaneous errors would show multiple error dialogs - now only one dialog is shown per error type.
* [SetappAI] Fixed issue where `.propagate` error handling mode was ignored, causing errors to always show UI dialogs.

## [5.1.0] - 2026-04-09

### New
* Setapp AI API now supports AI image generation and editing. (Image streaming isn't available yet.)

### Updated
* [Electron] Added support for the Electron Forge build system in the sample app, alongside the existing electron-builder setup.

### Fixed
* [iOS] Fixed an issue with an incorrect resource bundle type that caused warnings during App Store uploads.

### New
* [Electron] Added Electron Forge build system support for the sample app alongside the existing electron-builder setup.

## [5.0.1] - 2026-02-26

### Updated
* Finalized Setapp AI API, providing a stable interface for integrating AI capabilities into your apps.

## [5.0.0] - 2026-02-16

### New
* Introduced new Setapp AI API to support the next generation of AI features. Stay tuned for upcoming improvements.

## [4.3.5] - 2025-12-09

### Fixed
* Fixed a rare issue where a developer app might crash while checking the internet connection.

## [4.3.4] - 2025-10-20

### Fixed
* [iOS] Fixed an issue with data migration to the application support folder, where the migration tool mistakenly removed the old directory in some cases.


## [4.3.3] - 2025-09-09

### Updated
* [iOS] Setapp-generated data, such as usage reports, is now stored in the Application Support folder. This prevents internal data from appearing in the Files folder.

### Fixed
*  [iOS] In some cases, after you activated Setapp subscription for an app and later opened it, the activation could unexpectedly reset. This update includes a more robust fix than the one introduced in version 4.3.2.


## [4.3.2] - 2025-08-20

### Fixed
* [macOS] Implemented changes that should prevent occasional crashes when connecting to the Setapp Agent.
* [iOS] In some cases, after you activated Setapp and later opened the app, the activation could unexpectedly reset. We’ve addressed this issue, and it shouldn’t happen again.

## [4.3.1] - 2025-07-14

### Updated
* [macOS] Email sharing cooldown logic is now handled by the Setapp Agent.

### Fixed
* [macOS] Fixed double error presentation for apps that have agent.

## [4.3.0] - 2025-05-09

### New
* [iOS] Added support for distribution via Setapp Mobile with a new `start(_:_:)` method for providing `SetappConfiguration`.
* [iOS] Added `SetappManager.isDistributedViaSetapp(_:)` utility API to determine if the app is distributed via Setapp Mobile.
* [iOS] Setapp Framework can now present permanent messages (activation prompts or issue messages), currently only used when distributed via Setapp Mobile.
* [iOS] Introduced app extensions usage reporting.
* Added `SetappManager.shared.requestPurchaseType(_:)` API to determine the app license type.

### Updated
* [iOS] Enhanced Setapp message alerts with new `isDismissable` and `onDismiss` properties.
* [iOS] Improved `SetappManager` startup process.

### Fixed
* [iOS] Fixed Setapp message options to remain up-to-date when presenting new messages.
* [iOS] Fixed "no common ancestor" crash.
* [Electron] Added x86_64 architecture support to the node.


## [4.2.3] - 2025-04-01

### Fixed
* Integration via CocoaPods won’t require manual workaround.
* Add PRODUCT_MODULE_NAME folder for headers to resolve issue when project depends on several xcframeworks.


## [4.2.2] - 2024-10-17

### Fixed
* [Electron] Fixed a crash on app launch on x86_64 architecture.


## [4.2.1] - 2024-07-31

### Fixed
* [iOS] Fixed a layout issue for Setapp alerts that sometimes caused app crashes.


## [4.2.0] - 2024-01-23

### Updated
* Under the hood improvements.

### Fixed
* [Electron] Correct types for TypeScript.


## [4.1.0] - 2023-12-07

### Updated
* reCAPTCHA sheet can be dismissed in QR Code Generator.
* Under the hood improvements.
* `README.md` file was updated.

### Fixed
* reCAPTCHA sheet layout in QR Code Generator.


## [4.0.2] - 2023-11-13

### Fixed
* [Electron] `npm install` and `yarn install` now work correctly.


## [4.0.0] - 2023-10-18

### Updated
* Setapp Framework is now built using Xcode 15.
* [iOS] The minimum iOS version supported by Setapp Framework has been increased to `12.0`.

### Fixed
* Sample apps that use CocoPods were updated to address a build issue when using Xcode 15.


## [3.5.0] - 2023-10-11

### New
* [iOS] In order to stay aligned with Apple's latest updates on privacy, we've added a Privacy Manifest. It records the types of data collected by Setapp Framework, and the required reasons APIs. It's stored in the resources bundle (since adding privacy manifests to XCFrameworks with binary libraries currently is not supported) and will be used when generating a privacy report for your app.

### Updated
* In order to stay aligned with the latest updates from Apple, `Setapp.xcframework` is now signed starting from this version. This enhancement should improve security and avoid warnings in Xcode 15.


## [3.4.1] - 2023-09-18

### Fixed
* [iOS] Fixed a layout issue for Setapp alerts. It appeared at compiling with Xcode 15 for iOS 17.

### Updated
* Missing linker flags added to Sample apps.


## [3.4.0] - 2023-08-22

### Updated
* [Electron] Support TypeScript.
* [Electron] Update Node.js version.
* [Electron] Discontinued support for Node.js versions: 14, 15, 17, 19 (supported versions: 16, 18, and all versions >=20).

### Fixed
* `NSError` initialization warning.


## [3.3.0] - 2023-05-22

### New
* Add `openAI` auth scope that allows to make requests through Setapp servers to AI platforms such as OpenAI.


## [3.2.1] - 2023-04-26

### Fixed
* Xcode 14.2 (and older) compatibility.


## [3.2.0] - 2023-04-20

### Updated
* We fully updated a set of sample apps. They are now available for all the test cases. In particular, you can find sample apps for the iOS and macOS platforms; Swift and Objective-C languages; UIKit, AppKit, Mac Catalyst, and SwiftUI interfaces; SPM, CocoaPods, or manual integrations.
* We updated icons for sample apps so that they have dark backgrounds now.

### Fixed
* [iOS] When a user activated an iOS app, the notification on activation sometimes did not fit the screen size. We worked on layout issues and fixed them.
* [iOS] Previously we didn’t handle the blocked subscription case for iOS apps, so we couldn’t explain to users precisely why they could not activate via Setapp. Now we handle this case, and the users know they have blocked subscriptions.
* [iOS] Users with Setapp subscriptions were signed in via Setapp even after app reinstallation. We fixed this, and now they must re-activate the app.
* The Electron sample app on Apple Silicon Macs now works smoothly.
* There was an error in the Setapp Framework integration via CocoaPods, and it’s now fixed.
* Stability improvements.


## [3.1.2] - 2022-12-27

### Fixed
* [iOS] SPM warnings.
* [Electron] Error while building on Apple Silicon Macs.


## [3.1.1] - 2022-12-23

### Fixed
* [iOS] Resources bundle integration via SPM.


## [3.1.0] - 2022-12-23

### New
* [iOS] Diagnostics menu.

### Updated
* [iOS] Use app display name in activation alerts.

### Fixed
* [iOS] Public key custom name.
* [iOS] SPM warnings.
* Xcode 13 compatibility.


## [3.0.2] - 2022-09-28

### New
* Activation link options in QR Code Generator.

### Fixed
* Fixed posiible crash when chacking if it's Setapp background session identifier. Deprecated instance method `isSetappBackgroundSessionIdentifier` and added a new class method with the same name.
* Skip running background URL session tasks when checkng SwiftUI in preview mode.
* Fixed fallback URL in QR Code Generator.


## [3.0.1] - 2022-09-12

### Fixed
* [iOS] Resources bundle destribution fix.

## [3.0.0] - 2022-09-09

### New
* [iOS] Support activation type and fallback URL.
* [iOS] New alerts UI in iOS framework.
* License updaded

#### Boring stuff
* Migrate tests to Anka pool.
* Support of resource bundles
* Bundle distribution via SPM and Cocoapods
* Resource bundle CI build
* Fix Xcode 14 warnings and even more warnings (#SET-2167).

## [2.0.7] - 2022-09-02

### New
* [macOS] Drag and Drop QR code in QR Code Generator (e.g. to iOS Simulator).

### Fixed
* [iOS] Activation issues for various scenarios.
* [iOS] Subscription update via KVO.


## [2.0.6] - 2022-07-13

### Updated
* Rename node package from `setapp-framework` to `@setapp/framewrok-wrapper`.


## [2.0.5] - 2022-07-12

### New
* Node.js wrapper & Electron app sample.

### Updated
* [macOS] New localizations (uk, pl, nl, zh-Hans, ja, ko).

### Fixed
* [macOS] Crash when framework was trying to present an error dialog.


## [2.0.4] - 2022-06-10

### New
* Add integartion samples.

### Changed
* Catalyst API became akin to iOS API.

### Fixed
* [macOS] Setapp Desktop app search issues in rare cases.
* Cocoapods integration for Objective-C projects with macOS target lower than 10.15.


## [2.0.3] - 2022-05-13

### Changed
* Added missing part about observing Setapp Subscription changes on iOS platform to docs.
* Extended documentation of manual Setapp Framework integration steps.
* Changed default branch to `main`.

### Fixed
* Improved CocoaPods integration - no need to modify `SWIFT_INCLUDE_PATHS` anymore.


## [2.0.2] - 2022-04-19

### Changed
* Improved CocoaPods integration - no need to modify `OTHER_LDFLAGS` anymore.

### Fixed
* [macOS] Setapp Desktop app version recognition.
* [macOS] `showReleaseNotesWindowIfNeeded`, `showReleaseNotesWindow`, `reportUsageEvent:`, and `askUserToShareEmail` methods are now available in Objective-C.


## [2.0.1] - 2022-04-14

### New
* macOS apps support.

### Changed
* Improved license storage on iOS platform.


## [2.0.0]

### New
* Catalyst apps support.


## [0.2.1] - 2021-05-20

### Changed
* Removed `.applicationUsageReporting` vendor authentication scope.


## [0.2.0] - 2021-05-18

### New
* New method `requestAuthorizationCode(...)`. Use it to obtain an authorization code for further communication with Vendor API. See the [docs](https://docs.setapp.com/docs/integrating-the-ios-framework#request-authorization-code-to-access-the-setapp-server) for more info and usage examples.


## [0.1.0] - 2020-12-23

### ⚠️ Breaking
This release contains some breaking API changes. See the New and Changed sections below for details.

### New
* Added completion handlers to the `open` methods. Now, you can get a callback when the Setapp subscription state is resolved.
* Added new `viewController(for:)` method that returns a simple view controller with the result of resolving a Setapp subscription state.

### Changed
* Logs: moved log level and handles from the instance to the class level.


## [0.0.4] - 2020-11-06

### ⚠️ Breaking
* CocoaPods: To support the use of the Simulator on Macs with Apple Silicon, we’ve changed the source binary format from the universal binary (fat) framework to XCFramework. To work with the latest Framework format, you need CocoaPods version 1.9 or later and Xcode version 11.0 or later.

### New
* Apple Silicon support.

### Changed
* Removed default parameter values in the `SetappConfiguration.init` method.
* Logs: added metadata output on error.


## [0.0.3] - 2020-07-22

### New
* The `SetappManager` class now has the explicit `start` method.
​
### Fixed
* In rare cases, the iOS app wasn’t activated for Setapp members even if the Framework configuration was correct and the testing went fine. The problem was related with the Framework handling responses from the Setapp system under specific circumstances. Now, in the same situations, the Framework is more stable and the app gets activated.
​
### Deprecated
* The `SetappManager.configuration` property setter has been deprecated. Use the new `start` method instead.


## [0.0.2] - 2020-07-10

### Changed
* Lowered the minimum supported iOS version to 10.0 (from 10.3).
* Added more logs, so you will know that everything is OK with the Framework setup.
* Slightly improved the subscription handling process. Nothing fancy.

### Fixed
* Fixed iOS Simulator support (Swift header file 😳).


## [0.0.1] - 2020-06-12

Initial release.
