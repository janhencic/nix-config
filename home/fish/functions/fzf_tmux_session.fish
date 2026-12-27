function fzf_tmux_session --description 'Switch to a tmux session picked with fzf'
    if set -l target_session (tmux list-sessions -F '#{session_name}' 2>/dev/null | fzf --exit-0)
        # $TMUX is only set inside tmux, where the client can change session.
        if set -q TMUX
            tmux switch-client -t $target_session
        else
            tmux attach-session -t $target_session
        end
    end

    # tmux may have printed a message, such as "[detached ...]", so draw a fresh
    # prompt below it.
    commandline -f repaint
end
