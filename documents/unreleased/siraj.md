---
type: feature
area: home
title: Home banners renamed "Explore", tappable and auto-sliding with faster images; "Explore" banners in the ride sheet during a ride; WhatsApp hint on phone signup; "Sign up" button and optional email on account setup; rides can be scheduled up to 3 days ahead; home banners wait for the location; new route-trace loader in all ride bottom sheets; alert sound when a driver accepts the ride; "Chauffeur" / "Waiver Pod" renamed "Driver" / "Cab"
authors: [MuhammmadSiraj]
branch: siraj
cr: CR-6.0.34-01, CR-6.0.34-02, CR-6.0.34-03
after_the_fact: false
---

## What changed and why
- **Home "Explore" carousel (section A banners):**
  - **Heading.** The section title is now "Explore" instead of "Offers for you".
  - **Tap to open.** If a banner has a `redirect_url`, tapping it opens the link in an
    in-app browser: a Custom Tab on Android, a Safari view on iOS. Only `http`/`https` links
    are allowed. Banners with no link, or with an unsafe link, can't be tapped.
  - **Auto-slide.** The carousel moves to the next banner every 5 seconds and loops forward
    from the last banner back to the first. It doesn't slide while the user holds a banner,
    and the 5 seconds start again after release. It never slides with only one banner, and
    it pauses while another screen covers home.
  - **Faster images.** Banner images start loading as soon as the banners arrive, are
    decoded at card size, and are cached on disk. They show right away on later launches.
  - **Card size.** The card now has the same shape as the banner artwork (1785 × 1050 px),
    285 × 168 dp instead of 285 × 117, so the whole banner shows. Before, about 30% of
    its height was cut off at the top and bottom. The home sheet is about 50 dp taller.
    Upload banners at 1785 × 1050 px, or the same 17 : 10 ratio.
  - **Look.** Images now fill the card width (`fitWidth`). The loading shimmer is light
    instead of dark, so it no longer looks like a black box on the yellow home sheet.
- **Ride sheet "Explore" banners (section B, CR-6.0.34-02):**
  - While the user waits for the driver, after the driver arrives and during the trip, the
    expanded ride sheet shows an "Explore" heading with page dots and the section B
    banners at the top, right under the drag handle, above the ride status.
  - The cards are the same as home: 285 × 168 dp, the shape of 1785 × 1050 px artwork
    (17 : 10), and the next card peeks in. Upload section B banners at 1785 × 1050 px,
    like section A. (First built as 285 × 95 dp for 3 : 1 artwork; changed on
    2026-12-12 because the uploaded section B images are 1785 × 1050.)
- **Ride sheet made shorter (expanded sheet, all ride states):** to make room for the
  taller banners without pushing Help off screen.
  - The status title and the ✕ share one row (title left, ✕ right) instead of two rows.
  - The trip type ("Driver"/"Cab") and the time and distance are one line, for example
    "Driver · ⏱ 5 min · 🛣 3.2 Km". The trip type is left out when it is empty.
  - Smaller gaps between sections, and a smaller address box (pin icons 30 → 22, address
    text 17 → 14, now scaled with the screen like the rest of the sheet).
  - The fare box is one line, "To pay ₹X ⌄". Tapping it shows Amount and Discount
    above "To pay" (the arrow flips to ⌃); tapping again hides them. The trip start
    screen still shows the full breakdown.
  - The driver's name now uses the whole line up to the rating. It wraps to a second
    line only when it doesn't fit, and is cut with "…" after two lines. Before, it got
    only half the free width, so even short names wrapped. The rating sits right after
    the name and the call button stays on the right.
  - Nothing was removed. On the emulator the expanded sheet is about 150 dp shorter in
    total and Help is fully visible.
  - They behave like the home banners: tap opens the link in the in-app browser, they
    auto-slide every 5 s, pause while held, and loop.
  - Hidden in the minimised pill, at "reached destination", and when there are no banners,
    the request failed or it is still loading (the sheet then looks as before).
  - Banners are fetched once per ride, for the ride's **drop location**, as soon as the
    ride details have loaded (also when the app is reopened mid-ride). If the ride has no
    drop coordinates, the user's current location is used instead. Status changes inside
    a ride don't fetch again; the next ride does. (First built with the current location;
    changed to the drop location at the developer's request.)
  - The heading and dots take the sheet's text colour, so they read in light and dark
    theme.
- **Home banners wait for the location:**
  - Before, on the first launch the home banner request went out with no location: the
    app's shared location (`AppConstants.locationData`) was only filled from storage at
    startup, so on a fresh install it stayed empty for the whole session. This also meant
    the ride sheet (section B) banners were fetched without a location on a first launch.
  - Now the shared location is set as soon as the app gets a GPS fix, and home asks for
    section A banners only once it has that fix.
  - Safety net: if there is no fix within 10 seconds (location off or denied), home loads
    banners without a location so the section isn't empty, and loads them again with
    the location as soon as a fix arrives.
- **New loader in all ride bottom sheets:** the route-trace loader (`LoadingBottomSheet`,
  already used on the first sheet) now also shows in:
  - the ride options / confirm booking sheet ("Finding the best fares");
  - the payment method sheet when booking ("Loading payment methods");
  - the select vehicle sheet ("Loading your vehicles");
  - the trip type sheet ("Loading trip modes");
  - the end-of-ride payment method sheet ("Loading payment methods").

  The old loading-bars animation is gone from these sheets. Full-screen pages (profile,
  coupons, FAQ, history and the full ride options screen) still use it; they are not
  bottom sheets.
- **Driver accepted sound (CR-6.0.34-03):** when a driver accepts the ride (the `ACD`
  push that switches the sheet to "Waiting for driver"), the app plays a short alert
  (about 2.7 s) once, with a short vibration.
  - Android: played on the **alarm** volume, so it is heard in silent / vibrate mode and
    with media volume at 0. Music playing at the time is lowered, not stopped.
  - iOS: plays over the silent switch while the app is open.
  - Plays at most once per ride. No sound when the app is reopened during a ride that
    was already accepted.
  - Android notifications: the `ACD` notification now uses a silent channel while the
    app plays the sound itself (no old chime on top). When Android has closed the app,
    the background handler posts it on a new channel with this sound (at notification
    volume, so silent mode applies there).
  - Sound: "new notification 030" by Universfield (Pixabay Content License), approved.
- **"Chauffeur" / "Waiver Pod" renamed everywhere users see them:** "Chauffeur" now
  reads "Driver", and "Waiver Pod" (the cab option) reads "Cab":
  - trip modes sheet (`RideOptionsController.tripTypes`);
  - home trip type and ride details (`HomeController.tripTypes`, `getRideDetails`);
  - driver search popup ("searching for a nearby Driver / Cab");
  - My Rides list and favourites ("Driver" / "Cab");
  - the PDF receipt subtitle under the driver's name ("Chauffeur Driver" → "Driver").

  Text only: the codes sent to the backend (`CHR` / driver) and the icons are unchanged.
- **Phone signup screen:** the phone field's placeholder reads "Phone Number (WhatsApp
  preferred)", which tells users to enter a number that is on WhatsApp. The help text
  above it is unchanged. A "(WhatsApp number preferred)" suffix was tried there and then
  removed.
- **Account setup (register) screen:**
  - The button at the bottom now reads "Sign up" instead of "Register".
  - Email is now optional. The field's placeholder reads "Email (Optional)". A blank
    email no longer blocks sign up. If the user types an email, it must still be valid.
- **Banner API call:** `getAppBanners` now takes the banner section (A or B) as a required
  argument. Home asks for section A; the ride sheet asks for section B.
- **Scheduled rides:** a ride can now be scheduled up to 3 days (72 hours) ahead instead
  of 2 days (48 hours). The earliest time is unchanged: 3 hours from now. Requested by
  the developer; small one-line change, so no separate Change Request.

## How it works (logic)
- `lib/backend/model/app_banner/app_banner_model.dart`
  - `AppBanner.redirectUrl` is parsed from `redirect_url` and trimmed.
  - `redirectUri` returns a URI only when the link meets all of these:
    - it is absolute;
    - its scheme is `http` or `https`;
    - its host isn't empty;
    - it is at most 2,048 characters long.

    Anything else returns `null`.
- `lib/controller/home/home_offers_controller.dart`
  - `openBanner(banner)` calls `launchUrl(uri, mode: LaunchMode.inAppBrowserView)`.
  - A guard stops double taps from opening the link twice.
  - A failure is logged with the error type only; the URL isn't logged.
  - `loadBanners` passes `section: AppBannerSection.a`.
- `lib/view/home/widgets/offers_carousel.dart`
  - **Endless paging:** `PageView.builder` has no item count. It starts at
    `loopStartPage(count)`, which is about page 50 rounded up to a multiple of `count`.
    Page `i` shows banner `i % count`. When a scroll ends below page `count` or above
    twice the start page, `_recentreIfDrifted` uses `recentredPage` to jump (no
    animation, after the frame) to the same banner near the start page. The scroll
    offset therefore stays small. See Bugs fixed for why.
  - **Auto-slide:**
    - A `Timer.periodic(5 s)` calls `nextPage`. A tick that comes before the PageView
      has been laid out (`page` is null, or there isn't exactly one scroll position) is
      skipped.
    - A `Listener` counts the fingers that are down. Pointer down cancels the timer. Up or
      cancel starts a fresh timer.
    - `TickerMode.getValuesNotifier` pauses the timer while home is covered.
  - **Images:**
    - Each card uses `ResizeImage(CachedNetworkImageProvider(url), width: card width ×
      pixel ratio)`.
    - The same provider is precached once for each set of banner URLs, so the visible card
      and the precache share one memory-cache entry.
    - A `frameBuilder` shows the light shimmer until the first frame.
  - **Tap target:** a transparent `InkWell` sits over the card only when `redirectUri` isn't
    null. Its semantics say "button" and keep the label "Offer N".
- `lib/backend/api/api_services/api_services.dart`
  - `getAppBanners({required AppBannerSection section, queryParameters})` adds
    `section=<A|B>` itself.
- `android/app/src/main/AndroidManifest.xml`
  - Adds two `<queries>` entries: an `ACTION_VIEW` intent for `https`, and the
    `CustomTabsService` action.
  - Android 11+ needs these so `url_launcher` can find a browser.
- **Ride banners:**
  - `HomeOffersController` gains `rideBanners`, `isRideBannersLoading`,
    `currentRideBannerIndex` and `loadRideBanners(rideId, dropLat:, dropLong:)`. It
    returns at once for an empty id or the ride it already has. Otherwise it clears the
    old banners and fetches section B with the drop point (or the current location when
    there is no drop point). A result is applied only if the ride hasn't changed meanwhile. After a
    failure, the next call for the same ride tries again.
  - Both sections now go through one `fetchBanners(section, query)` method (the API
    call with the 15 s timeout) and one current-location query helper. Tests override
    `fetchBanners`.
  - `OffersCarousel` is now shared. `OffersCarousel()` is the home carousel with its
    exact old values. `OffersCarousel.ride()` reads the ride banners, uses the same
    17 : 10 card as home, no extra side inset (the sheet already pads 20), the sheet's text colour for
    the heading and dots, and is hidden while loading.
  - `ride_bottom_sheet.dart`: the waiting-for-driver header is now a `Row` (title +
    ✕). The trip type and the time/distance row are merged into `_buildTripMetaRow`.
    Spacers went from 15/5/10/20/20/15 to 10/8/12/12/10, and the gap under the ride
    carousel from 15 to 10.
  - `PriceBreakdownWidget` is now a `StatefulWidget` with a `collapsible` flag (default
    `false`). With `collapsible: true` (ride sheet only) it starts closed and toggles on
    tap, animated with `AnimatedSize`, and is announced as an expandable button to screen
    readers. `trip_start_view.dart` uses the default, so that screen is unchanged.
  - `_buildDriverInfo`: the name `Expanded` next to a `Spacer` split the free width
    50/50. Now an `Expanded` inner row holds `Flexible(name, maxLines: 2, ellipsis)`,
    star and rating, then the call button.
  - `HomeController.getRideDetails` sets `rideDrop` (`rideId`, `lat`, `long` parsed from
    `end_location_lat`/`end_location_long`) last, after the other ride fields.
  - `RideBottomSheet` is now a `StatefulWidget`. On first build, and whenever `rideDrop`
    changes (GetX `ever` worker; ride details can load after the sheet appears), it
    calls `loadRideBanners` with the drop point, but only when `rideDrop` belongs to
    the current `rideID`, so a drop point left from an earlier ride is ignored. It adds
    `OffersCarousel.ride()` at the very top of the expanded sheet (under the drag
    handle, above the ride status / OTP) in the three states. The ride style has no
    space above the heading (the handle has its own margin) and 15 below the cards.
    Nothing else in the sheet changed.
- **Location wait (home banners):**
  - `HomeController.saveLocationData` now also sets `AppConstants.locationData`, then
    calls `HomeOffersController.onLocationAvailable()` if that controller is registered.
  - `HomeOffersController.onInit` calls `loadBannersWhenLocated()`. With a fix (latitude
    and longitude both set) it loads at once; otherwise it starts a 10 s timer
    (`locationWaitLimit`) whose callback loads without a location.
  - `onLocationAvailable()` runs once per controller: it cancels the timer and loads. If
    the fallback request is still in flight, it marks a reload, and `loadBanners` runs
    again with the location when that request ends. The timer is cancelled in `onClose`.
- **Sheet loaders:** each sheet's `build` is an `Obx` on its loading flag that returns
  `LoadingBottomSheet(message: ...)` or the content. Where the old inner `GetX` no longer
  read any observable (trip types and payment options are plain lists), it was replaced
  by a `Builder`, because GetX throws "improper use of a GetX" when its builder reads
  nothing observable.
- **Driver accepted sound:**
  - `lib/backend/notification_service/ride_accepted_alert.dart` (new):
    `RideAcceptedAlert.playFor(rideId)` skips an empty id or the last played id,
    vibrates (`HapticFeedback.vibrate`), then plays `assets/sounds/ride_accepted.mp3`
    through `audioplayers` with `AudioContext(android: alarm usage, sonification,
    transient-may-duck focus; iOS: playback category, duckOthers)`. Vibration and
    playback each have their own `try`, so one failing doesn't stop the other; errors
    are logged by type only. The player is behind an `AlertPlayer` interface for tests.
  - `NotificationService.showNotification`, `case "ACD"`: after the sheet is set to
    `waitingForDriver`, calls `RideAcceptedAlert.playFor(rideId)` (not awaited). All
    three delivery paths (foreground `onMessage`, the background-to-main receive port,
    `onMessageOpenedApp`) go through here, so one call covers them.
  - `NotificationService._init` registers `ride_accepted_channel` (sound
    `resource://raw/ride_accepted`) and `ride_status_quiet_channel` (no sound, no
    vibration). New keys, because Android can't change an existing channel's sound.
  - `channelKeyFor(status, foreground:)` picks the channel: `ACD` in the app → quiet
    channel; `ACD` from the background isolate (app closed) → sound channel; every other
    status → `high_importance_channel` as before.
  - Sound files: `assets/sounds/ride_accepted.mp3` (registered in `pubspec.yaml`) and
    `android/app/src/main/res/raw/ride_accepted.mp3`, plus `res/raw/keep.xml` so resource
    shrinking keeps it (it is only referenced by name from Dart).
- `lib/view/login/login_view.dart:94`: placeholder text only.
- `lib/helper/validators.dart`: new `Validators.isOptionalEmail`. It returns no error for
  an empty or whitespace-only value; otherwise it runs the existing `isEMail` check on the
  trimmed value. `isEMail` itself is unchanged.
- `lib/view/setup_account/setup_account_view.dart`: the email field uses
  `isOptionalEmail`; button text and email placeholder changed.
- `lib/controller/setup_account/setup_account_controller.dart`: the email is trimmed
  before it is sent. A blank email is sent as `"email": ""`, the same way a blank
  referral code is already sent.
- `lib/view/home/widgets/offers_carousel.dart`: heading text `'Explore'`.
- `lib/view/ride_options/ride_options_view.dart` (`SchedulePopUp`): the picker's
  `maxDateTime` is now `now + 3 days` (was `now + 2 days`). `minDateTime` and
  `initialDateTime` stay at `now + 3 hours`. The limit is only enforced by the picker.

## Tests added and results
| ID | Case | Result |
|---|---|---|
| BANNER-007 | `redirect_url` is parsed and trimmed; missing or empty gives no link. | ✅ Pass (unit) |
| BANNER-008 | Only absolute `http`/`https` links are accepted. `javascript:`, `intent:`, `file:`, relative, host-less, non-URL and over-long links are rejected. | ✅ Pass (unit) |
| HOME-008 | Auto-slides every 5 s and loops from banner 3 to banner 1. | ✅ Pass (widget) |
| HOME-009 | Holding a banner pauses auto-slide; the full 5 s restarts after release. | ✅ Pass (widget) |
| HOME-010 | One banner: no auto-slide and no dots. | ✅ Pass (widget) |
| HOME-011 | A banner with a safe link opens on tap; a banner with an unsafe link isn't tappable. | ✅ Pass (widget) |
| HOME-012 | The carousel hides when there are no banners. | ✅ Pass (widget) |
| HOME-015 | The loop starts on banner 1, below page 100. Recentring keeps pages inside the band and maps pages outside it to the same banner near the start. | ✅ Pass (unit) |
| HOME-016 | At the loop start, the PageView lays out and paints its first card with no exception: widths 320–600 dp, 2–10 banners. | ✅ Pass (widget) |
| HOME-017 | 60 auto-slides in a row (past the recentre point) keep the right banner and throw no errors. | ✅ Pass (widget) |
| HOME-018 | On the emulator, the cards render, auto-slide moves pages, and there are no runtime errors after load, after 6 s, or after a swipe. | ✅ Pass (device, Android emulator, debug) |
| HOME-001 | Home with location on: the "Explore" carousel shows the section A banners for the area. | ⏳ Not run (device) |
| HOME-013 | Tapping a banner opens a Custom Tab or Safari view; back returns to the same home state. | ⏳ Not run (device) |
| HOME-014 | Second launch shows banners without a shimmer. Images fill the card width. The shimmer is light on the yellow sheet. | ⏳ Not run (device) |
| RIDE-001 | Waiting / arrived / on trip: the expanded sheet shows "Explore" and the banners at the top, above the ride status line; the price and Help are still shown. | ✅ Pass (widget, 3 states) |
| RIDE-002 | No banners in the minimised pill (they are still fetched) or at "reached destination". | ✅ Pass (widget) |
| RIDE-003 | No section B banners: no "Explore" heading in the ride sheet. | ✅ Pass (widget) |
| RIDE-004 | `loadRideBanners`: one fetch per ride id, a new ride fetches again, an empty id is ignored, a late result for an old ride is dropped, and the same ride retries after a failure. | ✅ Pass (unit, 4 tests) |
| RIDE-007 | Ride banners use the drop location: the request sends the drop point, not the current position; with no drop it sends the current position; the sheet waits for the ride details; a drop point from an earlier ride is ignored. | ✅ Pass (unit + widget, 4 tests) |
| RIDE-008 | Ride sheet fare box: closed shows only "To pay" with ⌄; a tap shows Amount and Discount with ⌃; a second tap hides them. | ✅ Pass (widget) |
| RIDE-009 | Fare box without `collapsible` (trip start screen): full breakdown, no arrow, a tap changes nothing. | ✅ Pass (widget) |
| RIDE-005 | On a device during a ride: banners auto-slide; tap opens the in-app browser; back returns to the same ride sheet. | ⏳ Not run (needs an active ride) |
| RIDE-006 | On a device: the map stays usable with the taller sheet on a small phone; minimise and expand still work. | ⏳ Not run (needs an active ride) |
| HOME-BANNER-LOC-001 | A fix already exists: banners load at once with the location. | ✅ Pass (unit) |
| HOME-BANNER-LOC-002 | No fix: nothing is requested until the fix arrives, then one request with the location; no extra refetch. | ✅ Pass (unit) |
| HOME-BANNER-LOC-003 | No fix for 10 s: banners load without a location, then reload once with it when the fix arrives. | ✅ Pass (unit) |
| HOME-BANNER-LOC-004 | A fix arrives while the fallback request is in flight: one reload with the location after it ends. | ✅ Pass (unit) |
| HOME-BANNER-LOC-005 | A location callback with no fix is ignored. | ✅ Pass (unit) |
| HOME-BANNER-LOC-006 | Fresh install (app data cleared): the first banner request carries the location. | ⏳ Not run (device) |
| SHEET-LOADER-001–005 | Confirm booking, booking payment, select vehicle, trip type and end-of-ride payment sheets show the route-trace loader with their message and no loading bars. | ✅ Pass (widget, 5 tests) |
| SHEET-LOADER-006 | When trip-type loading ends, the sheet shows its content with no GetX error. | ✅ Pass (widget) |
| SHEET-LOADER-007 | On a device, each of these sheets shows the new loader while loading. | ⏳ Not run (device) |
| LOGIN-002 | The empty phone field shows "Phone Number (WhatsApp preferred)" in full. | ⏳ Not run (device) |
| SIGNUP-001 | A null, empty or blank email passes validation. | ✅ Pass (unit) |
| SIGNUP-002 | A valid email (with or without surrounding spaces) passes validation. | ✅ Pass (unit) |
| SIGNUP-003 | A malformed email shows "Please enter a valid email". | ✅ Pass (unit) |
| SCHEDULE-001 | The schedule picker allows times from now + 3 h up to now + 72 h, and not beyond. | ⏳ Not run (device) |
| SCHEDULE-002 | A ride scheduled 2–3 days ahead is accepted by the backend and appears under scheduled rides. | ⏳ Not run (needs backend confirmation) |
| SOUND-001 | First accept for a ride plays the sound once and vibrates. | ✅ Pass (unit) |
| SOUND-002 | Same ride id doesn't replay; a new ride plays; an empty id plays nothing. | ✅ Pass (unit, 2 tests) |
| SOUND-003 | Player uses alarm usage / sonification / transient-may-duck on Android and playback + duckOthers on iOS. | ✅ Pass (unit) |
| SOUND-004 | A playback error is swallowed; a failing vibration still plays the sound. | ✅ Pass (unit, 2 tests) |
| SOUND-010 | Channel choice: `ACD` in the app → quiet channel, `ACD` with the app closed → sound channel, other statuses → existing channel. | ✅ Pass (unit, 3 tests) |
| SOUND-005 | Android, silent mode, app open: driver accepts → sound once + vibration, sheet shows "Waiting for driver". | ⏳ Not run (device, real ride) |
| SOUND-006 | Android, silent mode, app in background: sound once, one notification, no old chime. | ⏳ Not run (device, real ride) |
| SOUND-007 | Android, app swiped away: notification with the new sound. | ⏳ Not run (device, real ride) |
| SOUND-008 | iOS, silent switch on, app open: sound plays. | ⏳ Not run (iOS device) |
| SOUND-009 | Reopen the app during an accepted ride: no sound. | ⏳ Not run (device) |
| SIGNUP-004 | New user: the setup screen shows "Sign up" and "Email (Optional)"; signing up with no email succeeds and opens home (or the location screen). | ⏳ Not run (device; needs a backend that accepts an empty email) |

On 2026-12-10, `very_good test` ran `test/validators_test.dart`: 3 of 3 tests passed.
`flutter analyze` on the changed setup-account and validator files reported no issues.

On 2026-12-10, `very_good test` ran `test/app_banner_model_test.dart` and
`test/offers_carousel_test.dart`: 18 of 18 tests passed. `flutter analyze` on the changed
files reported no issues. `./gradlew :app:processDebugMainManifest` passed, and the merged
manifest contains both new `<queries>` entries. The licence check passed: 39 packages, all
MIT, BSD-3-Clause or Apache-2.0.

On 2026-12-10, after the ride banners: `very_good test` on `test/ride_banners_test.dart`
passed 10 of 10. The full suite passed 52 and failed 1. The failure is
`test/widget_test.dart`, the default Flutter counter template that doesn't match this
app; it was not changed. The Dart analyzer on `lib` and `test` reported no errors. The
app hot-restarted on the Android emulator with no runtime errors (idle home screen; no
ride was active).

On 2026-12-10, a local preview on the emulator (no ride booked): the ride id and the
"waiting for driver" state were set in the running app's memory only. The ride sheet
showed "Explore" with 3 dots between the route and the price, it auto-slid, and there
were no runtime errors. **Problem found:** the 3 section B images on the server are
1785×1050 (about 1.7:1), the same shape as section A, not the 3:1 the CR expects. In the
285×95 card only the middle strip shows, and on these images that strip is mostly white,
so the cards look nearly blank. RIDE-005 is still open until this is settled.

On 2026-12-10, the banners were moved to the top of the ride sheet at the developer's
request. `very_good test` on `test/ride_banners_test.dart` and
`test/offers_carousel_test.dart` passed 20 of 20, and the analyzer reported no errors.
The same local preview on the emulator showed "Explore" and the cards directly under
the drag handle, with the status line, driver, route, price and Help below. There were no
runtime errors.

On 2026-12-12, at the developer's request, the ride cards were changed to the home ratio
(1785 × 1050) and the expanded sheet was made shorter (see "What changed"). The analyzer
reported no errors. The full `very_good test` run: 114 passed, 1 failed. The failure is
the pre-existing `test/widget_test.dart` counter smoke test, which has nothing to do with
this change. The same local preview on the emulator (no ride booked) showed the section B
images in full at the home ratio. The sheet's top edge moved down about 200 px (about
77 dp) and Help was fully visible. Driver, address and fare fields were empty because no
real ride was loaded. **To recheck:** on the first preview the cards stayed blank for
about 15 s after the images had loaded, and they appeared only after a swipe. It is not
yet known whether this was emulator timing or a real bug.

Later on 2026-12-12 the fare box was made collapsible. The analyzer reported no errors.
The full `very_good test` run: 116 passed, 1 failed (the same pre-existing
`widget_test.dart` failure); RIDE-008 and RIDE-009 pass. On the emulator preview the
closed fare box is one line, the sheet top moved down about another 190 px (about
73 dp), and a tap opened Amount and Discount with the arrow flipped. The amounts were
empty because no real ride was loaded.

After the driver name change: analyzer clean, full suite 116 passed, 1 failed (same
pre-existing failure). On the emulator preview a made-up short name stayed on one line
with the rating right after it, and a long made-up name filled the line up to the
rating and wrapped to a second line. Not covered by an automated test.

On 2026-12-10, after the location wait and the sheet loaders: `very_good test` on
`test/home_banners_location_test.dart` and `test/sheet_loaders_test.dart` passed 11 of
11. The full suite passed 63 and failed 1 (the same `test/widget_test.dart` template).
The Dart analyzer reported no errors in the changed files. After a hot restart on the
Android emulator, home showed the greeting and the Explore banners, with no runtime
errors. The new sheet loaders were not checked on the device, and a true first launch
(no stored location) was not tried.

On 2026-12-11, after switching the ride banners to the drop location: `very_good test`
on the ride banner, home banner location and carousel tests passed 29 of 29. The full
suite passed 67 and failed 1 (the same `test/widget_test.dart` template). The Dart
analyzer reported no errors in the changed files. Not checked on a device: the emulator
was closed and no real ride was booked.

On 2026-12-12, after the driver accepted sound and the label renames: `very_good test`
on the full suite passed 76 and failed 1 (the same `test/widget_test.dart` template);
the 9 new tests are in `test/ride_accepted_alert_test.dart`. The Dart analyzer reported
no errors in the changed files. The licence check passed (40 direct packages: MIT,
Apache-2.0, BSD-3-Clause). Not checked on a device: no emulator was running and no real
ride was booked, so the sound itself, silent mode and the notification channels are
unverified.

## Bugs fixed
- **Home banners requested without a location on a first launch** (and section B banners
  too): the shared location was never set from a live GPS fix. Fixed; see above.
- **"Improper use of a GetX"** in the trip type and both payment method sheets, found by
  the new widget tests while moving the loader out. Fixed by using a `Builder`.
- The offers carousel didn't slide by itself. It now does (HOME-008).
- The banner shimmer was dark on the yellow sheet. It's now light.
- Banners were cut off at the top and bottom, because the card was wider in shape than the
  artwork. The card now matches the artwork's shape (checked on the emulator).
- **Auto-slide crash** ("Null check operator used on a null value" in
  `PageController.nextPage`). The 5 s timer could fire before the PageView had been laid
  out. The tick is now skipped until it has.
- **Blank banner cards** (plus null-check errors from the viewport's paint and hit-test).
  The endless loop started at page `count × 1000`, a scroll offset of about 970,000 px.
  At that offset, float rounding fails Flutter's sliver precision check, so the page row
  never finished layout. The assertion only runs in debug builds, but the huge offset was
  the real fault, so it is fixed for all builds: the loop now starts near page 50 and
  recentres silently (HOME-015 to HOME-018).

## Notes for users / upgrade steps
- Developers need **Flutter 3.47 or newer** (Dart 3.13 or newer). After `pub get` with the
  new dependency, the lockfile minimum went up from Flutter 3.44 / Dart 3.12.
- No configuration or API change. The backend can now fill `redirect_url` on banners, and
  the app opens it.
- Users can now schedule a ride up to 3 days ahead. The backend must accept a
  `booking_time` up to 72 hours away; this has not been confirmed yet.
- Users can now finish sign up without an email. The backend's
  `/api/v1/customer/register/` endpoint must accept an empty `email`; this has not been
  confirmed yet. Users without an email won't get emailed receipts.

## Technical notes
- New dependency: `cached_network_image` ^4.1.1 (MIT). It brings in `flutter_cache_manager`,
  `octo_image`, `rxdart`, `sqflite` and `synchronized`, all under allowed licences.
- `uuid` moved from 4.5.3 to 4.7.0 during dependency resolution (minor version).
- New dependency: `audioplayers` ^6.8.1 (MIT, publisher blue-fire.xyz), with its
  platform packages (same publisher, MIT).
- The IDE's formatter re-wrapped long lines in `home_controller.dart`,
  `ride_options_controller.dart` and `ride_bottom_sheet.dart`; that part of the diff is
  layout only.
- The new Android channels are created when the app starts (`NotificationService._init`).
  An `ACD` push always follows a booking made in the app, so the channels exist by then.
- `getAppBanners` has a new signature. Its only caller (the home offers controller) has been
  updated.
- `test/ride_banners_test.dart` builds the real `RideBottomSheet` with a fake
  `HomeController` (no map, socket, payment or location start-up) inside a
  `GetMaterialApp` with the app's light theme, in a wide test window (the test font's
  square glyphs make the existing price rows wider than real text).
- Test helper note: `test/offers_carousel_test.dart` uses a fake `HomeOffersController`
  that skips network calls, and banners with empty image URLs, so the tests never touch
  the network.

## Suggestions
- Backend, for the accepted sound: (Q1) set `"sound": "ride_accepted.caf"` in the APNs
  payload of the `ACD` push and add the `.caf` to the iOS bundle, so iOS plays it in
  the background too; (Q2) send `ACD` to Android as data-only, or set
  `android.notification.channel_id = "ride_accepted_channel"`.
- Offer a setting to turn the accepted sound off, if users ask for it.
- Use `CachedNetworkImage` in the shared `AppNetworkImage` too, for profile and vehicle
  images.
- Add click tracking for banners if marketing needs it.
- Scheduling window: re-check the 3 h / 3 day limits when the user taps Confirm (the
  picker captures `now` when it opens), and move the limits into named constants or
  server config. Remove the unused `twoHoursLater` / `twoDaysLater` fields in
  `BookingController`.
- Delete or replace `test/widget_test.dart` (the default counter template). It always
  fails and hides real failures in the full-suite count.
- `PriceBreakdownWidget` rows overflow on narrow widths or large text sizes; give the
  labels `Expanded`/`Flexible`.
- Move the login screen's user-facing text into localisation resources.
- `lib/backend/api/endpoints/urls.dart` has a Google Maps API key hard-coded in source.
  Rotate the key, restrict it to the app, and supply it at build time instead.
- Plan the Android Gradle Plugin upgrade to 9.x and the Kotlin upgrade to 2.3.20 or newer.
  The Gradle run warned that Flutter will soon drop support for the current versions
  (AGP 8.13, Kotlin 2.2.20).
