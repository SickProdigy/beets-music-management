# Update untagged library profile

This profile updates metadata inside an existing Lidarr-managed music library.
It does not copy, move, rename, link, or delete music files.

The initial import is intentionally interactive and skips uncertain matches.
Test it against a small album directory before processing the full library:

```bash
beet -c /config/update-untagged/config.yaml import /music/Artist/Album
```

The profile:

- requires normal Beets album matching instead of ignoring missing tracks;
- writes corrected metadata in place;
- preserves existing genres and combines them with MusicBrainz and Last.fm;
- limits the resulting genre list to seven entries;
- calculates ReplayGain with FFmpeg;
- adds AcoustID fingerprints when available;
- retrieves synced lyrics and embedded cover art when available;
- leaves all naming and directory organization to Lidarr.

FLAC streams stored inside M4A containers need a separate lossless extraction
step before this profile is run. Metadata configuration alone cannot repair the
container structure.
