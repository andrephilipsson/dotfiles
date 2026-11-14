status is-interactive; or return

# Keep Git off the interactive path: a background fish scans the repository and
# returns the result in a universal variable, which redraws the prompt.
set -g _prompt_refresh 1
set -g _prompt_directory
set -g _prompt_git
set -g _prompt_git_pid
set -g _prompt_duration
set -g _prompt_git_result _prompt_git_$fish_pid

function _prompt_preexec --on-event fish_preexec
    set -g _prompt_refresh 1
end

# Runs before each new prompt, but not when the prompt only redraws.
function _prompt_measure --on-event fish_prompt
    set -g _prompt_duration
    # An empty Enter ran nothing, so it has no duration.
    test $_prompt_refresh = 1; and test "$CMD_DURATION" -gt 1000 2>/dev/null; or return

    set -l seconds (math --scale 0 $CMD_DURATION / 1000)
    set -l duration
    if test $seconds -ge 86400
        set -a duration (math --scale 0 $seconds / 86400)d
        set seconds (math $seconds % 86400)
    end
    if test $seconds -ge 3600
        set -a duration (math --scale 0 $seconds / 3600)h
        set seconds (math $seconds % 3600)
    end
    if test $seconds -ge 60
        set -a duration (math --scale 0 $seconds / 60)m
        set seconds (math $seconds % 60)
    end
    set -g _prompt_duration (string join ' ' $duration {$seconds}s)
end

function _prompt_git_start
    set -g _prompt_refresh 0
    # Discard pending work before starting a check for this prompt/directory.
    test -n "$_prompt_git_pid"; and command kill $_prompt_git_pid 2>/dev/null

    # Keep the last result during refresh, but never carry it to another
    # directory.
    if test "$_prompt_directory" != "$PWD"
        set -g _prompt_directory $PWD
        set -g _prompt_git
        set -l result $$_prompt_git_result
        test "$result[1]" = "$PWD"; and set -g _prompt_git $result[2]
    end

    # The prompt waits for its output to close, so the job must not inherit it.
    fish --private --command '
        set -l output (command git --no-optional-locks status --porcelain=v2 --branch --no-ahead-behind --untracked-files=normal 2>/dev/null)
        set -l branch (string replace --regex --filter "^# branch\.head " "" -- $output)
        if test "$branch" = "(detached)"
            set branch (string replace --regex --filter "^# branch\.oid " "" -- $output | string sub --length 7)
        end
        if string match --quiet --invert --regex "^# " -- $output
            set branch "$branch ●"
        end
        set --universal $argv[1] $PWD "$branch"
    ' $_prompt_git_result </dev/null >/dev/null 2>&1 &
    set -g _prompt_git_pid $last_pid
    disown $last_pid
end

function _prompt_git_done --on-variable $_prompt_git_result
    set -l result $$_prompt_git_result
    # Ignore a result for a directory the shell has already left.
    test "$result[1]" = "$PWD"; or return
    set -g _prompt_git $result[2]
    commandline -f repaint
end

function _prompt_exit --on-event fish_exit
    set -eU $_prompt_git_result
end

function fish_prompt
    set -l last_status $status
    # A redraw only needs the cached result, unless a key binding changed the
    # directory without running a command.
    if test $_prompt_refresh = 1 -o "$_prompt_directory" != "$PWD"
        _prompt_git_start
    end

    set -l indicators
    jobs -q; and set -a indicators '*'
    test $last_status -ne 0; and set -a indicators '!'
    set -l git
    test -n "$_prompt_git"; and set git (set_color 808080)$_prompt_git(set_color normal)' '

    echo -n -s (set_color --bold blue) (prompt_pwd -d 0) (set_color normal) \
        (set_color --bold yellow) $indicators (set_color normal) ' ' \
        $git (set_color --bold red) '❯' (set_color normal) ' '
end

function fish_right_prompt
    test -n "$_prompt_duration"; or return
    echo -n -s (set_color 808080) $_prompt_duration (set_color normal)
end
