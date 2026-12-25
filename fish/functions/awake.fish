function awake --description 'Prevent idle sleep in the background for N hours (default: 8)'
    set -l action 8
    if set -q argv[1]
        set action $argv[1]
    end

    if test (count $argv) -gt 1; or not string match --quiet --regex '^(\d+(\.\d+)?|\.\d+|status|off)$' -- "$action"
        echo 'usage: awake [hours | status | off]' >&2
        return 2
    end

    # Universal state is shared by every shell: pid, duration, end time.
    # Match the full command so a reused pid is never mistaken for ours.
    set -l running_pid
    if test (count $_awake_state) -eq 3
        set -l running_command (ps -o command= -p $_awake_state[1] | string trim)
        if test "$running_command" = "caffeinate -i -t $_awake_state[2]"
            set running_pid $_awake_state[1]
        end
    end

    switch $action
        case status
            if test -z "$running_pid"
                echo 'awake: off'
                return 1
            end
            echo "Awake until "(date -r $_awake_state[3] '+%a %H:%M')
            return 0
        case off
            if test -n "$running_pid"
                kill $running_pid
                or return
            end
            set --erase --universal _awake_state
            echo 'awake: off'
            return 0
    end

    set -l seconds (math --scale=0 "$action * 3600")
    if test "$seconds" -le 0
        echo 'awake: hours must be greater than 0' >&2
        return 2
    end

    nohup caffeinate -i -t $seconds </dev/null >/dev/null 2>&1 &
    set -l new_pid $last_pid
    disown $new_pid

    set -l ends_at (math (date +%s) + $seconds)
    set --universal _awake_state $new_pid $seconds $ends_at
    if test -n "$running_pid"
        kill $running_pid
    end

    echo "Awake until "(date -r $ends_at '+%a %H:%M')"; run 'awake off' to stop early."
end
