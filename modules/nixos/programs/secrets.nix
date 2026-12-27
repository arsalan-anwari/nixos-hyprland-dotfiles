# features.secrets: Bitwarden Secrets Manager: the `bws` CLI plus
# `with-secrets`, a wrapper that runs a command with a BWS project's secrets
# injected as env vars (secret name == env var name). Claude Code only ever
# goes through `with-secrets`; the guard hook in dotfiles/claude/hooks keeps
# it away from `bws` and the token itself.
#
# Per user, once:  with-secrets --set-token   (in a real terminal)
# Per repo:        echo <project-uuid> > .bws-project
# Then:            with-secrets npm run dev
{ config, lib, pkgs, ... }:

let
  # Used when there's no BWS_PROJECT_ID and no .bws-project file. Not a secret.
  defaultProject = config.dotfiles.settings.secrets.bwsProject;
  serverUrl = config.dotfiles.settings.secrets.bwsServer;

  with-secrets = pkgs.writeShellApplication {
    name = "with-secrets";
    runtimeInputs = with pkgs; [ bws bash coreutils jq ];
    text = ''
      token_file="''${XDG_CONFIG_HOME:-$HOME/.config}/bws/access-token"
      export BWS_SERVER_URL="''${BWS_SERVER_URL:-${serverUrl}}"

      usage() {
        cat >&2 <<'USAGE'
      usage: with-secrets <command> [args...]   run command with the project's secrets as env vars
             with-secrets --keys                list the env var names the project provides
             with-secrets --list                list every project the token can read, with
                                                its UUID and env var names (no values)
             with-secrets --set-token           store the BWS machine-account token (interactive)

      The project is BWS_PROJECT_ID, or the UUID in the nearest .bws-project file
      (searched from the current directory upwards), or else the default
      project from settings (${defaultProject}).
      USAGE
      }

      die() { echo "with-secrets: $*" >&2; exit 1; }

      set_token() {
        [[ -t 0 ]] || die "--set-token must be run in an interactive terminal"
        mkdir -p "$(dirname "$token_file")"
        chmod 700 "$(dirname "$token_file")"
        local token
        read -rsp "BWS machine-account access token: " token
        echo >&2
        [[ -n $token ]] || die "empty token, nothing saved"
        (umask 077 && printf '%s\n' "$token" > "$token_file")
        echo "saved to $token_file" >&2
      }

      find_project() {
        if [[ -n ''${BWS_PROJECT_ID:-} ]]; then
          printf '%s' "$BWS_PROJECT_ID"
          return
        fi
        local dir=$PWD
        while [[ ! -f $dir/.bws-project ]]; do
          if [[ $dir == / ]]; then
            printf '%s' "${defaultProject}"
            return
          fi
          dir=$(dirname "$dir")
        done
        # First non-empty, non-comment line.
        grep -v '^[[:space:]]*\(#\|$\)' "$dir/.bws-project" | head -n1 | tr -d '[:space:]'
      }

      load_token() {
        [[ -f $token_file ]] || die "no token at $token_file; run: with-secrets --set-token"
        [[ $(stat -c %a "$token_file") == 600 ]] || die "$token_file must be mode 600"
        BWS_ACCESS_TOKEN=$(<"$token_file")
        export BWS_ACCESS_TOKEN
      }

      # Every project the machine account can read, with its secret names.
      # Values are dropped by the first jq and never printed; they go through
      # pipes, never through command-line arguments.
      list_all() {
        load_token
        local projects
        projects=$(bws project list --output json)
        bws secret list --output json \
          | jq '[.[] | {key, project: (.projectId // .project_id)}]' \
          | jq -r --argjson projects "$projects" '
              ($projects | map({key: .id, value: .name}) | from_entries) as $names
              | ($projects | map({key: .id, value: []}) | from_entries)
                + (group_by(.project) | map({key: (.[0].project // "none"), value: map(.key)})
                   | from_entries)
              | to_entries | sort_by($names[.key] // "~")[]
              | "\($names[.key] // "(no project)")  \(.key)",
                (.value | sort | map("  " + .) | if length == 0 then ["  (no secrets)"] else . end)[],
                ""'
      }

      case "''${1:-}" in
        "" | -h | --help) usage; exit 0 ;;
        --set-token) set_token; exit 0 ;;
        --list) list_all; exit ;;
        --) shift; [[ $# -gt 0 ]] || { usage; exit 1; } ;;
      esac

      project=$(find_project)
      [[ $project =~ ^[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}$ ]] \
        || die "'$project' is not a project UUID"
      load_token

      if [[ $1 == --keys ]]; then
        # Values pass through jq but only the names are printed.
        bws secret list "$project" --output json | jq -r '.[].key' | sort
        exit
      fi

      # bws joins its arguments and runs them with `<shell> -c`, so quote each
      # argument to keep them exactly as given. bws removes BWS_ACCESS_TOKEN
      # from the child's environment.
      printf -v cmd '%q ' "$@"
      exec bws run --shell bash --project-id "$project" -- "$cmd"
    '';
  };
in
lib.mkIf config.dotfiles.settings.features.secrets {
  environment.systemPackages = [ pkgs.bws with-secrets ];
  # So `bws` used directly in a terminal talks to the same server.
  environment.variables.BWS_SERVER_URL = serverUrl;
}
