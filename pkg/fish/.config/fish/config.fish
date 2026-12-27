if status is-interactive
    # Commands to run in interactive sessions can go here
    starship init fish | source
end

set fish_greeting ""

if type direnv 2&>/dev/null
    direnv hook fish | source
end
