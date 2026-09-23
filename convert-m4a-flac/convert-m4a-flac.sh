#!/usr/bin/env bash
set -Eeuo pipefail

usage() {
    cat <<'EOF'
Usage: convert-m4a-flac.sh [--apply] [--delete-source] MUSIC_ROOT

Scans for .m4a files that contain FLAC audio and extracts the audio into a
proper .flac container without re-encoding it.

  default          Dry run; print eligible files only.
  --apply          Create validated .flac files and retain each source as
                   <name>.m4a.original.
  --delete-source  With --apply, remove the source after validation instead.
EOF
}

apply=false
delete_source=false
root=""

while (($#)); do
    case "$1" in
        --apply)
            apply=true
            ;;
        --delete-source)
            delete_source=true
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        --*)
            printf 'Unknown option: %s\n' "$1" >&2
            usage >&2
            exit 2
            ;;
        *)
            if [[ -n "$root" ]]; then
                printf 'Only one music root may be specified.\n' >&2
                exit 2
            fi
            root="$1"
            ;;
    esac
    shift
done

if [[ -z "$root" || ! -d "$root" ]]; then
    usage >&2
    exit 2
fi

if [[ "$delete_source" == true && "$apply" != true ]]; then
    printf '%s\n' '--delete-source requires --apply.' >&2
    exit 2
fi

for command in ffmpeg ffprobe; do
    if ! command -v "$command" >/dev/null 2>&1; then
        printf 'Required command not found: %s\n' "$command" >&2
        exit 1
    fi
done

scanned=0
eligible=0
converted=0
failed=0

while IFS= read -r -d '' source; do
    ((scanned += 1))
    codec=$(ffprobe -v error -select_streams a:0 \
        -show_entries stream=codec_name -of default=nw=1:nk=1 -- "$source" || true)

    if [[ "${codec,,}" != "flac" ]]; then
        continue
    fi

    ((eligible += 1))
    destination="${source%.*}.flac"
    printf '%s -> %s\n' "$source" "$destination"

    if [[ "$apply" != true ]]; then
        continue
    fi

    if [[ -e "$destination" ]]; then
        printf 'Skipping because destination exists: %s\n' "$destination" >&2
        ((failed += 1))
        continue
    fi

    temporary="${destination}.partial.flac"
    rm -f -- "$temporary"

    if ! ffmpeg -hide_banner -nostdin -loglevel error -i "$source" \
        -map 0:a:0 -c:a copy -map_metadata 0 "$temporary"; then
        printf 'FFmpeg extraction failed: %s\n' "$source" >&2
        rm -f -- "$temporary"
        ((failed += 1))
        continue
    fi

    output_codec=$(ffprobe -v error -select_streams a:0 \
        -show_entries stream=codec_name -of default=nw=1:nk=1 -- "$temporary" || true)
    output_duration=$(ffprobe -v error -show_entries format=duration \
        -of default=nw=1:nk=1 -- "$temporary" || true)

    if [[ "${output_codec,,}" != "flac" ]] || \
       ! awk -v duration="$output_duration" 'BEGIN { exit !(duration > 0) }'; then
        printf 'Output validation failed: %s\n' "$source" >&2
        rm -f -- "$temporary"
        ((failed += 1))
        continue
    fi

    mv -- "$temporary" "$destination"
    touch -r "$source" "$destination"

    if [[ "$delete_source" == true ]]; then
        rm -- "$source"
    else
        mv -- "$source" "${source}.original"
    fi

    ((converted += 1))
done < <(find "$root" -type f -iname '*.m4a' -print0)

printf 'Scanned: %d; eligible FLAC-in-M4A: %d; converted: %d; failed: %d\n' \
    "$scanned" "$eligible" "$converted" "$failed"

if ((failed > 0)); then
    exit 1
fi
