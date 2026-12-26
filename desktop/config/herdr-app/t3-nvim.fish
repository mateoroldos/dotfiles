#!/usr/bin/env fish

fish_add_path --path ~/.local/bin ~/.local/share/mise/shims

function show_editor --argument-names machine folder
    set -l name "vim · "(path basename -- "$folder")

    if not herdr-app status >/dev/null 2>&1
        herdr-app >/dev/null 2>&1 &
        for attempt in (seq 50)
            sleep 0.1
            herdr-app status >/dev/null 2>&1; and break
        end
    end

    set -l spaces (herdr-app ls | jq -r --arg machine "$machine" --arg folder "$folder" --arg name "$name" '
        .spaces[] | select((.machine // "") == $machine and .folder == $folder and .name == $name)
        | [.id, .tabs[0].id, .tabs[0].terminals[0].terminal] | @tsv')

    for space in $spaces
        set -l ids (string split \t -- "$space")
        # Herdr starts nvim through Fish, then replaces the wrapper with an interactive shell.
        if herdr-core get "$ids[3]" | jq -e '.foreground.argv | index("nvim") != null' >/dev/null
            herdr-app do space.select --id "$ids[1]" >/dev/null; or return 1
            herdr-app do tab.select --id "$ids[2]" >/dev/null
            return
        end
    end

    herdr-app do space.new --machine "$machine" --folder "$folder" --name "$name" --argv '["nvim"]' >/dev/null
end

while true
    herdr-core events --label t3vim=open | jq --unbuffered -j '
        .params | select(.type == "created")
        | select(.terminal | test("^(devbox/)?t[a-z0-9]+$"))
        | (.terminal | split("/") | .[:-1] | join("/")), "\u0000", .data.cwd, "\u0000"
    ' | while read -z machine; and read -z folder
        string match -q -- "$HOME" "$folder"; or string match -q -- "$HOME/*" "$folder"; or continue

        show_editor "$machine" "$folder"; or continue

        set -l window (niri msg -j windows | jq -r 'first(.[] | select(.app_id == "herdr-app") | .id)')
        test -n "$window"; and niri msg action focus-window --id "$window"
    end

    sleep 2
end
