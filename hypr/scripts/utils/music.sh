#!/usr/bin/env bash
# /* ---- 💫 https://github.com/JaKooLit 💫 ---- */  ##
# For Rofi Beats to play online Music or Locally save media files

# Directory local music folder
mDIR="$HOME/Music/"

# Directory for icons
iDIR="$HOME/.config/swaync/icons"

# Online Stations. Edit as required
declare -A online_music=(
  # Probando en zen browser
  ["Playlist 󰲹 - RetroWave"]="https://youtube.com/playlist?list=PLL3BWakT7rqX86diD3PgBkY1cBncKFfnT&si=scxgSiiUk-DJsvRa"
  ["Playlist 󰲹 | RetroTape - RetroRoom"]="https://youtube.com/playlist?list=PLb7eKBcY20J0&si=UOBpV1isnWC0lhsx"

  ["Playlist 󰲹 - Remixes Playlist"]="https://youtube.com/playlist?list=PLeqTkIUlrZXlSNn3tcXAa-zbo95j0iN-0"
  ["Playlist 󰲹 - Lo-Fi Rock"]="https://youtube.com/playlist?list=PLL3BWakT7rqX3at7Sot-9ZynNqK9LBThu&si=hRm9XKdjl3BwsjuY"
  ["Playlist 󰲹 - StarWars Epic Music"]="https://youtube.com/playlist?list=PL9PLUrw0CbcTK97xwPGVLs8EcZUIap54v&si=X87C_h0dCubTYLeG"
  ["Playlist 󰲹 - Gaming Music"]="https://youtube.com/playlist?list=PLL3BWakT7rqXF3T_LYfLBn0tyQcpeARzb&si=f_I7QftTzS8EL7KG"
  ["Playlist 󰲹 - Back To The 80s - Thanatos Mixes"]="https://youtube.com/playlist?list=PL_MHjKxnHz1vGIan1NvtfR1NLMk3qkG8j&si=_Pif0WAu6oGP3Tn-"
  ["Playlist 󰲹 - Symphonic Metal"]="https://youtube.com/playlist?list=PLL3BWakT7rqVs8s3ojHtxSzV_ZNFnBgIA&si=hy-4w4yk2S9-ZaO_"
  ["Playlist 󰲹 - Powerfull Score"]="https://youtube.com/playlist?list=PLL3BWakT7rqUlPBUUKzbHIMdCx5X7g76G&si=xHxRWZbYkB2p5Xkt"
  ["Playlist 󰲹 - Pirates of the Caribbean Score"]="https://youtube.com/playlist?list=PL263677A4D1B673E4&si=Inunh1JatIqQlwI-"

  ["Radio  | RetroWave Radio - ThePrimeThanatos"]="https://youtu.be/h-aqn3Lpur8"
  ["Radio  | Synthwave and Chillwave Radio"]="https://youtu.be/W-1azuktk9U"
  ["Radio  | Synthwave Radio - Lofi Girl"]="https://youtu.be/4xDzrJKXOOY"
#
  # Classic Radio
  ["Radio 󰐹 - Easy Rock 96.3"]="https://radio-stations-philippines.com/easy-rock"
  ["Radio 󰐹 - Shopping Classics 96.1"]="https://stream4.suenas.net/shoppingclassics"
  ["Radio 󰐹 - Aspen 93.7"]="https://sslstream.online:7001/stream"
  ["Radio 󰐹 - Rock And Pop 95.9"]="https://playerservices.streamtheworld.com/api/livestream-redirect/ROCKANDPOPAAC_SC"
)

# Populate local_music array with files from music directory and subdirectories
populate_local_music() {
  local_music=()
  filenames=()
  while IFS= read -r file; do
    local_music+=("$file")
    filenames+=("$(basename "$file")")
  done < <(find "$mDIR" -type f \( -iname "*.mp3" -o -iname "*.flac" -o -iname "*.wav" -o -iname "*.ogg" -o -iname "*.mp4" \))
}

# Picker: Noctalia's launcher (`noctalia dmenu`) when the shell is running,
# rofi otherwise (e.g. the waybar/hyprlang rollback session).
# Usage: menu <prompt> <rofi-config-name>   (items on stdin)
menu() {
  if [ -S "${XDG_RUNTIME_DIR}/noctalia-dmenu-${WAYLAND_DISPLAY:-wayland-1}.sock" ]; then
    noctalia dmenu -p "$1"
  else
    rofi -i -dmenu -config "$HOME/.config/rofi/$2.rasi" -p "$1"
  fi
}

# Function for displaying notifications
notification() {
  notify-send -u normal -i "$iDIR/music.png" "Playing: $@"
}

# Main function for playing local music
play_local_music() {
  populate_local_music

  # Prompt the user to select a song
  choice=$(printf "%s\n" "${filenames[@]}" | sort | menu "Local Music" config-rofi-Beats)

  if [ -z "$choice" ]; then
    exit 1
  fi

  # Find the corresponding file path based on user's choice and set that to play the song then continue on the list
  for ((i = 0; i < "${#filenames[@]}"; ++i)); do
    if [ "${filenames[$i]}" = "$choice" ]; then

      notification "$choice"

      # Play the selected local music file using mpv
      mpv --playlist-start="$i" --loop-playlist --vid=no "${local_music[@]}"

      break
    fi
  done
}

# Main function for shuffling local music
shuffle_local_music() {
  notification "Shuffle local music"

  # Play music in $mDIR on shuffle
  mpv --shuffle --loop-playlist --vid=no "$mDIR"
}

# Main function for playing online music
play_online_music() {
  choice=$(printf "%s\n" "${!online_music[@]}" | sort | menu "Online Music" config-rofi-Beats)

  if [ -z "$choice" ]; then
    exit 1
  fi

  link="${online_music[$choice]}"

  notification "$choice"

  # Play audio-only. Anonymous first: with logged-in Zen cookies YouTube now
  # answers "The page needs to be reloaded" (seen 2026-12-13, yt-dlp 2026.08.19).
  # Only if mpv could not play the link (exit 2, e.g. a bot check) retry with
  # the Zen cookies; a stop via pkill (exit 4) or a normal quit does not retry.
  local rc=0
  play_online "$link" || rc=$?
  if [ "$rc" -eq 2 ]; then
    local profile
    profile=$(zen_profile_dir)
    if [ -n "$profile" ]; then
      notify-send -u low -i "$iDIR/music.png" "Retrying with Zen cookies"
      play_online "$link" --ytdl-raw-options=cookies-from-browser="firefox:$profile"
    fi
  fi
}

# mpv for an online link; extra mpv options after the link.
play_online() {
  local link=$1
  shift
  mpv --shuffle --vid=no --ytdl-format="bestaudio/best" \
    --script-opts=ytdl_hook-ytdl_path=yt-dlp "$@" "$link"
}

# Zen's default profile dir from profiles.ini (its random prefix changes when
# the profile is recreated, so never hardcode it). Empty if none is found.
zen_profile_dir() {
  local ini="$HOME/.config/zen/profiles.ini" path
  [ -f "$ini" ] || return 0
  path=$(awk -F= '/^\[/{p=""} /^Path=/{p=$2} /^Default=1/{if(p!=""){print p; exit}}' "$ini")
  [ -z "$path" ] && path=$(awk -F= '/^Path=/{print $2; exit}' "$ini")
  [ -z "$path" ] && return 0
  case "$path" in
  /*) echo "$path" ;;
  *) echo "$HOME/.config/zen/$path" ;;
  esac
}

# Check if an online music process is running and send a notification, otherwise run the main function
pkill mpv && notify-send -u low -i "$iDIR/music.png" "Music stopped" || {

  # Prompt the user to choose between local and online music
  user_choice=$(printf "Play from Online Stations\nPlay from Music Folder\nShuffle Play from Music Folder" | menu "Select music source" config-rofi-Beats-menu)

  case "$user_choice" in
  "Play from Music Folder")
    play_local_music
    ;;
  "Play from Online Stations")
    play_online_music
    ;;
  "Shuffle Play from Music Folder")
    shuffle_local_music
    ;;
  *)
    echo "Invalid choice"
    ;;
  esac
}
