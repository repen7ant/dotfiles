#
# ~/.bashrc
#
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'

export JAVA_HOME="/usr/lib/jvm/default"
export EDITOR=nvim
export PATH="$PATH:/home/ilya/.local/bin:$HOME/scripts"
export PATH=~/.npm-global/bin:$PATH

eval "$(starship init bash)"
eval "$(zoxide init bash)"

if [ -z "$SSH_AUTH_SOCK" ]; then
    eval "$(ssh-agent -s 2>/dev/null)" >/dev/null 2>&1
    ssh-add ~/.ssh/id_ed25519 2>/dev/null
fi

fastfetch

function y() {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
    yazi "$@" --cwd-file="$tmp"
    if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
        builtin cd -- "$cwd"
    fi
    rm -f -- "$tmp"
}

function proj {
    local git_dir="$HOME/git"
    local selected
    selected=$(ls "$git_dir" | fzf --preview "ls $git_dir/{}")
    [ -n "$selected" ] && y "$git_dir/$selected"
}

function wifi {
    nmcli device wifi rescan 2>/dev/null
    sleep 2
    local list
    list=$(nmcli -f SSID,SIGNAL,SECURITY device wifi list | tail -n +2)
    local selected_line
    selected_line=$(echo "$list" | fzf --prompt="wifi> ")
    [ -z "$selected_line" ] && return 1
    local line_num
    line_num=$(echo "$list" | grep -nF "$selected_line" | head -1 | cut -d: -f1)
    local ssid
    ssid=$(nmcli -t -f SSID device wifi list | tail -n +1 | sed -n "${line_num}p")
    nmcli connection up "$ssid" 2>/dev/null || echo "can't connect to $ssid"
}

function dc() {
    local args=()
    if [ -f "docker-compose.dev.yaml" ]; then
        args=(-f docker-compose.dev.yaml)
    elif [ -f "docker-compose.dev.yml" ]; then
        args=(-f docker-compose.dev.yml)
    fi
    docker compose "${args[@]}" "$@"
}

alias up="dc up -d"
alias down="dc down"
alias logs="dc logs -f"

alias vpn="sudo /usr/local/bin/vpn-toggle"

splitcue() {
    for cue in "$@"; do
        d=$(dirname "$cue")
        mapfile -t flacs < <(find "$d" -maxdepth 1 -iname '*.flac' ! -name '[0-9][0-9] - *')
        [ ${#flacs[@]} -ne 1 ] && {
            echo "skip: $cue"
            continue
        }
        f=${flacs[0]}
        if file -b "$cue" | grep -q UTF-16; then
            enc=UTF-16
        elif iconv -f UTF-8 -t UTF-8 "$cue" &>/dev/null; then
            enc=UTF-8
        else enc=CP1251; fi
        c=$(mktemp)
        iconv -f $enc -t UTF-8 "$cue" | sed 's/^\xEF\xBB\xBF//; s/\r$//' >"$c"
        shnsplit -O always -f "$c" -o "flac flac --ignore-chunk-sizes -s -o %f -" -t "%n - %t" -d "$d" "$f" &&
            rm -f "$d"/00\ -\ pregap.flac &&
            cuetag.sh "$c" "$d"/[0-9][0-9]\ -\ *.flac &&
            rm "$f" "$cue"
        rm -f "$c"
    done
}

golive() {
    local yt=gYOf9aBVIVo
    ({
        declare -A seen
        timeout 30 niri msg -j event-stream |
            jq --unbuffered -r '.WindowOpenedOrChanged.window // empty
                | ((.app_id // "") | ascii_downcase) as $a
                | (if $a | test("prismlauncher") then 1
                   elif $a | test("^(com\\.obsproject\\.studio|obs)$") then 3
                   elif $a | test("feishin") then 4
                   else empty end) as $ws
                | "\(.id) \($ws)"' |
            while read -r id ws; do
                [ -n "${seen[$id]}" ] && continue
                seen[$id]=1
                niri msg action move-window-to-workspace --window-id "$id" --focus false "$ws"
            done
    } &>/dev/null &)
    for app in prismlauncher obs feishin; do
        setsid -f "$app" &>/dev/null
    done
    setsid -f helium-browser --new-window \
        https://dashboard.twitch.tv/u/emrysmaybe/stream-manager \
        "https://studio.youtube.com/video/$yt/livestreaming" \
        https://www.twitch.tv/popout/emrysmaybe/chat \
        "https://studio.youtube.com/live_chat?is_popout=1&v=$yt" &>/dev/null
}
shopt -s globstar

alias ls='eza --icons --group-directories-first'
alias ll='eza -la --icons --git --group-directories-first'
alias lt='eza -T -L 2 --icons'
