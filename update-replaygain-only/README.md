# Update ReplayGain Only

This maintenance profile recalculates ReplayGain metadata without changing
audio samples or any unrelated tags. It does not identify releases, rename,
move, copy, transcode, fetch artwork, download lyrics, or alter genres.

The configured target is **-14 LUFS**, which is 4 dB louder than the standard
ReplayGain 2.0 target of -18 LUFS. This is intended for players such as Amperfy
that apply ReplayGain directly but do not offer a playback preamp. To use the
standard target instead, change both `targetlevel` and `r128_targetlevel` from
`93` to `89` before scanning.

## Requirements

- The repository is mounted at `/config` in the Beets container.
- The existing music library is mounted read-write at `/music`.
- FFmpeg is available in the container. The LinuxServer Beets image includes it.
- Back up the library before a full scan. ReplayGain is metadata-only, but it
  still rewrites tags inside the audio files.

## 1. Validate the profile

```bash
docker exec -it -u abc beets \
  beet -c /config/update-replaygain-only/config.yaml version

docker exec -it -u abc beets \
  beet -c /config/update-replaygain-only/config.yaml config
```

## 2. Catalog the library without writing tags

The dedicated database is intentionally separate from every other Beets
profile. `-A` imports files as-is, while `import.write: no` prevents changes to
the files during cataloging.

Test with one artist first:

```bash
docker exec -it -u abc beets \
  beet -c /config/update-replaygain-only/config.yaml \
  import -A "/music/Kodak Black"
```

Catalog the complete library after the test succeeds:

```bash
docker exec -it -u abc beets \
  beet -c /config/update-replaygain-only/config.yaml import -A /music
```

Cataloging can be repeated. Incremental import skips files already recorded in
this profile's database.

## 3. Preview calculations without writing files

`-a` calculates track and album gain together. `-f` replaces values already in
the profile database. `-W` prevents writing the calculated values to files.

```bash
docker exec -it -u abc beets \
  beet -c /config/update-replaygain-only/config.yaml \
  replaygain --threads 4 -a -f -W 'albumartist:"Kodak Black"'
```

## 4. Write ReplayGain for the test artist

```bash
docker exec -it -u abc beets \
  beet -c /config/update-replaygain-only/config.yaml \
  replaygain --threads 4 -a -f -w 'albumartist:"Kodak Black"'
```

At a -14 LUFS target, a Kodak Black track previously tagged around `-9.1 dB`
for -18 LUFS should be retagged near `-5.1 dB`. Small differences between
scanners are normal.

Trigger a Navidrome library scan and test playback before continuing.

## 5. Update the complete catalog

```bash
docker exec -it -u abc beets \
  beet -c /config/update-replaygain-only/config.yaml \
  replaygain --threads 4 -a -f -w
```

Do not remove `-a`: album mode writes both track and album values. Amperfy
currently uses track gain, while album-capable players can use album gain to
preserve the intended loudness differences within an album.

## Restoring standard ReplayGain

Change both target settings to `89`, then rerun the final command with `-f`.
Disabling ReplayGain in a player also restores original playback loudness
because this profile never changes the encoded audio samples.
