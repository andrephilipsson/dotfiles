function scratch --description 'Start a shell in a temporary directory'
    set -l scratch_dir (mktemp -d); or return
    echo "Spawning subshell in scratch directory:"
    echo "  $scratch_dir"

    pushd $scratch_dir
    $__fish_bin_dir/fish
    set -l shell_status $status
    popd

    echo "Removing scratch directory"
    command rm -rf -- $scratch_dir
    return $shell_status
end
