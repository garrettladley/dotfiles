function awake --description 'Prevent idle sleep for N hours (default: 8)'
    set -l hours 8
    if set -q argv[1]
        set hours $argv[1]
    end

    if test (count $argv) -gt 1; or not string match --quiet --regex '^(\d+(\.\d+)?|\.\d+)$' -- "$hours"
        echo 'usage: awake [hours]' >&2
        return 2
    end

    set -l seconds (math --scale=0 "$hours * 3600")
    if test "$seconds" -le 0
        echo 'awake: hours must be greater than 0' >&2
        return 2
    end

    echo "Awake until "(date -v+"$seconds"S '+%a %H:%M')"; press Ctrl-C to stop early."
    caffeinate -i -t $seconds
end
