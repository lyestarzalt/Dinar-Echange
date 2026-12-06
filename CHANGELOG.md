## 1.5.1 (2026-12-06)

### Bugs fixed:

- **android**: app crashed on launch in 1.5.0 release builds. The code shrinker (R8 full mode, on by default since the Android Gradle Plugin moved past 7.x) removed the constructor Room uses to create WorkManager's database, which comes in through Google Mobile Ads. A keep rule now preserves it.

## 1.5.0 (2026-12-01)

### New feature:

- **design**: full redesign: new design system, hero card showing buy and sell with a trend badge, and rebuilt convert, add-currency, trends and settings screens([`f75b458`](https://github.com/lyestarzalt/Dinar-Echange/commit/f75b458d3f7dfd31f33bbfb349e173615457b46c))([`ef82999`](https://github.com/lyestarzalt/Dinar-Echange/commit/ef829998d07d541de83d648eb3452c05d28c0248))([`ff7a4a5`](https://github.com/lyestarzalt/Dinar-Echange/commit/ff7a4a5cf224d7edcaac0a245228510e314455c1))([`2be1e4c`](https://github.com/lyestarzalt/Dinar-Echange/commit/2be1e4cddfcbe612d25a62b93287388716932fe9))([`ac93450`](https://github.com/lyestarzalt/Dinar-Echange/commit/ac934507985f5445a9d6ddb883b6919424d9621c))([`e39826e`](https://github.com/lyestarzalt/Dinar-Echange/commit/e39826e788c2bba1377fb6f57e70d98cf46a611a))
- **ios**: native iPhone look with continuous corners, Cupertino navigation bar and native bottom sheets([`39a30e7`](https://github.com/lyestarzalt/Dinar-Echange/commit/39a30e79d1cb6a5d2d2c0cf9c959f9d7a192d9ad))([`4350509`](https://github.com/lyestarzalt/Dinar-Echange/commit/4350509c39dafaa644bf0534b1ebc13f0df09a27))
- **ui**: animated value ticker, tap-to-copy rates, "updated X ago" relative time, and accessibility improvements([`31c4514`](https://github.com/lyestarzalt/Dinar-Echange/commit/31c4514efbc51e8c2d62d16f8b2c9cd71c717c7f))
- **ui**: loading skeletons instead of spinners([`5629802`](https://github.com/lyestarzalt/Dinar-Echange/commit/5629802ed016c226fa31f207af86f4a8c5b230a4))
- **haptics**: haptic feedback on conversion toggles, currency add/remove/reorder and tab switches([`46bac0d`](https://github.com/lyestarzalt/Dinar-Echange/commit/46bac0d85018a669fb3f38484a72e3c0d96821b4))
- **flags**: 305 country flags bundled in the app, so they show instantly and work offline([`d1f28e5`](https://github.com/lyestarzalt/Dinar-Echange/commit/d1f28e5f8e0bbc73c65235b0499dfd7fd8296bac))
- **rates**: daily rates now load from an edge-cached Cloudflare endpoint instead of Firestore, which makes loading faster([`5f19291`](https://github.com/lyestarzalt/Dinar-Echange/commit/5f19291be2aea8cda4c1609de1bb9f21055459ab))
- **ios**: App Store readiness: privacy manifest, App Tracking Transparency prompt, encryption declaration, ATS and SKAdNetwork config([`2dd0395`](https://github.com/lyestarzalt/Dinar-Echange/commit/2dd0395a40bc08940656ac4634871eb00d57ee11))([`c09608f`](https://github.com/lyestarzalt/Dinar-Echange/commit/c09608fa378421dd4ce4f27f5a57d1f65eeef787))([`73fac33`](https://github.com/lyestarzalt/Dinar-Echange/commit/73fac33a280df2c0511d138d14d1313dd76f88dc))

### Bugs fixed:

- **offline**: last known rates now load when offline (up to 7 days old); before, the app showed the error screen unless the cache was from that same morning([`263d4b5`](https://github.com/lyestarzalt/Dinar-Echange/commit/263d4b5dc275df8e8ddc9ba5c3e98f67ee2d3ee8))
- **cache**: rates fetched before the 09:00 update are no longer kept all day; old cache entries are deleted instead of piling up([`263d4b5`](https://github.com/lyestarzalt/Dinar-Echange/commit/263d4b5dc275df8e8ddc9ba5c3e98f67ee2d3ee8))
- **ads**: no more extra interstitial requests on every screen visit, and no new banner request each time the keyboard opens([`2210508`](https://github.com/lyestarzalt/Dinar-Echange/commit/22105088098a1b2ec8e3d5fd2796b7ec9475472e))
- **ios**: tracking and notification permission prompts no longer compete, so the ATT prompt always appears([`2210508`](https://github.com/lyestarzalt/Dinar-Echange/commit/22105088098a1b2ec8e3d5fd2796b7ec9475472e))
- **notifications**: background push handler is kept in release builds([`2210508`](https://github.com/lyestarzalt/Dinar-Echange/commit/22105088098a1b2ec8e3d5fd2796b7ec9475472e))
- **converter**: buy and sell rates were inverted, so conversions came out about 1.3% too generous in both directions([`ee5cece`](https://github.com/lyestarzalt/Dinar-Echange/commit/ee5cece4c83a774bfcfc9b2176196290d5923e03))
- **graph**: hero now shows the value of the point you scrub to, and y-axis labels no longer clip([`4271440`](https://github.com/lyestarzalt/Dinar-Echange/commit/4271440df619a375b64e70332e044434eb868ee5))
- **graph**: errors were re-thrown after being handled([`0a1a026`](https://github.com/lyestarzalt/Dinar-Echange/commit/0a1a026ea1239df1e9094e6b597f59dafb0b2b6e))
- **navigation**: white flash when switching tabs and between screens([`c26d2ee`](https://github.com/lyestarzalt/Dinar-Echange/commit/c26d2ee33f768f00d080609e20849e410e8959d8))([`826fda4`](https://github.com/lyestarzalt/Dinar-Echange/commit/826fda4b2ea2430e804e8ede494751105cdcb1a9))
- **convert**: two-row swap animation restored with corrected layout([`12aa209`](https://github.com/lyestarzalt/Dinar-Echange/commit/12aa20975a843f922e81b1c2df60824755de8df5))
- **settings**: About sheet and Cupertino sheet rendering fixes([`5126a2c`](https://github.com/lyestarzalt/Dinar-Echange/commit/5126a2cbca0595a152b4db96412cd0c15e8b9d57))([`ef1e72e`](https://github.com/lyestarzalt/Dinar-Echange/commit/ef1e72ec97e046922b120743ac1b5f4548e17b35))
- **legal**: terms and privacy screens no longer create an extra app state each time they open([`a530480`](https://github.com/lyestarzalt/Dinar-Echange/commit/a530480a9d9fdeabb17712dd906b12d50ab1d949))
- **l10n**: 4 translation errors fixed and 2 hardcoded strings translated([`1e22017`](https://github.com/lyestarzalt/Dinar-Echange/commit/1e2201787ab8df4765da85977f4825e9197df3b8))
- **design**: hero simplified, rectangular flags restored, EUR kept as the default([`1aceafe`](https://github.com/lyestarzalt/Dinar-Echange/commit/1aceafe75adf4937108b043a1accac23c47d211a))

### Performance:

- **startup**: auth and App Check removed from the cold-start path; Remote Config fetches in the background([`c7ab222`](https://github.com/lyestarzalt/Dinar-Echange/commit/c7ab222ae78450e3bd5b447066785a63ca77afce))([`18341f9`](https://github.com/lyestarzalt/Dinar-Echange/commit/18341f9bf9fac4664fe2e3e2665c5fd2c8ccfbf9))
- **rendering**: formatter cache, repaint boundaries, flag precaching and narrower rebuilds([`5f11637`](https://github.com/lyestarzalt/Dinar-Echange/commit/5f116379800e2ef6dcbe4ec517960335477efe55))([`028e294`](https://github.com/lyestarzalt/Dinar-Echange/commit/028e294a67a4c9a561ca6598e8b1e1239c89d03c))
- **navigation**: removed the delay before tab switches and the add-currency screen([`821e0a2`](https://github.com/lyestarzalt/Dinar-Echange/commit/821e0a28a60aeebf84e89be74ac6952fdc1e8f66))
- **fcm**: re-subscribes to the notification topic only when the app language changes([`e18393e`](https://github.com/lyestarzalt/Dinar-Echange/commit/e18393ea8739144dea582a94425c191a59d45520))

### Under the hood:

- **sdk**: Flutter 3.50.1 / Dart 3.14.0; Android Gradle Plugin 9.3.1, Gradle 9.5.0, Kotlin 2.4.20
- **deps**: removed unused `firebase_auth`, which no longer compiled with Kotlin 2.4.20
- **monitoring**: Crashlytics replaced by Sentry, with events tagged by release and environment; FCM token removed from logs([`21e4a41`](https://github.com/lyestarzalt/Dinar-Echange/commit/21e4a4132a32472803f6aec301c7ad054f4504a4))([`e192b77`](https://github.com/lyestarzalt/Dinar-Echange/commit/e192b77dfe1acc78f8f8c68ea3a333d54b468f3b))
- **firebase**: App Check removed; Firebase packages bumped together to the latest minor versions([`1336f38`](https://github.com/lyestarzalt/Dinar-Echange/commit/1336f383a9b4c60a0016945e1d25c13ded28cf4c))([`3c8c6ed`](https://github.com/lyestarzalt/Dinar-Echange/commit/3c8c6eda851760e3e8406f662f31db0f30274bdf))
- **sdk**: earlier move to Flutter 3.47 with updated Android and iOS native tooling([`ea6c822`](https://github.com/lyestarzalt/Dinar-Echange/commit/ea6c8225c5a3c7a21a55fd2fc43c8a4633cf268f))([`963d782`](https://github.com/lyestarzalt/Dinar-Echange/commit/963d7823336845c99dee985291496f7d72d4beef))([`97135f6`](https://github.com/lyestarzalt/Dinar-Echange/commit/97135f60839601a055bd5b96b26c32f88fa006ca))
- **quality**: strict analyzer mode; CI analyzes and runs tests on every push and PR([`f7edb29`](https://github.com/lyestarzalt/Dinar-Echange/commit/f7edb29d4fa2cabc9f340174d84242e62854a08d))([`04b3017`](https://github.com/lyestarzalt/Dinar-Echange/commit/04b3017e00803b8aa48b670946483f6c6726744e))
- **tests**: 88 unit tests (up from none) covering the converter, models, cache, rates parsing, graph, Firestore parsing and logging([`87ca524`](https://github.com/lyestarzalt/Dinar-Echange/commit/87ca524011e995b6ea11bcd41a9e4abc0ad524ae))([`44f49f3`](https://github.com/lyestarzalt/Dinar-Echange/commit/44f49f34bd09e42d8db888623c7274d453060ad0))([`540866b`](https://github.com/lyestarzalt/Dinar-Echange/commit/540866b2f3f60aac86ccb458e6c7f185c77ba5fd))

## 1.4.8 (2024-12-30)

### New feature:

- **logging**: add logging functionality to graph components([`505ff5a`](https://github.com/lyestarzalt/Dinar_watch/commit/505ff5ab68df361f8ba2dc8cf8c31c204084dfd8)) (by Lyes Tarzalt)
- **graph**: add trend colors for line graph visualization([`749b828`](https://github.com/lyestarzalt/Dinar_watch/commit/749b8283436ef14fd3b893143c15a6771dfdae7b)) (by Lyes Tarzalt)
- add animation to custom line graph rendering([`1563480`](https://github.com/lyestarzalt/Dinar_watch/commit/15634801ede18df28d69f714a156bfe4278f3b9a)) (by Lyes Tarzalt)
- CustomLineGraph additional configuration options and improved rendering([`dda276b`](https://github.com/lyestarzalt/Dinar_watch/commit/dda276b8eb4934cbe7fa8501ce2f4d7a41b9219d)) (by Lyes Tarzalt)
- custome line graph([`b1fba08`](https://github.com/lyestarzalt/Dinar_watch/commit/b1fba088ed4d73d213d59be7c6610caf68cffd42)) (by Lyes Tarzalt)

### Bugs fixed:

- conversion calculation not updating when switching currency direction([`3bd277a`](https://github.com/lyestarzalt/Dinar_watch/commit/3bd277a02501dd7c5276b47557e85cede7798d2f)) (by Lyes)
- improve error handling for fetching exchange rates and historical data([`3992081`](https://github.com/lyestarzalt/Dinar_watch/commit/3992081989890660c0730b2334b4e82dd161e566)) (by Lyes)
- **i18n**: update translations for about section and error messages across multiple languages([`8f7d3c6`](https://github.com/lyestarzalt/Dinar_watch/commit/8f7d3c694d255d3b301b2e72d18f385014d1de35)) (by Lyes)
- **i18n**: update multilingual content for clarity and consistency([`79ec7a5`](https://github.com/lyestarzalt/Dinar_watch/commit/79ec7a5f3d5d72da34a6387d81d15d411083fdcc)) (by Lyes)
- update text formatting to display one decimal place in line graph painter([`42bd9ef`](https://github.com/lyestarzalt/Dinar_watch/commit/42bd9effa15f235241e20e0d48abb47816e05c90)) (by Lyes Tarzalt)
- handle edge cases and prevent NaN values in line graph rendering([`f0420ed`](https://github.com/lyestarzalt/Dinar_watch/commit/f0420ed072836669769651f40ac949fc2f24fae2)) (by Lyes Tarzalt)

## 1.4.7 (2024-12-15)

### New feature:

- enhance currency input widget with improved layout and input formatting([`9c174bb`](https://github.com/lyestarzalt/Dinar_watch/commit/9c174bb43f4cfc8d0a283edac70ddce447e88c3d)) (by Lyes Tarzalt)
- enhance input formatter to handle empty input and limit decimal places([`020ecc3`](https://github.com/lyestarzalt/Dinar_watch/commit/020ecc3e7426825a38b2f470aa4691bca4779097)) (by Lyes Tarzalt)
- Improve button selection UI([`5ca60cc`](https://github.com/lyestarzalt/Dinar_watch/commit/5ca60cc6274f7d0be1879245612ff08b0fb8f5e8)) (by Lyes Tarzalt)

### Bugs fixed:

- increase font size for currency list item text([`65bf7a1`](https://github.com/lyestarzalt/Dinar_watch/commit/65bf7a1a2067dbe1c6369f07527fbd09de85dc31)) (by Lyes Tarzalt)

## 1.4.6 (2024-11-02)

### New feature:

- Display both buy and sell values on currency tile([`666204e`](https://github.com/lyestarzalt/Dinar_watch/commit/666204e58ac1a36038fac12e82a2a4a9748014c3)) (by Lyes Tarzalt)

### Bugs fixed:

- double add banner showing on graph page([`14b4446`](https://github.com/lyestarzalt/Dinar_watch/commit/14b44463323146bfb81da073cf9539c8ed94bbe2)) (by Lyes Tarzalt)
- swap currencies button is too big([`2d04ffc`](https://github.com/lyestarzalt/Dinar_watch/commit/2d04ffc94509aa39834e0a535ee2f5fef259c3e9)) (by Lyes Tarzalt)
- graph select currency button obscured ad view([`1335e9f`](https://github.com/lyestarzalt/Dinar_watch/commit/1335e9fa43ae8d59654602969afad4737cb2ae84)) (by Lyes Tarzalt)

## 1.3.9 (2024-06-14)

### Bugs fixed:

- revert back to prev workflow without generating changelog([`1cb87e2`](https://github.com/lyestarzalt/Dinar_watch/commit/1cb87e2a378c354764d611ab868d470c913da173)) (by Lyes)
- Must provide either input tag OR (fromTag and toTag)([`ebe351c`](https://github.com/lyestarzalt/Dinar_watch/commit/ebe351c2d412a81c91dbbfa331dae6661f5f9486)) (by Lyes)
- Generate Changelog github actions fails because the tag is not created yet([`0c681e8`](https://github.com/lyestarzalt/Dinar_watch/commit/0c681e86a3b73f80ef0ed998c0d8bcfb1c17d2c2)) (by Lyes)

## 1.3.8 (2024-06-14)

### New feature:

- show selected currencies at top of list([`6f8d3ca`](https://github.com/lyestarzalt/Dinar_watch/commit/6f8d3ca29cce49b909bdca2822bb1a506e00f105)) (by Lyes)
- add Currency information  in the AppBar([`8f000fd`](https://github.com/lyestarzalt/Dinar_watch/commit/8f000fd1469e49c91ef0f271e9097aafce8cf657)) (by Lyes)

## 1.3.7 (2024-06-14)

## 1.3.5 (2024-06-12)

## 1.3.4 (2024-06-11)

### Bugs fixed:

- Accessibility issue reported by Google play([`b303a72`](https://github.com/lyestarzalt/Dinar_watch/commit/b303a723fce62e02743b438569a828d60b5d9800)) (by Lyes)

## 1.3.3 (2024-06-11)

### Bugs fixed:

- network fetch timing to exclude cache hits([`9cdbd93`](https://github.com/lyestarzalt/Dinar_watch/commit/9cdbd9390bd901da74f9ed90f6c62e780fda28c8)) (by Lyes)

## 1.3.2 (2024-06-11)

### New feature:

- Enhance event logging across the app([`7af35f7`](https://github.com/lyestarzalt/Dinar_watch/commit/7af35f7a40814674a47e8db450d51c67e898e9bc)) (by Lyes)

## 1.3.1 (2024-06-11)

### Bugs fixed:

- add back intl8 for currency list appbar([`5eaebc1`](https://github.com/lyestarzalt/Dinar_watch/commit/5eaebc1352a3b591378f44f984a6d009bc07d109)) (by Lyes)
- currencies not loading on first start, and graph provider used after it was disposed.([`d4322a7`](https://github.com/lyestarzalt/Dinar_watch/commit/d4322a78e4448f24f35c60b1ef7651b4df5f6594)) (by Lyes)

## 1.3.0 (2024-06-10)

### New feature:

- Fetching and displaying official exchange rates([`7385d90`](https://github.com/lyestarzalt/Dinar_watch/commit/7385d901e59adfcb339b22e5a222b9e7b3f8ad1f)) (by Lyes)

### Bugs fixed:

- intl generates in wrong dir, setup script for windows did not work.([`8778e74`](https://github.com/lyestarzalt/Dinar_watch/commit/8778e74b24de9ecbbc0909669d6bc62bfb49dc47)) (by Lyes)

## 1.2.4 (2024-05-27)

## 1.2.3 (2024-05-27)

### Bugs fixed:

- Could not find package `build_runner`([`5af46c5`](https://github.com/lyestarzalt/Dinar_watch/commit/5af46c5fc7215ec846e270b9948b94ccdc7a8133)) (by Lyes)
- onslide delete does not save pref + update flutter to 3.22([`fc4e4d4`](https://github.com/lyestarzalt/Dinar_watch/commit/fc4e4d40ba400e5931d7a863f83931f5539c3616)) (by Lyes)

## 1.2.2 (2024-05-03)

## v1.2.2 (2024-05-03)

### New feature:

- debug and release config from env for android + debug log + appcheck WIP([`95d92c4`](https://github.com/lyestarzalt/Dinar_watch/commit/95d92c47e4cb5d23dd1dcc218868d0306e16c1e7)) (by Lyes Tarzalt)
- add user terms and condition agreement([`ad293be`](https://github.com/lyestarzalt/Dinar_watch/commit/ad293be9f68f3ef7d16624663f94fc0c138697aa)) (by Lyes Tarzalt)
- add slide to remove from the list([`c9904fc`](https://github.com/lyestarzalt/Dinar_watch/commit/c9904fc7166bbf0d1bfc166b8323fa5b808fd10e)) (by Lyes Tarzalt)
- ios works, added only portraite mode([`0acdb0e`](https://github.com/lyestarzalt/Dinar_watch/commit/0acdb0e83c8e85943c649da2101b3230d6a570fc)) (by Lyes Tarzalt)
- add refreshData to RefreshIndicator onRefresh([`636a756`](https://github.com/lyestarzalt/Dinar_watch/commit/636a75630d1f50829fde5a8bd5e86e47683de47e)) (by Lyes Tarzalt)
- ads works([`de9d884`](https://github.com/lyestarzalt/Dinar_watch/commit/de9d8842be5af118b87046303fc4519601391cd3)) (by Lyes Tarzalt)
- adaptive adbanner([`2955fef`](https://github.com/lyestarzalt/Dinar_watch/commit/2955fef1b9c455252dba633059245b7710abab79)) (by Lyes Tarzalt)
- app notification and appcheck([`f3d064b`](https://github.com/lyestarzalt/Dinar_watch/commit/f3d064bdce5b37bccca5ff8aa8dc5d6f568ff0b6)) (by Lyes Tarzalt)
- adding push notif with firebase...WIP([`a7309b1`](https://github.com/lyestarzalt/Dinar_watch/commit/a7309b188216a07842c317fa14af40bae5a52c93)) (by Lyes Tarzalt)
- proper number format based on local([`97160af`](https://github.com/lyestarzalt/Dinar_watch/commit/97160af413c2efafa715f31c2b61484cad7c5091)) (by Lyes Tarzalt)
- Implement info icon with detailed currency buy/sell explanation dialog([`52c22f4`](https://github.com/lyestarzalt/Dinar_watch/commit/52c22f43272f5c357eddb37805d2a4d1feddd8f0)) (by Lyes Tarzalt)
- Add max value input formatter to restrict numeric input in text fields([`9d1e2c3`](https://github.com/lyestarzalt/Dinar_watch/commit/9d1e2c3b362ca86fbdb1c65a918ac31d1f17ab5d)) (by Lyes Tarzalt)
- add date of currencies in the app bar([`efb813d`](https://github.com/lyestarzalt/Dinar_watch/commit/efb813dfe3323f5b972c822440be886617a19443)) (by Lyes Tarzalt)
- crashes are sent to firebase([`9afacb1`](https://github.com/lyestarzalt/Dinar_watch/commit/9afacb1ceb72bd9a5c5e8e8a6b1ec8a0f5c19316)) (by Lyes Tarzalt)
- number to words, still WIP but works for now([`c477834`](https://github.com/lyestarzalt/Dinar_watch/commit/c477834ac39bf5b0f521fcbab6e3b6e71cff439e)) (by Lyes Tarzalt)
- Added language selection persistence and passed selected language to MainScreen.([`7f30dbe`](https://github.com/lyestarzalt/Dinar_watch/commit/7f30dbe4b0fb679755b6112f31c7aebb33768460)) (by Lyes Tarzalt)
- dynamically switch locales within the app and updating the localization files with additional language options and translations([`f46af5d`](https://github.com/lyestarzalt/Dinar_watch/commit/f46af5db067159ee315ec9c2cac4b3ca7003419c)) (by Lyes Tarzalt)
- error page incase the user install the app but has not internet([`74b8f5c`](https://github.com/lyestarzalt/Dinar_watch/commit/74b8f5c5357bf2e7cd3fb84626a5f35b2c970f71)) (by Lyes Tarzalt)
- Added simulated pull-to-refresh  :)([`80c05f3`](https://github.com/lyestarzalt/Dinar_watch/commit/80c05f35644dbe2be2e17ca4f0a6f026c649c6f1)) (by Lyes Tarzalt)
- Implemented  back the reorderable list and maintain user-selected currency order([`beebb82`](https://github.com/lyestarzalt/Dinar_watch/commit/beebb8242ce845ea422b3f55fc9746176d45e5dd)) (by Lyes Tarzalt)
- Reorderable List([`fcf01a2`](https://github.com/lyestarzalt/Dinar_watch/commit/fcf01a27ca96ee9173bdb4fe9daf8b1184458d24)) (by Lyes Tarzalt)
- wrap root with Material([`4d95587`](https://github.com/lyestarzalt/Dinar_watch/commit/4d955873b8d241604bb61c1dfe3f9d6dbc0ce010)) (by Lyes Tarzalt)
- Replaced custom Flutter splash screen with flutter_native_splash([`0a3f4d0`](https://github.com/lyestarzalt/Dinar_watch/commit/0a3f4d0236ccdcfeb1ae2ec6c3681638236497ce)) (by Lyes Tarzalt)
- Implement animated splash screen with logo fade-in and preload Firestore data([`0117d9e`](https://github.com/lyestarzalt/Dinar_watch/commit/0117d9e13a33a465893d410d38fdca8e0fe83089)) (by Lyes Tarzalt)
- make the dot in graph bigger + exposed param([`7914c60`](https://github.com/lyestarzalt/Dinar_watch/commit/7914c602b2818d1a08dbd54dc42d7f5beaa54349)) (by Lyes Tarzalt)

### Bugs fixed:

- list tiles are too thin([`9e781ae`](https://github.com/lyestarzalt/Dinar_watch/commit/9e781ae8c8b7d811308cca937ca91f95a515c675)) (by Lyes)
- search on empty list + remove safetynet + add gms.permission.AD_ID([`607ab30`](https://github.com/lyestarzalt/Dinar_watch/commit/607ab3035fd821cc66f8544e2ab4231a01c048a9)) (by Lyes Tarzalt)
- appcheck right after firebase init + asset name change([`16c3b02`](https://github.com/lyestarzalt/Dinar_watch/commit/16c3b0258d86aeb7847553b380a3e224a068df67)) (by Lyes Tarzalt)
- slow app start and rm es, zh, de lang([`e723c5e`](https://github.com/lyestarzalt/Dinar_watch/commit/e723c5e7b9b940c20ef57758279f21774c160961)) (by Lyes Tarzalt)
- Asynchronously initialize Firebase Messaging to reduce app startup time([`3fe18cd`](https://github.com/lyestarzalt/Dinar_watch/commit/3fe18cd5919d09e6ac60c95b90c3ed6951a239ea)) (by Lyes Tarzalt)
- loading screen was not showinf when changing currecnies in graph view([`ea64a2f`](https://github.com/lyestarzalt/Dinar_watch/commit/ea64a2f59707ca5bf73739cdef84889b1be1e394)) (by Lyes Tarzalt)
- adbanner widget alraedy in widget tree([`e336507`](https://github.com/lyestarzalt/Dinar_watch/commit/e336507684a03163d9b698abb413dbdeb0c35417)) (by Lyes Tarzalt)
- pages names were not appearing on firebase analy([`bc0d144`](https://github.com/lyestarzalt/Dinar_watch/commit/bc0d144969eb7af417f58ecfe20c6b25cc29f14d)) (by Lyes Tarzalt)
- expneded in convert cuasing error([`2c4e2a8`](https://github.com/lyestarzalt/Dinar_watch/commit/2c4e2a871069f7416ea6889ddc87322862dac5e0)) (by Lyes Tarzalt)
- we did not fetch the correct cache for graph data + make the error widget fill the parent size([`8f84dd0`](https://github.com/lyestarzalt/Dinar_watch/commit/8f84dd0d29d2ce1cbf0b579b49276c9a2eb0e32d)) (by Lyes Tarzalt)
- graph view showing error for a moment([`baf6377`](https://github.com/lyestarzalt/Dinar_watch/commit/baf63775de18ad38ccfb27e855bfa857e0b1563d)) (by Lyes Tarzalt)
- history data was not loading([`ff745ab`](https://github.com/lyestarzalt/Dinar_watch/commit/ff745abe6bbcc37afeaee1405a730f3fe8bf9ba0)) (by Lyes Tarzalt)
- textfield in add currencies didnt work properly and graph line didnt update on index touch([`45af9c3`](https://github.com/lyestarzalt/Dinar_watch/commit/45af9c3ed51907dffacc05ee463824d79c56d2f8)) (by Lyes Tarzalt)
- currency list from cache is empty sometimes, add check if the list is not empty([`d2bbb41`](https://github.com/lyestarzalt/Dinar_watch/commit/d2bbb418fd8870714aa91fe3f616756ed99eda68)) (by Lyes Tarzalt)
- the theme was not saving, take 2.([`a383975`](https://github.com/lyestarzalt/Dinar_watch/commit/a383975be6347b9c301cf59f6f29bdc27e407212)) (by Lyes Tarzalt)
- Theme not saved([`3591d2e`](https://github.com/lyestarzalt/Dinar_watch/commit/3591d2e44ff45bb72b6f95ea29ae0e8fd9d5560e)) (by Lyes Tarzalt)
- load saved theme mod and extract theme selection widget([`a6df0c7`](https://github.com/lyestarzalt/Dinar_watch/commit/a6df0c7a7607c763465fbd9857aa193500806d42)) (by Lyes Tarzalt)
- language dialogue not showing the selected language after app rerun([`f7d17f3`](https://github.com/lyestarzalt/Dinar_watch/commit/f7d17f380d9a1fce61a2b88fb6458c08ff0ba6e1)) (by Lyes Tarzalt)
- Order of currencies remain the same if click on save without adding/removing([`87aef8d`](https://github.com/lyestarzalt/Dinar_watch/commit/87aef8d2701fff81119085464307581328d441df)) (by Lyes Tarzalt)
- force some widgets to be LTR([`5fa4eb9`](https://github.com/lyestarzalt/Dinar_watch/commit/5fa4eb9eafbfb5293a0061bc041ce359b3d5230c)) (by Lyes Tarzalt)
- cache validation  to prevent storing empty history + UI states for loading, success, and error scenarios,([`cd76fed`](https://github.com/lyestarzalt/Dinar_watch/commit/cd76fed50ca8f33327e52a577b173a9af1d28e3b)) (by Lyes Tarzalt)
- app bar color([`6858cac`](https://github.com/lyestarzalt/Dinar_watch/commit/6858cac76c38244e0d311f9f9daea4021591e253)) (by Lyes Tarzalt)
- Prevent caching empty history on fetch error in getCurrencyHistory([`ae2c628`](https://github.com/lyestarzalt/Dinar_watch/commit/ae2c628939874dc29ed9315f68d8e094af3c1179)) (by Lyes Tarzalt)
- save order of the list([`ec31110`](https://github.com/lyestarzalt/Dinar_watch/commit/ec311109a6054880bc6f594992dc084f08f6a1d8)) (by Lyes Tarzalt)
- nav bar was too short and logo path([`b3972c7`](https://github.com/lyestarzalt/Dinar_watch/commit/b3972c753e3861928ee2f1a9d65f9e0614d3b86a)) (by Lyes Tarzalt)
- currency search box with focus node and correct color([`fdb375f`](https://github.com/lyestarzalt/Dinar_watch/commit/fdb375f1f33df2470aa4089ddb000429ca59185f)) (by Lyes Tarzalt)
- conversion start with non dzd currency + fix flag size([`4ec0a2a`](https://github.com/lyestarzalt/Dinar_watch/commit/4ec0a2ad68fc8235cdf1c4b46be268dc28b076f0)) (by Lyes Tarzalt)
- give more space to Currency Value in list tile and make the flags fit better in the box([`809052e`](https://github.com/lyestarzalt/Dinar_watch/commit/809052e54d512509c32591c792728750c129b325)) (by Lyes Tarzalt)
- theme not changing in settings page([`03bd2a1`](https://github.com/lyestarzalt/Dinar_watch/commit/03bd2a1646069897565186b81eaaa103b444c1c2)) (by Lyes Tarzalt)
- list filter was returning wrong item([`f90b195`](https://github.com/lyestarzalt/Dinar_watch/commit/f90b1951e9b9028f457f9a037bf272fd8913ab9e)) (by Lyes Tarzalt)

### Revert:

- back to simple list([`ece3390`](https://github.com/lyestarzalt/Dinar_watch/commit/ece3390882050bf5b20405df154067f8bb4847cd))