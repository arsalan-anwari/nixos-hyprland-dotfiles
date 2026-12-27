# features.claude: Claude Code and what its plugins and MCP servers need on the system.
# The plugins and MCP servers themselves are set up in dotfiles/claude
# (settings.json and the local "dotfiles" plugin marketplace).
{ config, lib, pkgs, ... }:

let
  rust-research-mcp = pkgs.callPackage ../../../pkgs/rust-research-mcp { };

  # Single-container Milvus (embedded etcd, local storage), as in Milvus'
  # standalone_embed.sh.
  milvusEtcd = pkgs.writeText "embedEtcd.yaml" ''
    listen-client-urls: http://0.0.0.0:2379
    advertise-client-urls: http://0.0.0.0:2379
    quota-backend-bytes: 4294967296
    auto-compaction-mode: revision
    auto-compaction-retention: '1000'
  '';
  milvusUser = pkgs.writeText "user.yaml" "# overrides for milvus.yaml\n";

  # claude-context's MCP server, for Claude Code and Zed. Installed once per
  # version into ~/.local/share/claude-context (npx would reinstall it inside
  # the client's start-up timeout and can leave a broken cache when killed).
  claude-context-mcp = pkgs.writeShellApplication {
    name = "claude-context-mcp";
    runtimeInputs = with pkgs; [ nodejs bash coreutils util-linux ];
    text = ''
      version=0.1.16
      root=''${XDG_DATA_HOME:-$HOME/.local/share}/claude-context
      dir=$root/$version
      entry=$dir/node_modules/@zilliz/claude-context-mcp/dist/index.js

      if [[ ! -f $entry ]]; then
        mkdir -p "$root"
        exec 9>"$root/.lock"
        flock 9
        if [[ ! -f $entry ]]; then
          tmp=$(mktemp -d "$root/.install.XXXXXX")
          npm install --prefix "$tmp" --no-audit --no-fund --loglevel=error \
            "@zilliz/claude-context-mcp@$version" >&2
          rm -rf "$dir"
          mv "$tmp" "$dir"
        fi
        exec 9>&-
      fi
      [[ ''${1:-} == --install ]] && exit 0

      export EMBEDDING_PROVIDER=''${EMBEDDING_PROVIDER:-Ollama}
      export EMBEDDING_MODEL=''${EMBEDDING_MODEL:-nomic-embed-text}
      export EMBEDDING_DIMENSION=''${EMBEDDING_DIMENSION:-768}
      export OLLAMA_HOST=''${OLLAMA_HOST:-http://127.0.0.1:11434}
      export MILVUS_ADDRESS=''${MILVUS_ADDRESS:-127.0.0.1:19530}
      export CUSTOM_EXTENSIONS=''${CUSTOM_EXTENSIONS:-.nix,.sh,.lua,.toml,.yaml,.yml,.css,.sql}
      exec node "$entry" "$@"
    '';
  };
in
lib.mkIf config.dotfiles.settings.features.claude {
  environment.systemPackages = with pkgs; [
    claude-code

    # MCP servers that run from the Nix store (the rest run with npx/uvx).
    rust-research-mcp
    claude-context-mcp
    mcp-nixos

    # Language servers for the rust-analyzer-lsp, pyright-lsp and
    # typescript-lsp plugins.
    rust-analyzer
    pyright
    typescript-language-server
    typescript

    chromium  # browser for the Playwright MCP server
    drawio    # desktop app; the drawio plugin opens .drawio files in it
    python3Packages.huggingface-hub  # hf CLI
    postgresql  # psql, pg_dump
  ];

  # claude-context: semantic code search. Embeddings come from Ollama, the
  # vectors live in Milvus; both listen on localhost only.
  services.ollama = {
    enable = true;
    loadModels = [ "nomic-embed-text" ];
  };

  virtualisation.oci-containers = {
    backend = "docker";
    containers.milvus = {
      image = "milvusdb/milvus:v2.6.27";
      cmd = [ "milvus" "run" "standalone" ];
      environment = {
        ETCD_USE_EMBED = "true";
        ETCD_DATA_DIR = "/var/lib/milvus/etcd";
        ETCD_CONFIG_PATH = "/milvus/configs/embedEtcd.yaml";
        COMMON_STORAGETYPE = "local";
        DEPLOY_MODE = "STANDALONE";
      };
      volumes = [
        "/var/lib/milvus:/var/lib/milvus"
        "${milvusEtcd}:/milvus/configs/embedEtcd.yaml:ro"
        "${milvusUser}:/milvus/configs/user.yaml:ro"
      ];
      ports = [ "127.0.0.1:19530:19530" "127.0.0.1:9091:9091" ];
      extraOptions = [ "--security-opt=seccomp=unconfined" ];
    };
  };

  systemd.tmpfiles.rules = [ "d /var/lib/milvus 0750 root root -" ];

  # Install claude-context ahead of time, so its first start isn't an npm install.
  systemd.user.services.claude-context-install = {
    description = "Install the claude-context MCP server";
    wantedBy = [ "default.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${claude-context-mcp}/bin/claude-context-mcp --install";
      Restart = "on-failure";
      RestartSec = 60;
    };
  };
}
