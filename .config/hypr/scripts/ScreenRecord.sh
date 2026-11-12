#!/bin/bash
# /* ---- 💫 https://github.com/JaKooLit 💫 ---- */  ##
# Screen recording toggle (wf-recorder)
# First invocation starts recording, next invocation stops it.
# --area   (default) select a region with slurp
# --screen record the entire currently focused monitor

sDIR="$HOME/.config/hypr/scripts"
notify_cmd="notify-send -h string:x-canonical-private-synchronous:record-notify -u low"

time=$(date "+%d-%b_%H-%M-%S")
dir="$HOME/Videos"
file="ScreenRecord_${time}.mp4"

# stop recording if already running
stop_rec() {
    if pgrep -f "wf-recorder" > /dev/null; then
        pkill -INT wf-recorder
        ${notify_cmd} "󰑋  Recording Stopped."
        "${sDIR}/Sounds.sh" --screenrecord
        return 0
    fi
    return 1
}

# start recording, either a slurp region or the focused monitor
start_rec() {
    if [[ "$1" == "--screen" ]]; then
        monitor=$(hyprctl -j monitors | jq -r '.[] | select(.focused == true) | .name')
        if [[ -z "$monitor" ]]; then
            ${notify_cmd} "󰑋  Recording Cancelled."
            exit 1
        fi
        ${notify_cmd} "󰑋  Recording '${monitor}' Started..."
        rec_args=(-o "$monitor")
    else
        geometry=$(slurp)
        if [[ -z "$geometry" ]]; then
            ${notify_cmd} "󰑋  Recording Cancelled."
            exit 1
        fi
        ${notify_cmd} "󰑋  Recording Started..."
        rec_args=(-g "$geometry")
    fi
    if [[ ! -d "$dir" ]]; then
        mkdir -p "$dir"
    fi
    "${sDIR}/Sounds.sh" --screenrecord
    wf-recorder "${rec_args[@]}" -f "${dir}/${file}"
    # after recording ends, notify + open the folder
    if [[ -e "${dir}/${file}" ]]; then
        ${notify_cmd} "󰑋  Recording Saved to ~/Videos."
        "${sDIR}/Sounds.sh" --screenshot
    else
        ${notify_cmd} "󰑋  Recording NOT Saved."
    fi
}

if stop_rec; then
    exit 0
else
    start_rec "$1"
fi

exit 0
