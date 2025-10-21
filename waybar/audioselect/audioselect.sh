#!/usr/bin/env bash

dir="$HOME/.config/waybar/powermenu"
theme='powermenu.css'
config="$dir/config"

# Get current default sink name
current_sink="$(pactl info | awk -F': ' '/Default Sink/ {print $2}')"

# Build lines like: "Description:::sink_name"
mapfile -t entries < <(pactl list sinks | awk '
  /^Sink #/        { idx=$3 }
  /Name:/          { name=$2 }
  /Description:/   {
    desc=$0
    sub(/Description: /,"",desc)
    sub(/ (Analog|Digital) Stereo.*/,"",desc)
    gsub(/^[ \t]+|[ \t]+$/,"",desc)
    print desc "::: " name
  }
')

max_show=5
display=("${entries[@]:0:max_show}")

# Build options with checkmark on current sink
options=""
for e in "${display[@]}"; do
    desc="${e%%:::*}"
    name="${e##*::: }"
    if [[ "$name" == "$current_sink" ]]; then
        options+="✔ $desc"$'\n'
    else
        options+="$desc"$'\n'
    fi
done
options="${options%$'\n'}"

# Compute width from visible lines (without :::name)
max_len=0
while IFS= read -r line; do
    [[ ${#line} -gt $max_len ]] && max_len=${#line}
done <<< "$options"
width=$((max_len * 8))

wofi_cmd() {
    pkill wofi
    wofi --dmenu \
        --conf "$config" \
        --style "$dir/$theme" \
        --location 3 \
        --lines "${#display[@]}" \
        --width "$width"
}

chosen_desc="$(echo -e "$options" | wofi_cmd)"
if [[ -n "$chosen_desc" ]]; then
    clean_desc="${chosen_desc/#✔ /}"
    sink_name="$(printf "%s\n" "${display[@]}" | grep "^${clean_desc}:::" | sed 's/.*::: //')"
    pactl set-default-sink "$sink_name"
    sleep 0.1
    mapfile -t inputs < <(pactl list short sink-inputs | awk '{print $1}')
    for i in "${inputs[@]}"; do
        pactl move-sink-input "$i" "$sink_name"
    done
fi
