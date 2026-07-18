#!/bin/bash

# Aliases
alias mci='mvn clean install'
alias mcit='mvn clean install -DskipTests'

# Functions
function mcisub() {
    local parent_dir="."
    local skip_tests=false

    for arg in "$@"; do
        case "$arg" in
            "-st")
                skip_tests=true
                ;;
            *)
                parent_dir="$arg"
                ;;
        esac
    done

    if [ ! -d "$parent_dir" ]; then
        echo "Usage: mcisub <parent_directory> [-st]"
        echo "Error: '$parent_dir' is not a directory"
        return 1
    fi

    local original_dir="$PWD"
    local failed=0

    for sub_dir in "$parent_dir"/*/; do
        [ -d "$sub_dir" ] || continue
        [ -f "${sub_dir}pom.xml" ] || continue

        echo "==> Building ${sub_dir}"
        pushd "$sub_dir" > /dev/null || continue

        if [ "$skip_tests" = true ]; then
            mvn clean install -DskipTests
        else
            mvn clean install
        fi
        local exit_code=$?

        popd > /dev/null

        if [ $exit_code -ne 0 ]; then
            echo "Build failed in: ${sub_dir}"
            failed=1
        fi
    done

    cd "$original_dir"

    if [ $failed -eq 0 ]; then
        echo "All subdirectory Maven builds completed successfully."
    else
        echo "One or more Maven builds failed."
        return 1
    fi
}