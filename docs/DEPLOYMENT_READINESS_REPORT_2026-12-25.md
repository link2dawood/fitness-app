# Fitness Pro Deployment Readiness Report

Date: 2026-12-25  
Scope: repository configuration, Flutter source, Android/iOS/web release configuration, Supabase migrations, tests, and existing build artifacts.

## Executive result

**Status: NOT READY FOR PRODUCTION DEPLOYMENT.**

Platform identifiers and Firebase configuration are aligned. Both mobile platforms have AdMob registrations and production banner IDs. Store linking, ad review, signing and release testing remain open.

## Findings

### P0 — Must fix before any store submission

#### 1. Platform and Firebase identities aligned

Android, iOS, macOS and Linux now use `com.forge.fitness`. Windows resource metadata uses Fitness Pro. The Firebase project retains the original apps and now has a matching Apple registration. Android uses its existing matching registration.

Firebase SDK settings matched the local app IDs and keys. Four settings version tests passed. Verify Analytics on devices, Apple signing and AdMob separately. Existing Apple installations using the previous bundle ID will be separate apps.

#### 2. AdMob configured, store review pending

The Android app ID and active FORGE Banner matched the signed-in account. AdMob showed limited serving pending a store link and review. The new iOS app is registered under the name `com.forge.fitness` as unlisted. Its name alone does not verify an App Store listing. The iOS plist and banner now use the issued IDs. Debug and profile builds use test banners.

Link the correct listings when available, complete review, verify privacy and consent handling, and test banner loading on devices using test ads.

#### 3. Android local signing verified, store access and Apple signing pending

Run `./run-app.cmd aab` from PowerShell, then `./tool/verify_android_bundle.ps1`. The new 204.5 MB release bundle and previous APK use the same local upload certificate, valid until May 5, 2054. Keep a secure backup of the original upload key and passwords outside Git. The verifier rejected a mismatched fingerprint. Jarsigner verified the signature with warnings about the self-signed certificate, timestamp and differences between JarFile and JarInputStream. Play acceptance remains untested.

Bundle SHA-256 `3FB57738955D021F97590CE9E960E522D6C00CD3C2D2B786A2D2716987E3232B`. Compare the upload certificate SHA-256 in the intended Play Console account using the verifier's `-UploadSha256` option. The initial account opened developer signup.

On macOS, copy `ios/Flutter/Signing.xcconfig.example` to `ios/Flutter/Signing.xcconfig` and supply the verified Apple team ID. Check provisioning for com.forge.fitness, App Store Connect permissions and a distribution archive in Xcode. No Apple signing was performed on Windows.

### P1 — Must fix before public launch

#### 4. Environment handling is local-only and not a release pipeline

`lib/main.dart` and `lib/core/supabase/supabase_service.dart` use compile-time `String.fromEnvironment` values. The `.env` file is ignored by Git and is only parsed by the Windows-only `run-app.cmd` helper. A clean build, CI runner, or non-Windows release process must explicitly provide the Dart defines.

The local `.env` contains Supabase, Sentry, Clarity, and database connection details. It is not tracked according to `git ls-files`, but it must still be rotated if it has ever been shared or committed elsewhere. Do not put a Supabase secret/service-role key in a client build.

Add a documented, platform-neutral release process using a secret manager/CI variables and validate that production builds contain the intended production values.

#### 5. No CI workflow or automated release gate is present

No `.github` or `.codemagic` workflow files were found. There is therefore no repository-enforced gate for analysis, tests, Android release builds, iOS builds, dependency auditing, or artifact signing.

At minimum, add CI jobs for `flutter analyze`, `flutter test`, Android release/AAB build, and a macOS-hosted iOS archive job if iOS is a launch target.

#### 6. Branding and metadata still contain template values

The following still use Flutter template content:

- `pubspec.yaml:2`: `A new Flutter project.`
- `web/index.html:21`: `A new Flutter project.`
- `web/manifest.json:8`: `A new Flutter project.`
- `web/manifest.json` uses the default blue theme/background values.

Replace these with the final product name, description, URLs, support/privacy links, and final icons before web or store distribution.

#### 7. Versioning is still the initial release value

`pubspec.yaml:11` is `1.0.0+1`. Confirm that this is the intended public version and that the build number is incremented for every submitted Android/iOS artifact. Establish a release versioning policy before launch.

### P2 — Strongly recommended before launch

#### 8. Bundle size measured, device performance pending

Google bundletool 1.18.3 validated the signed 1.0.0+1 bundle recorded in issue 3. The AAB is 214,401,249 bytes (204.47 MiB). Local download estimates across 21 ABI and density combinations are 157.37–157.99 MB. These estimates use locally generated debug-signed split APKs for sizing only. The release AAB hash was unchanged. Actual Play delivery and installed storage remain unmeasured.

| ABI | Estimated compressed download, decimal MB |
| --- | ---: |
| armeabi-v7a | 157.37–157.42 |
| arm64-v8a | 157.75–157.79 |
| x86_64 | 157.95–157.99 |

The generated APK set contains separate ABI and screen-density splits. Release mapping and resource reachability reports exist. Keep the supported architectures. The bundle contains 35.17 MiB of build metadata, 27.73 MiB of compressed native libraries across all architectures, 110.79 MiB of animation sheets, 21.46 MiB of workout covers and 2.87 MiB of audio. Flutter assets are shared across ABIs. The largest opportunity is the animation catalog.

The 103 lossless WebP sheets have no byte-identical duplicates. At four bytes per pixel, each of the 96 square 1254 × 1254 sheets needs about 6.0 MiB when decoded. Each of the seven 2560 × 912 sheets needs about 8.9 MiB. These are pixel estimates only. The current avatar widget resolves full sheets even for list thumbnails. Profile list scrolling before changing decode sizes, then compare thumbnail quality, peak PSS and cache reuse. Preserve full-resolution session artwork until device results justify a change.

All five tests in `test/realistic_avatar_rollout_test.dart` and `test/challenge_avatar_catalog_test.dart` passed on the host. Reproduce sizing with `java -jar build/bundletool-all-1.18.3.jar get-size total --apks=build/fitness-size.apks --dimensions=ABI,SCREEN_DENSITY`. Regenerate the APK set after changing the AAB.

**Device testing remains open.** ADB reported zero connected devices on two checks. The PowerShell script passed syntax validation only. Use a low-range and a mid-range Android device with Perfetto available. Install the same release build on each dedicated test device and complete onboarding. Avoid interacting with production ads. Run the following from the project root with ADB on PATH, substituting the device serial.

1. Run `./tool/android_performance.ps1 -Serial SERIAL -Stage cold` with no active workout. This force-stops the app before each of five starts. Record median and worst Android activity launch time. Measure time to interactive Training separately.
2. Let Training settle for five seconds and run the same command with `-Stage training`. Record total PSS and graphics memory.
3. Open the same workout on both phones. Run with `-Stage workout` and exercise the animated view, pause, resume and advance during the 15-second trace. Inspect frame presentation and stalls in Perfetto where supported. Record the screen refresh rate and any missing trace data.
4. Return to Training, wait five seconds and run with `-Stage return`. Repeat the workout cycle three times to check for retained memory. Compare against the previous build under the same conditions. Device logs and traces are local under `build/performance`. The original system trace remains on the test device.

#### 9. Supabase migration verification is not demonstrated

The repository contains migrations for cloud sync and custom workouts, including RLS-sensitive grants and an authenticated RPC. A staging Supabase project should be migrated from a clean database and tested with anonymous/authenticated users, cross-user isolation, offline retry, duplicate local IDs, and malformed custom workout payloads before production rollout.

#### 10. Release test evidence is missing

The repository contains many historical logs and audit documents, but the current `flutter analyze --no-pub` and `flutter test --no-pub` invocations did not complete with observable output in this environment and were stopped. This is an inconclusive verification result, not a pass. A clean machine/CI runner must produce captured, reproducible pass results.

## What is already in good shape

- Flutter dependency lockfile is present (`pubspec.lock`).
- `.env` and Android signing files are ignored by Git.
- Android release configuration refuses to build without explicit signing properties.
- Sentry is disabled unless a DSN is explicitly supplied, and default PII sending is disabled.
- Supabase uses the publishable client key path and anonymous auth flow rather than embedding the commented secret key in source.
- The codebase has a meaningful automated test suite footprint: 61 Dart test files and 134 Dart source files.
- Supabase migrations use authenticated grants and an invoker-security RPC for custom workout persistence; these still require staging verification.

## Required go-live checklist

1. Verify Apple provisioning for `com.forge.fitness`.
2. Confirm Firebase Analytics events on each mobile platform.
3. Link each store listing in AdMob and check review status.
4. Configure production Android upload signing and iOS distribution signing outside the repository.
5. Add CI with analyzer, unit/widget tests, dependency checks, and signed release artifact jobs.
6. Replace template web/store metadata and verify privacy, support, health, and account/data-deletion requirements.
7. Create a clean production build with explicit Dart defines from CI secrets; verify Supabase, Sentry, Analytics, and ads at runtime.
8. Run Android release smoke tests and an iOS TestFlight build on real devices.
9. Apply Supabase migrations to staging, run isolation/authorization tests, then promote through a controlled production migration.
10. Record final artifact checksums, version/build numbers, signing identity, test results, and rollback steps.

## Deployment decision

**Do not submit or publicly deploy the current checkout.** It is suitable for continued development and internal testing after supplying local build configuration, but it needs the remaining store review and signing work and the P1 release-process work before it can be called production-ready.
