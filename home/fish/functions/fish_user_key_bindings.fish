# Fish calls fish_user_key_bindings when it sets up the key bindings of an
# interactive shell.
function fish_user_key_bindings
    bind ctrl-s fzf_tmux_session
end
