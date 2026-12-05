#!/bin/sh
set -eu

base_matugen_context() {
    cat <<'EOF'
{"is_static":false,"is_pinned":false,"colors":{
  "pinned_2":{"dark":{"color":"#000000"},"default":{"color":"#000000"},"light":{"color":"#000000"}},
  "pinned_3":{"dark":{"color":"#000000"},"default":{"color":"#000000"},"light":{"color":"#000000"}},
  "pinned_10":{"dark":{"color":"#000000"},"default":{"color":"#000000"},"light":{"color":"#000000"}},
  "pinned_11":{"dark":{"color":"#000000"},"default":{"color":"#000000"},"light":{"color":"#000000"}},
  "ansi_0":{"dark":{"color":"#000000"},"default":{"color":"#000000"},"light":{"color":"#000000"}},
  "ansi_1":{"dark":{"color":"#000000"},"default":{"color":"#000000"},"light":{"color":"#000000"}},
  "ansi_2":{"dark":{"color":"#000000"},"default":{"color":"#000000"},"light":{"color":"#000000"}},
  "ansi_3":{"dark":{"color":"#000000"},"default":{"color":"#000000"},"light":{"color":"#000000"}},
  "ansi_4":{"dark":{"color":"#000000"},"default":{"color":"#000000"},"light":{"color":"#000000"}},
  "ansi_5":{"dark":{"color":"#000000"},"default":{"color":"#000000"},"light":{"color":"#000000"}},
  "ansi_6":{"dark":{"color":"#000000"},"default":{"color":"#000000"},"light":{"color":"#000000"}},
  "ansi_7":{"dark":{"color":"#000000"},"default":{"color":"#000000"},"light":{"color":"#000000"}},
  "ansi_8":{"dark":{"color":"#000000"},"default":{"color":"#000000"},"light":{"color":"#000000"}},
  "ansi_9":{"dark":{"color":"#000000"},"default":{"color":"#000000"},"light":{"color":"#000000"}},
  "ansi_10":{"dark":{"color":"#000000"},"default":{"color":"#000000"},"light":{"color":"#000000"}},
  "ansi_11":{"dark":{"color":"#000000"},"default":{"color":"#000000"},"light":{"color":"#000000"}},
  "ansi_12":{"dark":{"color":"#000000"},"default":{"color":"#000000"},"light":{"color":"#000000"}},
  "ansi_13":{"dark":{"color":"#000000"},"default":{"color":"#000000"},"light":{"color":"#000000"}},
  "ansi_14":{"dark":{"color":"#000000"},"default":{"color":"#000000"},"light":{"color":"#000000"}},
  "ansi_15":{"dark":{"color":"#000000"},"default":{"color":"#000000"},"light":{"color":"#000000"}}
}}
EOF
}

build_tertiary_override() {
    awk -v hex="$1" -v mode="${2:-exact}" '
    function hex2dec(s,   i, c, v, n) {
        n = 0
        for (i = 1; i <= length(s); i++) {
            c = tolower(substr(s, i, 1))
            v = index("0123456789abcdef", c) - 1
            if (v >= 0) n = n * 16 + v
        }
        return n
    }
    function clamp(x) { return x < 0 ? 0 : (x > 1 ? 1 : x) }
    function abs(x) { return x < 0 ? -x : x }
    function hsl2hex(h, s, l,   c, x, m, r1, g1, b1, R, G, B) {
        l = clamp(l)
        c = (1 - abs(2 * l - 1)) * s
        x = c * (1 - abs(((h / 60) - 2 * int(h / 120)) - 1))
        m = l - c / 2
        if      (h < 60)  { r1 = c; g1 = x; b1 = 0 }
        else if (h < 120) { r1 = x; g1 = c; b1 = 0 }
        else if (h < 180) { r1 = 0; g1 = c; b1 = x }
        else if (h < 240) { r1 = 0; g1 = x; b1 = c }
        else if (h < 300) { r1 = x; g1 = 0; b1 = c }
        else              { r1 = c; g1 = 0; b1 = x }
        R = int(clamp(r1 + m) * 255 + 0.5)
        G = int(clamp(g1 + m) * 255 + 0.5)
        B = int(clamp(b1 + m) * 255 + 0.5)
        return sprintf("#%02x%02x%02x", R, G, B)
    }
    function tok(name, hd, hl, comma) {
        printf "\"%s\":{\"dark\":{\"color\":\"%s\"},\"default\":{\"color\":\"%s\"},\"light\":{\"color\":\"%s\"}}%s",
            name, hd, hd, hl, comma
    }
    BEGIN {
        gsub(/^#/, "", hex)
        r = hex2dec(substr(hex, 1, 2)) / 255
        g = hex2dec(substr(hex, 3, 2)) / 255
        b = hex2dec(substr(hex, 5, 2)) / 255

        mx = r; if (g > mx) mx = g; if (b > mx) mx = b
        mn = r; if (g < mn) mn = g; if (b < mn) mn = b
        d = mx - mn
        l = (mx + mn) / 2

        if (d == 0) {
            h = 0; s = 0
        } else {
            s = (l > 0.5) ? d / (2 - mx - mn) : d / (mx + mn)
            if      (mx == r) h = (g - b) / d + (g < b ? 6 : 0)
            else if (mx == g) h = (b - r) / d + 2
            else              h = (r - g) / d + 4
            h *= 60
        }

        mult = 1.0
        if      (mode == "soft")  mult = 0.75
        else if (mode == "muted") mult = 0.50
        else if (mode == "vivid") mult = 1.25
        s = clamp(s * mult)

        p2  = hsl2hex(h, s, (l - 0.07 < 0.04 ? 0.04 : l - 0.07))
        p3  = hsl2hex(h, s, l)
        p10 = hsl2hex(h, s, l + 0.05)
        p11 = hsl2hex(h, s, l + 0.11)
        on_t = (l > 0.55) ? "#11111b" : "#cdd6f4"

        printf "{\"is_pinned\":true,\"colors\":{"
        tok("pinned_2",           p2,  p2,  ",")
        tok("pinned_3",           p3,  p3,  ",")
        tok("pinned_10",          p10, p10, ",")
        tok("pinned_11",          p11, p11, ",")
        tok("tertiary",           p3,  hsl2hex(h, s, l * 0.65), ",")
        tok("on_tertiary",        on_t, "#ffffff", ",")
        tok("tertiary_container", hsl2hex(h, s, (l - 0.35 < 0.16 ? 0.16 : l - 0.35)), p11, ",")
        tok("tertiary_fixed",     p11, p11, ",")
        tok("tertiary_fixed_dim", p3,  p3,  "")
        printf "}}\n"
    }'
}

# Internal helper: apply a specific (scheme, index) pair live
if [ "${1:-}" = "--apply" ]; then
    type="$2"
    index="$3"
    state_dir="$4"
    canonical="$5"

    accent=""
    accent_type="exact"
    filter="Lanczos3"
    [ -f "$state_dir/accent" ] && IFS= read -r accent < "$state_dir/accent"
    [ -f "$state_dir/accent_type" ] && IFS= read -r accent_type < "$state_dir/accent_type"
    [ -f "$state_dir/filter" ] && IFS= read -r filter < "$state_dir/filter"

    awww img "$canonical" --filter "$filter" --transition-type none >/dev/null 2>&1

    if [ -n "$accent" ]; then
        merged_json=$(printf '%s\n%s\n' "$(base_matugen_context)" "$(build_tertiary_override "$accent" "$accent_type")" | jq -cs '.[0] * .[1]')
        matugen image -t "$type" --source-color-index "$index" --import-json-string "$merged_json" "$canonical"
    else
        matugen image -t "$type" --source-color-index "$index" --import-json-string "$(base_matugen_context)" "$canonical"
    fi
    exit 0
fi

# Internal helper: cycle accent_type
if [ "${1:-}" = "--cycle-accent-type" ]; then
    state_dir="$2"
    cur="exact"
    [ -f "$state_dir/accent_type" ] && IFS= read -r cur < "$state_dir/accent_type"
    case "$cur" in
        exact) next="soft" ;;
        soft)  next="muted" ;;
        muted) next="vivid" ;;
        *)     next="exact" ;;
    esac
    printf '%s\n' "$next" > "$state_dir/accent_type"
    exit 0
fi

# Internal helper: render fzf header with live truecolor swatch + accent scheme
if [ "${1:-}" = "--header" ]; then
    state_dir="$2"
    base="Up/Down: preview | Ctrl-A: hyprpicker | Ctrl-T: accent scheme | Ctrl-H: hex | Ctrl-X: clear | Ctrl-P: Nearest | Enter: save"
    atype="exact"
    [ -f "$state_dir/accent_type" ] && IFS= read -r atype < "$state_dir/accent_type"
    if [ -f "$state_dir/accent" ]; then
        IFS= read -r acc < "$state_dir/accent"
        h="${acc#\#}"
        r=$((0x$(printf '%.2s' "$h")))
        g=$((0x$(printf '%s' "$h" | cut -c3-4)))
        b=$((0x$(printf '%s' "$h" | cut -c5-6)))
        printf '%s\nPinned Accent: \033[48;2;%d;%d;%dm    \033[0m %s (%s)\n' "$base" "$r" "$g" "$b" "$acc" "$atype"
    else
        printf '%s\nPinned Accent: auto (extracted tertiary)\n' "$base"
    fi
    exit 0
fi

# Internal helper: expose wallpaper, run hyprpicker, and restore terminal
if [ "${1:-}" = "--pick-accent" ]; then
    state_dir="$2"
    canonical="$3"

    viewer_pid=""
    cleanup_picker() {
        [ -n "$viewer_pid" ] && kill "$viewer_pid" 2>/dev/null || true
    }
    trap cleanup_picker EXIT INT TERM

    if command -v swayimg >/dev/null 2>&1; then
        swayimg -F "$canonical" >/dev/null 2>&1 &
        viewer_pid=$!
        sleep 0.2
    elif command -v imv >/dev/null 2>&1; then
        imv -f "$canonical" >/dev/null 2>&1 &
        viewer_pid=$!
        sleep 0.2
    elif command -v qview >/dev/null 2>&1; then
        qview "$canonical" >/dev/null 2>&1 &
        viewer_pid=$!
        sleep 0.25
    fi

    picked=""
    if command -v hyprpicker >/dev/null 2>&1; then
        picked=$(hyprpicker -n -f hex 2>/dev/null || true)
    fi
    if [ -z "$picked" ] && command -v grim >/dev/null 2>&1 && command -v slurp >/dev/null 2>&1 && command -v magick >/dev/null 2>&1; then
        point=$(slurp -p 2>/dev/null || true)
        if [ -n "$point" ]; then
            picked=$(grim -g "$point" -t ppm - | magick - -format '#%[hex:p{0,0}]' info: | cut -c1-7)
        fi
    fi
    if [ -z "$picked" ] && [ -n "${NIRI_SOCKET:-}" ]; then
        picked=$(niri msg pick-color 2>/dev/null | awk '/Hex:/ {print $2}')
    fi

    cleanup_picker
    trap - EXIT INT TERM

    case "$picked" in
        \#[0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F])
            printf '%s\n' "$picked" > "$state_dir/accent"
            ;;
    esac
    exit 0
fi

# Internal helper: manual #hex entry
if [ "${1:-}" = "--type-accent" ]; then
    state_dir="$2"
    printf '\nEnter #hex: ' >/dev/tty
    IFS= read -r hex_in </dev/tty
    case "$hex_in" in
        \#[0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F])
            printf '%s\n' "$hex_in" > "$state_dir/accent"
            ;;
    esac
    exit 0
fi

[ $# -ge 1 ] || { printf 'Usage: %s <image_path>\n' "$0" >&2; exit 2; }
canonical=$(realpath -- "$1")
[ -f "$canonical" ] || { printf 'File not found: %s\n' "$canonical" >&2; exit 1; }

state_dir=$(mktemp -d)
trap 'rm -rf "$state_dir"' EXIT

# Pre-load existing .meta settings if present
init_filter="Lanczos3"
case "$canonical" in *pixel*|*Pixel*) init_filter="Nearest" ;; esac
[ -f "$(dirname "$canonical")/.meta" ] && . "$(dirname "$canonical")/.meta"
[ -f "${canonical}.meta" ] && . "${canonical}.meta"

printf '%s\n' "${filter:-$init_filter}" > "$state_dir/filter"
printf '%s\n' "${accent_type:-exact}" > "$state_dir/accent_type"
[ -n "${accent:-}" ] && printf '%s\n' "$accent" > "$state_dir/accent"

# Extract up to 5 candidate colors (indices 0..4) from Matugen
hex_lines=$(matugen image-colors "$canonical" 2>/dev/null | grep -oE '#[0-9a-fA-F]{6}' | head -n 5 || true)

rows_file="$state_dir/rows"
schemes="scheme-neutral scheme-monochrome scheme-fidelity scheme-content scheme-tonal-spot"

for s in $schemes; do
    idx=0
    if [ -n "$hex_lines" ]; then
        for hex in $hex_lines; do
            h="${hex#\#}"
            r=$((0x$(printf '%.2s' "$h")))
            g=$((0x$(printf '%s' "$h" | cut -c3-4)))
            b=$((0x$(printf '%s' "$h" | cut -c5-6)))
            swatch=$(printf '\033[48;2;%d;%d;%dm    \033[0m' "$r" "$g" "$b")
            printf '%-18s | idx %d | %s %s\t%s\t%d\n' "$s" "$idx" "$swatch" "$hex" "$s" "$idx" >> "$rows_file"
            idx=$((idx + 1))
        done
    else
        while [ "$idx" -le 4 ]; do
            printf '%-18s | idx %d\t%s\t%d\n' "$s" "$idx" "$s" "$idx" >> "$rows_file"
            idx=$((idx + 1))
        done
    fi
done

selected=$(
    fzf --ansi \
        --delimiter='\t' \
        --with-nth=1 \
        --prompt="Matugen > " \
        --header="$("$0" --header "$state_dir")" \
        --bind="focus:execute-silent($0 --apply {2} {3} '$state_dir' '$canonical')" \
        --bind="ctrl-a:execute-silent($0 --pick-accent '$state_dir' '$canonical'; $0 --apply {2} {3} '$state_dir' '$canonical')+transform-header($0 --header '$state_dir')" \
        --bind="ctrl-t:execute-silent($0 --cycle-accent-type '$state_dir'; $0 --apply {2} {3} '$state_dir' '$canonical')+transform-header($0 --header '$state_dir')" \
        --bind="ctrl-h:execute($0 --type-accent '$state_dir')+execute-silent($0 --apply {2} {3} '$state_dir' '$canonical')+transform-header($0 --header '$state_dir')" \
        --bind="ctrl-x:execute-silent(rm -f '$state_dir/accent'; $0 --apply {2} {3} '$state_dir' '$canonical')+transform-header($0 --header '$state_dir')" \
        --bind="ctrl-p:execute-silent(
            if grep -q Nearest '$state_dir/filter'; then printf 'Lanczos3\n' > '$state_dir/filter'; else printf 'Nearest\n' > '$state_dir/filter'; fi
            $0 --apply {2} {3} '$state_dir' '$canonical'
        )" < "$rows_file"
) || exit 0

sel_type=$(printf '%s' "$selected" | cut -f2)
sel_index=$(printf '%s' "$selected" | cut -f3)
sel_accent=""
sel_accent_type="scheme-tonal-spot"
sel_filter="Lanczos3"
[ -f "$state_dir/accent" ] && IFS= read -r sel_accent < "$state_dir/accent"
[ -f "$state_dir/accent_type" ] && IFS= read -r sel_accent_type < "$state_dir/accent_type"
[ -f "$state_dir/filter" ] && IFS= read -r sel_filter < "$state_dir/filter"

{
    printf 'type="%s"\n' "$sel_type"
    printf 'index="%s"\n' "$sel_index"
    if [ -n "$sel_accent" ]; then
        printf 'accent="%s"\n' "$sel_accent"
        printf 'accent_type="%s"\n' "$sel_accent_type"
    fi
    [ "$sel_filter" = "Nearest" ] && printf 'filter="Nearest"\n'
} > "${canonical}.meta"

printf 'Saved %s.meta (type=%s, index=%s%s%s)\n' \
    "$canonical" "$sel_type" "$sel_index" \
    "${sel_accent:+, accent=$sel_accent ($sel_accent_type)}" \
    "$([ "$sel_filter" = "Nearest" ] && printf ', filter=Nearest')"
