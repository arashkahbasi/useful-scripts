#!/bin/bash

# Aliases
alias gs='git status'
alias gl='git log --oneline'
alias gln='git log --oneline -n'
alias gll='git log'
alias gd='git diff'
alias gch='git checkout'
alias gnb='git checkout -b'
alias gb='git branch'
alias gdb='git branch -d'
alias gfdb='git branch -D'
alias gf='git fetch --prune'
alias gad='git add'
alias gcm='git commit -m'
alias gamend='git commit --amend --no-edit'
alias gpo='git push origin'
alias gfpo='git push --force origin'
alias gplo='git pull origin'
alias gr='git reset'
alias grH='git reset --hard' 
alias grs='git log --oneline -n 1; git reset --soft HEAD~1'
alias grof='git checkout HEAD'
alias grb='git rebase'
alias grba='git rebase --abort'
alias gmrg='git merge'
alias gmrga='git merge --abort'

# Functions
function gbl() {
    git branch --list | nl
}

function gfb() {
    local branch_num="$1"
    if [ -z "$branch_num" ]; then
        echo "Usage: gfb <branch_number>"
        return 1
    fi

    local branch_name=$(git branch --list | sed -n "${branch_num}p" | awk '{print $2}')
    
    if [ -z "$branch_name" ]; then
        echo "Invalid branch number: ${branch_num}"
        return 1
    fi

    echo "$branch_name"
}

function gchn() {
    local branch_num="$1"

    local branch_name=$(gfb "$branch_num")

    git checkout "$branch_name"
}

function gnbr() {
    local remote_branch_name="$1"
    git checkout -b "$remote_branch_name" "origin/$remote_branch_name"
}

function gsq() {
    local commit_counts="${1:-1}"
    git rebase -i HEAD~"$commit_counts"
}

function _aim_suffix() {
    local aim="$1"
    local usage_cmd="$2"

    case "$aim" in
        "con")
            echo "conflict"
            ;;
        "sq")
            echo "squash"
            ;;
        "tst")
            echo "test"
            ;;
        *)
            echo "Usage: ${usage_cmd} <con|sq|tst>" >&2
            return 1
            ;;
    esac
}

function gnbf() {
    local aim="$1"
    local suffix
    suffix=$(_aim_suffix "$aim" "gnbf") || { echo "$suffix"; return 1; }

    local current_branch=$(git branch --show-current)
    local new_branch="${current_branch}-${suffix}"

    git checkout -b "$new_branch"
}

function gdbf() {
    local aim="$1"
    local suffix
    suffix=$(_aim_suffix "$aim" "gdbf") || { echo "$suffix"; return 1; }

    local current_branch=$(git branch --show-current)
    local target_branch="${current_branch}-${suffix}"

    git branch -D "$target_branch"
}

