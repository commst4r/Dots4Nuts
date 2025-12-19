if status is-interactive
    # Commands to run in interactive sessions can go here
    # Start X at login
    if status is-login
	    if test -z "$DISPLAY" -a "$XDG_VTNR" = 1
		    exec startx -- -keeptty
	    end
    end
    alias nv=nvim
    alias cd=z
    alias c=clear
    alias s=sudo
    alias xpi='sudo xbps-install -Sy' 
    alias xpu='sudo xbps-install -Su' 
    alias xpq='sudo xbps-query -Rs'
    alias xpr='sudo xbps-remove -R'
    alias ls='lsd '
    alias ll='lsd -l'
    alias build_suckless='rm -rf config.h; sudo make clean install'
    alias storage=ncdu
    zoxide init fish | source
    fish_vi_key_bindings
    set -Ux MANPAGER "sh -c 'col -bx | bat -l man -p'"
    set -Ux EDITOR nvim
    set -Ux BROWSER brave
    set -Ux TERMINAL kitty
end

