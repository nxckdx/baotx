# README demo: switch clusters with fzf, log in, switch back, run one command
# in another context. Runs against two local throwaway OpenBao dev servers
# (docs/tapes/sandbox.sh), no real cluster involved.
# Record: nix shell nixpkgs#vhs nixpkgs#openbao nixpkgs#fzf nixpkgs#jq nixpkgs#yq-go -c docs/tapes/record.sh
Output docs/demo.gif
Set Shell "bash"
Set FontFamily "FiraCode Nerd Font Mono"
Set FontSize 15
Set Width 1200
Set Height 640
Set Padding 14
Set Theme "Catppuccin Mocha"
Set TypingSpeed 60ms
Set Framerate 15

Hide
Type `for v in $(compgen -e | grep -E '^(VAULT|BAO|BAOTX)_'); do unset $v; done; export HOME=$PWD/.sandbox/home PATH=$PWD:$PATH; eval "$(baotx init bash)"; PS1='\[\e[35m\]${BAOTX_CLUSTER:-no cluster}\[\e[0m\] $ '` Enter
# log in to prod off-camera, so later only the stored token is used
Type "baotx exec prod -- true" Enter Sleep 1500ms Type "demo" Enter Sleep 2s
Type "clear" Enter
Show

# pick a cluster with fzf (health is checked in the background), log in
Type "baotx select" Sleep 400ms Enter
Sleep 1500ms
Type "stag" Sleep 700ms Enter
Sleep 800ms
Type "demo" Sleep 300ms Enter
Sleep 1500ms
Type "bao kv get -field=username secret/app/db" Sleep 300ms Enter
Sleep 1500ms

# switch directly by name (stored token still valid, no login)
Type "baotx select prod" Sleep 300ms Enter
Sleep 1500ms
Type "baotx status" Sleep 300ms Enter
Sleep 2500ms

# back to the previous cluster: token is stored, no new login
Type "baotx select -" Sleep 300ms Enter
Sleep 1500ms

# one command in another context, the current one stays
Type "baotx exec prod -- bao kv get -field=username secret/app/db" Sleep 300ms Enter
Sleep 2500ms
