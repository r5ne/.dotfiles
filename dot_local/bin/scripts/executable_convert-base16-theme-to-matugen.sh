#!/bin/sh
set -eu

[ $# -ge 1 ] || { printf 'Usage: %s <scheme.yaml> [output_name]\n' "$0" >&2; exit 2; }
src="$1"
[ -f "$src" ] || { printf 'File not found: %s\n' "$src" >&2; exit 1; }

THEME_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/matugen/themes"
mkdir -p "$THEME_DIR"

name="${2:-$(basename "$src" | sed 's/\.[^.]*$//')}"
out="$THEME_DIR/${name}.json"

awk -v name="$name" '
function tok(k, v, comma) {
    printf "    \"%s\": { \"dark\": { \"color\": \"%s\" }, \"default\": { \"color\": \"%s\" }, \"light\": { \"color\": \"%s\" } }%s\n",
        k, v, v, v, comma
}
/base0[0-9A-Fa-f][[:space:]]*:/ {
    line = $0
    sub(/#.*/, "", line) # strip YAML trailing comments only after finding hex
    match($0, /base0[0-9A-Fa-f]/)
    key = toupper(substr($0, RSTART, RLENGTH))
    if (match($0, /#[0-9A-Fa-f]{6}/)) {
        c[key] = tolower(substr($0, RSTART, RLENGTH))
    } else if (match($0, /"[0-9A-Fa-f]{6}"/) || match($0, /\x27[0-9A-Fa-f]{6}\x27/)) {
        c[key] = "#" tolower(substr($0, RSTART + 1, 6))
    }
}
END {
    if (!("BASE00" in c) || !("BASE0D" in c)) {
        print "Invalid Base16 file: missing base00..base0F hex keys" > "/dev/stderr"
        exit 1
    }
    b00 = c["BASE00"]; b01 = c["BASE01"]; b02 = c["BASE02"]; b03 = c["BASE03"]
    b04 = c["BASE04"]; b05 = c["BASE05"]; b06 = c["BASE06"]; b07 = c["BASE07"]
    b08 = c["BASE08"]; b09 = c["BASE09"]; b0A = c["BASE0A"]; b0B = c["BASE0B"]
    b0C = c["BASE0C"]; b0D = c["BASE0D"]; b0E = c["BASE0E"]; b0F = c["BASE0F"]

    printf "{\n  \"theme_name\": \"%s\",\n  \"is_static\": true,\n  \"colors\": {\n", name

    # Material 3 Surface & Structural Hierarchy
    tok("background",                b00, ",")
    tok("on_background",             b05, ",")
    tok("surface",                   b00, ",")
    tok("surface_dim",               b01, ",")
    tok("surface_bright",            b03, ",")
    tok("surface_container_lowest",  b01, ",")
    tok("surface_container_low",     b01, ",")
    tok("surface_container",         b02, ",")
    tok("surface_container_high",    b02, ",")
    tok("surface_container_highest", b03, ",")
    tok("surface_variant",           b02, ",")
    tok("surface_tint",              b0E, ",")
    tok("on_surface",                b05, ",")
    tok("on_surface_variant",        b04, ",")
    tok("outline",                   b04, ",")
    tok("outline_variant",           b02, ",")
    tok("inverse_surface",           b05, ",")
    tok("inverse_on_surface",        b00, ",")
    tok("inverse_primary",           b07, ",")
    tok("scrim",                     "#000000", ",")
    tok("shadow",                    "#000000", ",")

    # Primary (Mauve/Purple in Catppuccin)
    tok("primary",                   b0E, ",")
    tok("on_primary",                b00, ",")
    tok("primary_container",         b02, ",")
    tok("on_primary_container",      b05, ",")
    tok("primary_fixed",             b0E, ",")
    tok("primary_fixed_dim",         b0E, ",")
    tok("on_primary_fixed",          b00, ",")
    tok("on_primary_fixed_variant",  b01, ",")

    # Secondary (Blue in Catppuccin)
    tok("secondary",                 b0D, ",")
    tok("on_secondary",              b00, ",")
    tok("secondary_container",       b02, ",")
    tok("on_secondary_container",    b05, ",")
    tok("secondary_fixed",           b0D, ",")
    tok("secondary_fixed_dim",       b0D, ",")
    tok("on_secondary_fixed",        b00, ",")
    tok("on_secondary_fixed_variant",b01, ",")

    # Tertiary (Teal/Flamingo in Catppuccin)
    tok("tertiary",                  b0C, ",")
    tok("on_tertiary",               b00, ",")
    tok("tertiary_container",        b02, ",")
    tok("on_tertiary_container",     b05, ",")
    tok("tertiary_fixed",            b09, ",")
    tok("tertiary_fixed_dim",        b0C, ",")
    tok("on_tertiary_fixed",         b00, ",")
    tok("on_tertiary_fixed_variant", b01, ",")

    # Error (Red in Catppuccin)
    tok("error",                     b08, ",")
    tok("on_error",                  b00, ",")
    tok("error_container",           b02, ",")
    tok("on_error_container",        b08, ",")

    # Full 16-Color ANSI Terminal Palette (Red, Green, Yellow, Blue, Magenta, Cyan, White)
    tok("ansi_0",  b00, ",")
    tok("ansi_1",  b08, ",")
    tok("ansi_2",  b0B, ",")
    tok("ansi_3",  b0A, ",")
    tok("ansi_4",  b0D, ",")
    tok("ansi_5",  b0E, ",")
    tok("ansi_6",  b0C, ",")
    tok("ansi_7",  b05, ",")
    tok("ansi_8",  b03, ",")
    tok("ansi_9",  b08, ",")
    tok("ansi_10", b0B, ",")
    tok("ansi_11", b09, ",")
    tok("ansi_12", b0D, ",")
    tok("ansi_13", b0E, ",")
    tok("ansi_14", b0C, ",")
    tok("ansi_15", b06, "")

    printf "  }\n}\n"
}' "$src" > "$out"

printf 'Generated %s\n' "$out"
