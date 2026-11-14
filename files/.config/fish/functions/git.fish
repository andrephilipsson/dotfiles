# No arguments: status. `root`: change directory on a terminal, otherwise print
# the root. `root COMMAND...`: evaluate a command at the root without changing
# the caller's directory.
function git
    if test (count $argv) -eq 0
        command git status
    else if test "$argv[1]" = root
        set -l root

        if test "$(command git rev-parse --is-inside-git-dir 2>/dev/null)" = true
            if test "$(command git rev-parse --is-bare-repository)" = true
                set root (command git rev-parse --absolute-git-dir)
            else
                # Inside .git, assume the working tree is its parent directory.
                set root (command git rev-parse --git-dir)/..
            end
        else
            set root (command git rev-parse --show-superproject-working-tree 2>/dev/null)
            if test -z "$root"
                set root (command git rev-parse --show-toplevel 2>/dev/null)
            end
        end
        test -n "$root"; or set root $PWD

        if test (count $argv) -eq 1
            if test -t 1
                cd $root
            else
                printf '%s\n' $root
            end
        else
            pushd $root; or return
            eval $argv[2..]
            set -l command_status $status
            popd
            return $command_status
        end
    else
        command git $argv
    end
end
