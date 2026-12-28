# Pricovery · Private Discovery

Pricovery brings videos, photos and GIFs from websites you choose into one iOS feed. It ranks posts on your device using your interests and viewing history. The app builds on [Palladium](https://github.com/tfourj/Palladium) by TfourJ.

**[Open the Pricovery source on `discover`](https://github.com/Diddian/Pricovery/tree/discover)** · [Roadmap for Builds 11–14](https://github.com/Diddian/Pricovery/blob/discover/ROADMAP.md) · [Feature guide and tests](https://github.com/Diddian/Pricovery/blob/discover/PRICOVERY.md) · [Test builds](https://github.com/Diddian/Pricovery/actions/workflows/build_ipa.yml?query=branch%3Adiscover)

Development takes place on `discover`. The app code on `main` is the Palladium baseline. Switch to `discover` before building Pricovery.

## Start a feed

1. Choose a profile and add a website, feed or media link. The first launch starts with an empty feed.
2. Swipe through **Tapes** or browse the two-column **Explore** grid. Tap an item to play it. Use feedback and interest tags to adjust what you see.
3. If a site shows previews, open its page in the browser. Use **Hide Distracting Items** to uncover the player. Open **Media list** to follow a thumbnail link or teach Pricovery where to find the full media.
4. Save links to **Library** for online replay. Bookmarks, likes, playlists and history belong to the current profile. Use **Download** when you want a local copy.

## Privacy and compatibility

Each profile has its own website sessions. A media selection rule can be reused across profiles for the same site. Pricovery keeps recommendations on the device. Your device still contacts the websites you add, and signing in lets a site associate requests with your account.

A supported media URL does not guarantee a browsable feed. What Pricovery can show depends on the links and streams a site exposes, your access and the playback formats available on iOS. Sign-in and verification remain interactive.

## Building and licensing

The [iOS workflow](https://github.com/Diddian/Pricovery/blob/discover/.github/workflows/build_ipa.yml) runs local media fixtures on the iOS Simulator before packaging an unsigned IPA. A test IPA needs signing before installation.

Pricovery retains the original Git history and [GNU GPL v3 license](LICENSE). See the [original Palladium documentation](https://github.com/Diddian/Pricovery/blob/65fc9a9761312687734603933acf861b41090f50/README.md) for the upstream project and its credits.

## Components

- [`yt-dlp`](https://github.com/yt-dlp/yt-dlp)
- [`gallery-dl`](https://github.com/mikf/gallery-dl)
- [`yt-dlp-apple-webkit-jsi`](https://github.com/grqz/yt-dlp-apple-webkit-jsi)
- [`yt-dlp-ejs`](https://github.com/yt-dlp/ejs)
- [`ffmpeg`](https://ffmpeg.org/)
- [`PythonKit`](https://github.com/pvieito/PythonKit)
- [`python-apple-support`](https://github.com/beeware/Python-Apple-support)
- [`LAME`](https://lame.sourceforge.io/)
- [`SwiftFFmpeg-iOS`](https://github.com/tfourj/SwiftFFmpeg-iOS)
- [`SwiftCurlCffi-iOS`](https://github.com/tfourj/SwiftCurlCffi-iOS)
- [`QuickJS-NG`](https://github.com/quickjs-ng/quickjs)
