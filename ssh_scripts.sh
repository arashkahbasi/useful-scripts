#!/bin/bash

# ssh-agent environment is dumped here and sourced every session
SSH_AGENT_ENV_FILE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/running_sshagent.sh"
SSH_KEY_PATH="${SSH_KEY_PATH:-$HOME/.ssh/id_rsa_github}"

function _ssh_agent_alive() {
    [ -n "$SSH_AGENT_PID" ] || return 1
    local comm
    comm=$(ps -p "$SSH_AGENT_PID" -o comm= 2>/dev/null)
    [[ "$comm" == *ssh-agent* ]]
}

# Functions
function sshg() {
    if [ "$1" = "-r" ]; then
        if [ -f "$SSH_AGENT_ENV_FILE" ]; then
            source "$SSH_AGENT_ENV_FILE" > /dev/null
            if _ssh_agent_alive; then
                echo "Restarting ssh-agent (killing PID: $SSH_AGENT_PID)"
                kill "$SSH_AGENT_PID"
            fi
        fi
        rm -f "$SSH_AGENT_ENV_FILE"
        unset SSH_AGENT_PID SSH_AUTH_SOCK
    fi

    if [ -f "$SSH_AGENT_ENV_FILE" ]; then
        source "$SSH_AGENT_ENV_FILE" > /dev/null
    fi

    if _ssh_agent_alive; then
        echo "ssh-agent already running (PID: $SSH_AGENT_PID)"
    else
        echo "Starting new ssh-agent..."
        ssh-agent -s > "$SSH_AGENT_ENV_FILE"
        source "$SSH_AGENT_ENV_FILE" > /dev/null
    fi

    if ssh-add -l > /dev/null 2>&1; then
        echo "Key(s) already loaded in ssh-agent."
    else
        echo "Adding key: $SSH_KEY_PATH"
        ssh-add "$SSH_KEY_PATH"
    fi
}

# Auto-load the ssh-agent environment (SSH_AUTH_SOCK/SSH_AGENT_PID) for every new shell
if [ -f "$SSH_AGENT_ENV_FILE" ]; then
    source "$SSH_AGENT_ENV_FILE" > /dev/null
fi
