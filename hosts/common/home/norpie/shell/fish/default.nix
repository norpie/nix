{
  pkgs,
  lib,
  ...
}: let
  # Auto-import all .nix files from a directory
  importDir = dir:
    let
      files = builtins.readDir dir;
      nixFiles = lib.filterAttrs (name: type: type == "regular" && lib.hasSuffix ".nix" name) files;
    in
    map (name: dir + "/${name}") (builtins.attrNames nixFiles);
in {
  imports = [
    ./aliases.nix
  ] ++ (importDir ./environment) ++ (importDir ./functions);

  programs.fish = {
    enable = true;

    # SSH agent and WSL tmux auto-start (login shell init)
    loginShellInit = ''
      # Use cached SSH agent from Hyprland init if available
      if test -f ~/.cache/ssh_auth_sock; and test -f ~/.cache/ssh_agent_pid
          set -gx SSH_AUTH_SOCK (cat ~/.cache/ssh_auth_sock)
          set -gx SSH_AGENT_PID (cat ~/.cache/ssh_agent_pid)

          # Verify the agent is still running
          if not kill -0 $SSH_AGENT_PID 2>/dev/null
              echo "Cached SSH agent is dead, starting new one"
              eval (ssh-agent -c)
              ssh-add-defaults
          end
      else if not set -q SSH_AGENT_PID
          echo "No cached SSH agent, starting new one"
          eval (ssh-agent -c)
          ssh-add-defaults
      end

      # Auto-start tmux in SSH and WSL sessions
      if command -v tmux > /dev/null; and test -z "$TMUX"
          if set -q SSH_CONNECTION
              exec tmux new-session -A -s ssh
          else if test -f /proc/version; and grep -qi microsoft /proc/version
              if test -n "$PS1"; and not string match -q -r "screen|tmux" "$TERM"
                  set -gx TERM xterm-256color
                  exec tmux new-session -A -s default
              end
          end
      end
    '';

    # Interactive shell configuration
    interactiveShellInit = ''
      # Disable Ctrl+Z (SIGTSTP) at the terminal driver level
      stty susp undef

      # Up takes the ghost text when one is shown; the next up puts back what was
      # typed and searches history for it. History search only continues across
      # presses when the key is bound directly to up-or-search (queuing it with
      # commandline -f restarts it), so each step rebinds up for the next press.
      function __ghost_up
          if commandline --showing-suggestion; and not commandline --search-mode
              set -g __ghost_orig (commandline | string collect)
              set -e __ghost_accepted
              commandline -f accept-autosuggestion
              bind -M insert up __ghost_restore up-or-search
          else
              bind -M insert up up-or-search
              if test (commandline --line) -gt 1
                  commandline -f up-line
              else
                  commandline -f history-search-backward
              end
          end
      end

      # Runs after the queued accept-autosuggestion, so it sees the accepted line.
      function __ghost_record
          if set -q __ghost_orig; and not set -q __ghost_accepted
              set -g __ghost_accepted (commandline | string collect)
          end
      end

      function __ghost_restore
          if set -q __ghost_accepted; and test (commandline | string collect) = "$__ghost_accepted"
              commandline -r -- $__ghost_orig
          end
          set -e __ghost_orig __ghost_accepted
          bind -M insert up up-or-search
      end

      function __ghost_reset --on-event fish_prompt
          set -e __ghost_orig __ghost_accepted
          bind -M insert up __ghost_up __ghost_record
      end

      # Define custom key bindings function that persists across mode changes
      function fish_user_key_bindings
          fish_vi_key_bindings

          # Custom keybindings
          bind -M insert \ce accept-autosuggestion  # Ctrl+E to accept suggestion
          bind -M insert \cw forward-word           # Ctrl+W to accept one word
          bind -M insert up __ghost_up __ghost_record
          bind -M insert \cz true   # Disable Ctrl+Z in insert mode
          bind -M default \cz true  # Disable Ctrl+Z in normal mode
          bind -M visual \cz true   # Disable Ctrl+Z in visual mode

          # Custom vi mode navigation (jkl; instead of hjkl)
          # Normal mode
          bind -M default j backward-char    # j = left
          bind -M default k down-line        # k = down
          bind -M default l up-line          # l = up
          bind -M default \; forward-char    # ; = right

          # Visual mode
          bind -M visual j backward-char     # j = left
          bind -M visual k down-line         # k = down
          bind -M visual l up-line           # l = up
          bind -M visual \; forward-char     # ; = right
      end

      # Catppuccin Mocha colors for Fish
      # Based on https://github.com/catppuccin/fish
      set -g fish_color_normal cdd6f4
      set -g fish_color_command a6e3a1
      set -g fish_color_param f2cdcd
      set -g fish_color_keyword f38ba8
      set -g fish_color_quote f9e2af
      set -g fish_color_redirection f5c2e7
      set -g fish_color_end fab387
      set -g fish_color_error f38ba8
      set -g fish_color_gray 6c7086
      set -g fish_color_selection --background=313244
      set -g fish_color_search_match --background=313244
      set -g fish_color_operator f5c2e7
      set -g fish_color_escape eba0ac
      set -g fish_color_autosuggestion 6c7086
      set -g fish_color_cancel f38ba8
      set -g fish_color_cwd f9e2af
      set -g fish_color_user 94e2d5
      set -g fish_color_host a6e3a1
      set -g fish_color_host_remote f9e2af
      set -g fish_color_status f38ba8
      set -g fish_pager_color_progress 6c7086
      set -g fish_pager_color_prefix f5c2e7
      set -g fish_pager_color_completion cdd6f4
      set -g fish_pager_color_description 6c7086
    '';

    # Shell integrations and initialization
    shellInit = ''
      # Disable greeting message
      set -g fish_greeting

      # History settings
      set -g fish_history_file $HOME/.cache/fish/history

      # FZF integration
      if command -v fzf > /dev/null
          fzf --fish | source
      end

      # Zoxide integration
      if command -v zoxide > /dev/null
          zoxide init fish | source
      end
    '';
  };
}
