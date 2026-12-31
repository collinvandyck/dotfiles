# temporal
alias temp='cd ~/code/temporal'
alias sa='cd ~/code/temporal/saas-temporal'
alias oss='cd ~/code/temporal/temporal'
alias cds='sa && cd ./cds'
alias awslocal='uvx --from awscli-local awslocal'
alias stop-ci='(cd ./cds && make stop-dependencies-ci)'
alias start-ci='(cd ./cds && make stop-dependencies-ci start-dependencies-ci)'
alias saw='sa && wt'
alias ck='ctt k9s'
alias sai='zi saas-temporal'
alias omesi='zi omes'
alias trdr="tr -d \"\r\""
alias groc='go run ./cmd/tools/omesctl'
alias vic='vi ~/.dotfiles/ai/claude/code/CLAUDE.md'
alias vitc='vi ~/code/temporal/CLAUDE.md'
alias k9t='ct k9s -d 8h -n temporal'
alias util='cd ~/code/temporal/temporal-utils'

# misc
command -v batcat &>/dev/null && alias bat='batcat'
[ "$TERM" = "xterm-kitty" ] && alias ssh="kitty +kitten ssh"

alias tma=tmuxinator
alias copy-ssh-key='cat ~/.ssh/id_rsa.pub | pbcopy'
alias sshctl='ll ~/.ssh/control/'
alias xx='ssh -t 5xx.engineer .dotfiles/bin/tm'
alias ut='ssh -t ubuntu-test tm'
alias appsup='cd ~/Library/Application\ Support'
alias da='direnv allow'
alias be='bundle exec'
alias front='cd "$(zoxide query brain-app)" && td'
alias back='cd "$(zoxide query brain-backend)" && td'
alias back2='cd "$(zoxide query brain-backend-2)" && td'
alias b=back
alias f=fe
alias nman='nvim "+Man!"'
alias al='awslocal'
alias d='docker'
alias sf='search-files'
alias mann='helpman'
alias pd-credential="op read 'op://Engineering Integrations/PagerDuty/credential'"
alias zz='exec zsh'
alias m='mise'
alias jl='just -l'
alias by='bat -lyaml'
alias jqc='jq -C'
alias sp='searchpath'
alias zd='cd ~/.dotfiles'
alias lgd='(cd ~/.dotfiles && lg)'
alias vid='(cd ~/.dotfiles && vi)'
alias ff='fastfetch'
alias cl='claude'
alias clc='cl --continue'
alias clr='cl --resume'
alias vi=nvim
alias vim=nvim
alias tt=temporal-tools
alias cat=bat
alias pcp='pwd | pbcopy'
alias mdp=~/code/gh-markdown-preview/preview.py
alias code='cd ~/code'
alias glow='glow -w $COLUMNS'
alias glowp='glow -p'
alias cell='echo $cell'

clt() { (cd ~/code/temporal && cl "$@"); }
dy() { echo -n "$(pwd)" | pbcopy; }

alias cltr='clt --resume'
alias clts='clt --model sonnet'
alias clth='clt --model haiku'

ANTHROPIC_MODEL_VARIANT='5-5[1m]'

alias haiku="cl --model 'claude-haiku-${ANTHROPIC_MODEL_VARIANT}'"
alias sonnet="cl --model 'claude-sonnet-${ANTHROPIC_MODEL_VARIANT}'"
alias opus="cl --model 'claude-opus-${ANTHROPIC_MODEL_VARIANT}'"

# rust aliases
alias co='cargo'
alias we='watchexec'
alias wer='we -e rs'
alias wert='we -e rs cargo t'
alias cnr='cargo nextest run'
alias j='just'
alias c='cargo'

# git aliases
alias g='git'
alias ci='git ci'
alias cip='git cip'
alias gcl='git clone'
alias gco='git checkout'
alias gst='git status'
alias gcav='git add -A && git commit -v'
alias gb='GIT_PAGER= git branch --sort=committerdate'
alias gbfmom='git branch -f main $(git_main_branch)'
alias gf='git fetch'
alias gl='git pull'
alias glr='git pull --rebase'
alias gll='git ll'
alias gllt='gll --tags'
alias gllfp='git ll --first-parent'
alias gllh='gll | hd'
alias glla='git lla'
alias gllah='glla | hd'
alias gllch='gllc | hd'
alias glog='git log'
alias stash='git add -A && git stash'
alias pop='git stash pop'
alias gitk='gitk --all > /dev/null 2>&1 &'
alias gmb='git_main_branch'
alias gr='git reset'
alias grlb='git reset @{-1}'
alias gm='git merge'
alias grm='git reset $(git_main_branch)'
alias grb='git rebase'
alias gcm='git checkout $(git_main_branch)'
alias grh='git reset --hard'
alias grhom='grh origin/$(git_main_branch)'
alias grhlb='grh @{-1}'
alias grom='gr origin/master'
alias rev='git rev-parse HEAD'

alias gg='git grep -P'
alias ggp='gg -p'
alias ggpw='gg -p -W'
ggpc() { ggp -C 5 "$@"; }

alias put='git put'
alias gla='git last'
alias shove='git shove'
alias show='git show'
alias lg='lazygit'
alias gd='git diff'
alias gdm='gd $(git_main_branch)'
alias gdms='gdm --stat'
alias gdo='gd origin/$(git rev-parse --abbrev-ref HEAD)'
alias gdos='gdo --stat'
alias gdob='gdo | bat'
alias gdu='gd @{u}'
alias gt='git tag'
alias zp='cd $(git rev-parse --git-common-dir)/..'

# zsh aliases
alias reload='exec zsh'
alias ll='ls -lF'
alias lla='ll -a'
alias llh='ll -h'
alias llr='ls -lrth'
alias r=z #disable r builtin

# k8s things
alias mk='minikube'
alias kcl='kc logs'
alias kclt='kcl -f --tail=10'

# docker stuff
alias dc='docker compose'
alias dcdown='dc down -v -t 0'
alias dcup='dc up -d'
alias dcupb='dc up -d --build'
alias dcupp='dc down -v -t 0; dc up -d --build'
alias dcuppl='dcupp && dclogs'
alias dclogs='dc logs -f'
alias dclogst='dc logs -f --tail 15'
alias dps="docker ps --no-trunc --format '{{.Names}}\t{{.Image}}\t{{.Command}}'"
alias de='docker exec'

# clipboard
if [ ! -f "/usr/bin/pbcopy" ]; then
	alias pbcopy='xsel --clipboard --input'
fi
if [ ! -f "/usr/bin/pbpaste" ]; then
	alias pbpaste='xsel --clipboard --output'
fi

# other
alias nowrap='cut -c -$COLUMNS'

# show the top 10 active files on the system
alias show_fs_usage_top="sudo fs_usage -w -t 5 -f filesys | tee fs_usage.log | egrep -o '(/.+?) {3}' | sed -e 's/\/dev\/disk[^ ]+  //' | sort | uniq -c | sort -nr | head -10"

alias batlog='bat --pager=never -l log --color=always'
alias tk=task

# lsd config
alias ls='lsd'
alias l='ls -lah'
alias lr='ls -lahr'
alias lt='ls --tree'
alias llt='ll --tree'
alias lld='ll -d'
for i in $(seq 1 9); do
	alias "llt${i}"="ll --tree --depth ${i}"
	alias "lltd${i}"="ll --tree --directory-only --depth ${i}"
	alias "lt${i}"="lt --tree --depth ${i}"
done

# hyperfine
alias hf='hyperfine 2>/dev/null'
