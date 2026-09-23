# arr-scripts Beets configuration backup

This directory is a snapshot of the active Beets-related files maintained in
the `sickprodigy/arr-scripts` Lidarr integration.

The files here are reference copies. The canonical versions remain in the
`arr-scripts/lidarr` directory and are installed into Lidarr by its setup
script.

Included files:

- `beets-config.yaml`: pre-import tagging configuration used by the audio service.
- `beets-config-lidarr.yaml`: post-import configuration used by Lidarr's custom script.
- `beets-genre-whitelist.txt`: allowed genre names shared by the configurations.
- `BeetsTagger.bash`: Lidarr custom-script entry point.

The unsupported legacy postprocessor is intentionally excluded.
