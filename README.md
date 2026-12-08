<p align="center">
  <img src="Branding/Linory_Symbol_Gradient.svg" width="132" alt="Linory’s three-ribbon symbol">
</p>

<h1 align="center">Linory</h1>

<p align="center">Synced lyrics for Spotify and Apple Music, floating over your Mac desktop.</p>

<p align="center">
  <strong><a href="#install">Install Linory</a></strong> ·
  <a href="docs/USAGE.md">User guide</a> ·
  <a href="docs/DEVELOPMENT.md#build-from-source">Build from source</a>
</p>

<p align="center">
  <a href="https://ko-fi.com/varell"><img src="https://img.shields.io/badge/Tip_Linory_on_Ko--fi-FF5E5B?style=for-the-badge&logo=ko-fi&logoColor=white" alt="Tip on Ko-fi"></a>
</p>

![Illustration of Linory highlighting the current line of “Midnight Signals” over a mountain desktop at dusk.](Branding/README/lyrics-preview.jpg)

## While a song plays

Linory follows whichever desktop player is playing. Drag the lyrics to a corner, pin them to one desktop, or turn on **Click-through** to work in the window underneath. Press **⌥⇧L** to hide the overlay or bring it back.

- **Jump to a line.** Click a synced lyric to hear it again. With click-through off, hover over the overlay to pause, skip, or drag the scrubber.
- **Fall asleep to music.** Set the sleep timer for 15, 30, 45, or 60 minutes, or have it pause at the end of the track.

![The mini-player shows playback controls above the lyrics and chorus markers on the scrubber.](Branding/README/mini-player.jpg)

## Install

Linory targets **macOS 13 or later** and works with the **Spotify desktop app** or **Apple Music**. Testing so far covers one Mac. Intel hardware and the full macOS version range are unverified.

```sh
brew tap varell-co/linory https://github.com/Varell-co/Linory
brew trust varell-co/linory
brew install --cask linory
```

To update, run `brew upgrade --cask linory`. You can also download the ZIP from [GitHub Releases](https://github.com/Varell-co/Linory/releases), extract it, and open `Linory.app`.

> [!IMPORTANT]
> Linory is an ad-hoc-signed, unnotarized prototype. Install it only if you trust the source. The Homebrew cask clears quarantine for Linory only. If macOS blocks the ZIP build, follow [Apple’s instructions for opening an unidentified app](https://support.apple.com/guide/mac-help/open-a-mac-app-from-an-unidentified-developer-mh40616/mac).

Open Linory, play a song, and grant **Automation** access when macOS asks. Each player prompts separately. Lyrics work without connecting a Spotify account or entering an API key.

## Choose your player

In **Settings → General**, leave **Source** on **Auto** to follow the active player, or choose Spotify or Apple Music. Turn on **Auto-hide when nothing is playing** to hide the overlay three seconds after playback stops.

![Illustrated detail of General settings with Source set to Auto and auto-hide switched off.](Branding/README/settings-detail.jpg)

### Playback shortcuts on main

If you build from `main`, turn on **Settings → General → Playback shortcuts** to control the player Linory follows from any app. These shortcuts are off by default and were added after **v0.3.3**.

| Shortcut | Action |
| --- | --- |
| ⌥⇧P | Play or pause |
| ⌥⇧N | Next track |
| ⌥⇧B | Previous track |

## From the menu bar

### True Shuffle

Play through your Spotify Liked Songs or playlists you own or collaborate on. True Shuffle requires Spotify Premium and your own Spotify developer app. [Set up True Shuffle](docs/USAGE.md#true-shuffle)

![True Shuffle is open in the menu with Liked Songs selected and 8 of 129 tracks played.](Branding/README/true-shuffle.jpg)

### Listening history

Open **Your music** from the menu bar for listening time, top songs, and top artists. You can turn off or clear local history there.

![The Your music charts show listening time by day and listening patterns by hour.](Branding/README/listening-stats.jpg)

## Lyrics and privacy

Linory checks its local cache first. For an uncached song, it sends track metadata to LRCLIB. When only plain lyrics are available, **~ not synced** marks the estimated timing. Spotify artwork loads separately, listening history stays on your Mac, and Linory collects no app analytics. [Privacy and data](docs/PRIVACY.md)

---

Linory is a [Varell](https://varell.co) project built on [JulianRudrich/LyricsOverlay](https://github.com/JulianRudrich/LyricsOverlay). The [MIT license](LICENSE) covers the code. Third-party lyrics retain their own rights. Linory is independent of Spotify, Apple, and LRCLIB.

Linory is free and always will be. If it's useful to you, you can leave an optional tip on [Ko-fi](https://ko-fi.com/varell). It's tips only, nothing is for sale and you don't have to pay anything.

[Contributing](CONTRIBUTING.md) · [Development](docs/DEVELOPMENT.md) · [Release notes](RELEASE_NOTES.md)
