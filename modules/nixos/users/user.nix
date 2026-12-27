{ config, lib, pkgs, ... }:

let
  s = config.dotfiles.settings;
in
{
  users.users.${s.user} = {
    description = s.fullName;
    shell = pkgs.zsh;
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "i2c" ];
  };

  # Git identity from settings (Super+M > Identity), system-wide in /etc/gitconfig.
  programs.git = {
    enable = true;
    config.user = lib.filterAttrs (_: v: v != "") s.git;
  };

  # features.agentSudo: rebuild the system and debug services without a
  # password (for coding agents such as Claude Code, which still ask for
  # approval before every sudo command). Effectively root, since a rebuild
  # can change anything.
  security.sudo.extraRules = let
    bin = "/run/current-system/sw/bin";
    nopasswd = command: { command = "${bin}/${command}"; options = [ "NOPASSWD" ]; };
  in lib.mkIf s.features.agentSudo ([
    {
      users = [ s.user ];
      commands = map nopasswd [
        "nixos-rebuild"
        "nix-collect-garbage"
        "systemctl"
        "journalctl"
        "dmesg"
        "exportfs"
        "showmount"
        "iptables-save"
        "iptables -L*"
        "iptables -S*"
        "iptables -n*"
        "ss"
        "ip"
        "du"
      ];
    }
  ] ++ lib.optional s.features.postgres {
    users = [ s.user ];
    runAs = "postgres";
    commands = map nopasswd [ "psql" "pg_dump" "pg_dumpall" "pg_restore" ];
  });

  # Standard home folders. Existing folders are left as they are.
  systemd.tmpfiles.rules = map (d: "d \"${config.users.users.${s.user}.home}/${d}\" 0755 ${s.user} users -") [
    "Documents" "Music" "Notes" "Pictures" "Videos"
  ];
}
