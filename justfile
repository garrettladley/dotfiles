set shell := ["bash", "-euo", "pipefail", "-c"]

shell_files := "install.sh macos/defaults.sh tests/install.sh"
fish_files := "fish/config.fish fish/functions/*.fish"
json_files := "t3code/settings.json zed/settings.json"

format: (_format "-w" "--write" "--write")

format-check: (_format "-d" "--check" "")

_format shfmt_mode fish_mode biome_mode:
    shfmt {{shfmt_mode}} -i 2 -ci {{shell_files}}
    fish_indent {{fish_mode}} {{fish_files}}
    biome format {{if biome_mode == "" { json_files } else { biome_mode + " " + json_files }}}

lint:
    shellcheck {{shell_files}}
    for file in {{fish_files}}; do fish --no-execute "$file"; done
    biome lint {{json_files}}

test:
    bash tests/install.sh

ci: format-check lint test
