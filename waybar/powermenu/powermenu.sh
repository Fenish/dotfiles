#!/usr/bin/env bash

# Paths
dir="$HOME/.config/waybar/powermenu"
theme='powermenu.css'
config="$dir/config"

# Options
shutdown='   Shutdown'
reboot='   Reboot'
lock=' 󰌾  Lock'
suspend=' 󰒲  Suspend'
logout=' 󰍃  Logout'

# wofi CMD
wofi_cmd() {
	pkill wofi
	wofi --dmenu \
		--conf "$config" \
		--style "${dir}/${theme}" \
		--location 3 \
		--lines 5 \
		--width 140
}

# Pass variables to wofi dmenu
run_wofi() {
	echo -e "$shutdown\n$reboot\n$logout\n$suspend\n$lock" | wofi_cmd
}

# Actions
chosen="$(run_wofi)"
case ${chosen} in
    $shutdown) systemctl poweroff ;;
    $reboot) systemctl reboot ;;
    $lock) hyprlock ;;
    $suspend) 
		mpc -q pause
		amixer set Master mute
		systemctl suspend ;;
    $logout)
		if [[ "$XDG_SESSION_TYPE" == "wayland" ]]; then
			killall Hyprland
		else
			killall "$DESKTOP_SESSION"
		fi ;;
esac
