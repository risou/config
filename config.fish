# Do not run `brew shellenv` here. It is run in conf.d/00-brew.fish instead.
# Running it here would execute after vendor_conf.d/mise-activate.fish (mise activate),
# so Homebrew's PATH would be applied after mise's. That would make Homebrew-installed
# tools (e.g. go) take precedence over mise-managed ones. Running brew shellenv in
# conf.d/00-brew.fish ensures it runs before mise activate, so mise's PATH wins.

# if status is-interactive
#     eval (/opt/homebrew/bin/brew shellenv)
# end

set -x GOPATH /Users/risou
set -x PATH /usr/local/bin $PATH
set -x PATH $PATH $GOPATH/bin
set -x PATH $PATH $HOME/go/bin
set -x PATH $PATH /usr/local/Cellar/rakudo-star/2021.04/share/perl6/site/bin
set -x PATH $PATH $HOME/.cargo/bin

set -x PATH $PATH /usr/local/Cellar/python@3.9/3.9.6/Frameworks/Python.framework/Versions/3.9/bin

set -x LANG ja_JP.UTF-8
# set -x FZF_DEFAULT_OPTS '--height 40% --reverse --bind=ctrl-j:accept,ctrl-k:kill-line,ctrl-space:toggle-down'
set -x FZF_DEFAULT_OPTS ' --reverse --bind=ctrl-j:accept,ctrl-k:kill-line,ctrl-space:toggle-down'
set -x FZF_TMUX 1
set -x GPG_TTY (tty)

set -x fish_color_search_match --background='#4169e1'

# deny overwrite "ctrl+f" by fig.io
set -x FIG_WORKFLOWS_KEYBIND "^\\"

# use gpg-agent instead of ssh-agent
gpgconf --launch gpg-agent
set -e SSH_AUTH_SOCK
set -U -x SSH_AUTH_SOCK (gpgconf --list-dirs agent-ssh-socket)

# for deploy salak
set -x PERL_CPANM_OPT "--local-lib=~/local/lib/perl5"
set -x PERL5LIB $HOME/local/lib/perl5/lib/perl5 $PERL5LIB

set fish_greeting "..."

alias e="emacsclient -nw"
alias emacsd="emacs --daemon"
alias emacsk="emacsclient -e '(kill-emacs)'"

# set -x PATH $PATH $HOME/.anyenv/bin
# anyenv init - fish | source
# # set $GOPATH/bin again because anyenv update $GOPATH
set -x PATH $PATH $GOPATH/bin

# setup gcloud
# source "$(brew --prefix)/share/google-cloud-sdk/path.fish.inc"

# setup flutter
set -x PATH $HOME/development/flutter/bin $PATH
# setup cocoapods
set -x PATH $HOME/.gem/bin $PATH

# for claude
set -x PATH $PATH $HOME/.local/bin

# fzf settings
# Always up/down by ctrl-p/ctrl-n
# Use alt-up/alt-down to previous/next-history instead
set -x FZF_DEFAULT_OPTS "$FZF_DEFAULT_OPTS --bind ctrl-n:down,ctrl-p:up,alt-up:previous-history,alt-down:next-history"

bind \cs __fzf_find_file
bind \c] __ghq_repository_search
bind -e \cg
bind \cx/ 'ag --ignore-case \'^host [^*]\' ~/.ssh/config | cut -d \' \' -f 2 | fzf-tmux | read -l result; and commandline "ssh $result"; and commandline -f execute'
# bind \cx\cb 'git branch | grep -v HEAD | sed -e \'s/* /  /g\' | string trim | fzf-tmux | read -l result; and commandline "git switch $result"; and commandline -f execute'
bind \cxb 'git branch --all | grep -v HEAD | sed -e \'s/* /  /g\' | string trim | fzf-tmux | read -l result; and commandline "git switch (echo \"$result\" | sed \"s|remotes/[^/]*/||\")"; and commandline -f execute'
bind \cx\cx fzf-select-from-git-status
bind \cx\co github-open-current-issue
bind \cxo fzf-github-open-issue
# bind \cxp open-pr-from-commit
bind \cxz 'cat ~/.zsh_history | fzf-tmux | read -l result; and commandline "$result"'
bind \cx\cb git-switch-prev

# junegunn/fzf-git.sh
# if status is-interactive
#     set -l fzf_git_fish "$HOME/ghq/github.com/junegunn/fzf-git.sh/fzf-git.fish"
#     test -f "$fzf_git_fish"; and source "$fzf_git_fish"
# end

function fzf-select-from-git-status
    set -l root (git rev-parse --show-superproject-working-tree --show-toplevel | head -1)
    set -l list (git status --porcelain | fzf-tmux -m | awk -F ' ' '{print $NF}' | sed -e "s|^|$root/|g" | tr '\n' ' ')
    [ -n "$list" ]; and commandline -i $list
end

function github-open-current-issue
    set -l prefix "hub view -- 'issues/"
    set -l suffix "'"
    set -l cursor (commandline -C)
    commandline -C 0
    commandline -i $prefix
    commandline -a $suffix
    commandline -C (math $cursor + (string length $prefix))
end

function fzf-github-open-issue
    set -l buffer (commandline)
    set -l repo (ghq list | peco --query "$buffer" | sed -e 's/^.*\/\([^/]*\)\/\([^/]*\)$/\1\/\2/1')
    set -l prefix "hub view $repo 'issues/"
    set -l suffix "'"
    commandline -r $prefix
    commandline -a $suffix
    commandline -C (string length $prefix)
end

function graph
    # git log --graph --color=always --format="%C(auto)%h%d %s %C(black)%C(bold)%cr" $argv | fzf --ansi --no-sort --reverse --tiebreak=index --bind=ctrl-s:toggle-sort \
    git log --graph --color=always --format="%C(red)%h%C(reset) %C(yellow)%d%C(reset) %s %C(green)(%ad)%C(reset) %C(bold blue)<%an>%C(reset)" --abbrev-commit --date=iso $argv | fzf --ansi --no-sort --reverse --tiebreak=index --bind=ctrl-s:toggle-sort \
        --bind "ctrl-m:execute(grep -o '[a-f0-9]\{7,\}' | head -1 | xargs -I % git show --color=always % | less -R)"
end

function open-pr-from-commit
    set -l default_branch (git symbolic-ref refs/remotes/origin/HEAD | sed 's@^refs/remotes/origin/@@')
    hub browse -- (git log --merges --oneline --reverse --ancestry-path $argv..."$default_branch" | grep 'Merge pull request #' | head -n 1 | cut -f5 -d' ' | sed -e 's%#%pull/%')
end

# original: decors/fish-ghq
function __ghq_repository_search -d 'Repository search'
    set -l selector_options
    [ -n "$GHQ_SELECTOR_OPTS" ]; and set selector_options $GHQ_SELECTOR_OPTS

    set -l query (commandline -b)
    [ -n "$query" ]; and set flags --query="$query"; or set flags
    ghq list --full-path | eval fzf-tmux $selector_options $flags | read select
    [ -n "$select" ]; and commandline "cd $select"; and commandline -f execute
    commandline -f repaint
end

# select from recently branches
function git-switch-prev
    set -l default_branch (git rev-parse --abbrev-ref origin/HEAD 2>/dev/null | string replace 'origin/' '')

    if test -z "$default_branch"
        return 1
    end

    set -l current (git rev-parse --abbrev-ref HEAD)

    set -l entries
    set -l seen
    for line in (git reflog --format='%gD|%an|%ad|%gs' --date=short | grep 'checkout: moving from')
        set -l author (string split "|" $line)[2]
        set -l date (string split "|" $line)[3]
        set -l m (string split "|" $line)[4]
        set -l b (echo $m | string match -r '(?<=from )[^ ]+')
        if test -n "$b"; and not contains -- $b $seen; and test "$b" != "$current"
            set seen $seen $b
            set entries $entries "$b|$author|$date"
        end
    end

    if test (count $entries) -eq 0
        return 1
    end

    set -l picked (printf "%s\n" $entries \
    | column -ts'|' \
    | fzf --ansi --exact --preview='git log --oneline --graph --decorate --color=always -50 {+1}' \
    | awk '{print $1}')

    if test -z "$picked"
        return 0
    end

    set -l target (string split "|" $picked)[1]

    set -l output (git switch $target 2>&1)
    echo $output
end

if test -z (echo $TMUX)
    function tmux
        if test (count $argv) -eq 0; and tmux has-session 2>/dev/null
            command tmux attach-session
        else if test (count $argv) -ne 0
            command tmux $argv
        else
            command tmux new-session
        end
    end
end

function ssh
    if test -n (echo $TMUX)
        #    tmux select-pane -P 'bg=colour17'
        command ssh $argv
        #    tmux select-pane -P 'default'
    else
        command ssh $argv
    end
end
set -g fish_user_paths /usr/local/sbin $fish_user_paths

# startup yabai & skhd
# brew services restart yabai
# brew services restart skhd

starship init fish | source
# eval (direnv hook fish)

# forgit
set -gx FORGIT_SWITCH_BRANCH_BRANCH_GIT_OPTS '--all --sort=-committerdate --sort=refname:rstrip=-2'
set -gx FORGIT_WORKTREE_FZF_OPTS "--delimiter='\] /[^ ]*/| (\x1b\[[0-9;]*m)*\(|\)(\x1b\[[0-9;]*m)* ' --with-nth='{1}] ({3}) {2} {4..}'"
source (brew --prefix forgit)/share/forgit/forgit.plugin.fish

function __forgit_picker --argument-names action
    if contains -- "$action" worktree switch_branch reflog log
        # Picker logs and previews should not inherit interactive signature display.
        set -l config_count 0
        if set -q GIT_CONFIG_COUNT
            set config_count $GIT_CONFIG_COUNT
        end
        set -lx GIT_CONFIG_COUNT (math $config_count + 1)
        set -lx "GIT_CONFIG_KEY_$config_count" log.showSignature
        set -lx "GIT_CONFIG_VALUE_$config_count" false
        if test "$action" = worktree
            forgit::worktree
        else
            git-forgit $action
        end
    else
        git-forgit $action
    end
    commandline -f repaint
end

if status is-interactive
    for mode in default insert
        bind -M $mode ctrl-g,ctrl-g cancel
        for entry in b:switch_branch w:worktree h:log t:checkout_tag l:reflog s:stash_show
            set -l mapping (string split : $entry)
            bind -M $mode "ctrl-g,$mapping[1]" "__forgit_picker $mapping[2]"
            bind -M $mode "ctrl-g,ctrl-$mapping[1]" "__forgit_picker $mapping[2]"
        end
    end
end

### MANAGED BY RANCHER DESKTOP START (DO NOT EDIT)
set --export --prepend PATH "/Users/risou/.rd/bin"
### MANAGED BY RANCHER DESKTOP END (DO NOT EDIT)
# mise configuration moved to ~/.config/fish/conf.d/mise.fish
