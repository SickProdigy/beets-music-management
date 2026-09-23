# Convert M4A to FLAC with Beets

> [!CAUTION]
> Converting lossy AAC audio to FLAC does not recover discarded audio data or
> improve its quality. It creates a much larger file that will avoid further
> generational loss, but it is not equivalent to a lossless original.

This example uses the Beets `convert` plugin and FFmpeg to convert M4A files to
FLAC. Converted files are written to `/converted-m4a-flac`; the source library
under `/music` remains untouched.

## Requirements

- Beets with the built-in `convert` plugin
- FFmpeg available on `PATH`
- `/music`, `/config/convert-m4a-flac`, and `/converted-m4a-flac` mounted in the
  Beets container

Adjust those paths in `config.yaml` to match your installation.

## Catalog the source library

The conversion command works on files recorded in the Beets library database.
This import catalogs files without moving, renaming, retagging, or copying them:

```bash
beet -c /config/convert-m4a-flac/config.yaml import /music
```

## Preview M4A files

```bash
beet -c /config/convert-m4a-flac/config.yaml ls "path::(?i)\\.m4a$"
```

## Convert M4A files

```bash
beet -c /config/convert-m4a-flac/config.yaml convert "path::(?i)\\.m4a$"
```

Beets writes FLAC output using the configured paths, carries metadata into the
new files, and copies album art when converting albums. Review the destination
before replacing or deleting any source files.

## Optional FLAC-in-M4A repair

`convert-m4a-flac.sh` is a separate sidecar example for the unusual case where
an `.m4a` file already contains a FLAC stream. It remuxes that stream into a
native FLAC container without re-encoding it. Normal AAC and ALAC M4A files are
ignored by that script.

Dry run:

```bash
/config/convert-m4a-flac/convert-m4a-flac.sh /music
```

Convert while retaining each source as `.m4a.original`:

```bash
/config/convert-m4a-flac/convert-m4a-flac.sh --apply /music
```

Delete a source only after its FLAC output passes validation:

```bash
/config/convert-m4a-flac/convert-m4a-flac.sh --apply --delete-source /music
```
