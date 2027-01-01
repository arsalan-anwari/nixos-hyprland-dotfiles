# features.music: MPD as a user service (config in dotfiles/mpd) so it can reach the
# session's PipeWire, rmpc as the TUI client, mpd-mpris for waybar/media keys.
# ffmpeg and deno are what yt-dlp (ytmp3-dl) needs to download YouTube audio.
{ config, lib, pkgs, ... }:

lib.mkIf config.dotfiles.settings.features.music {
  environment.systemPackages = with pkgs; [ mpd rmpc ffmpeg deno ];

  systemd.user.services.mpd = {
    description = "Music Player Daemon";
    after = [ "pipewire.service" ];
    wantedBy = [ "default.target" ];
    serviceConfig = {
      ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p %h/.local/share/mpd/playlists %h/.local/state/mpd";
      ExecStart = "${pkgs.mpd}/bin/mpd --no-daemon %h/.config/mpd/mpd.conf";
      Restart = "on-failure";
    };
  };

  systemd.packages = [ pkgs.mpd-mpris ];
  systemd.user.services.mpd-mpris = {
    requires = [ "mpd.service" ];
    wantedBy = [ "default.target" ];
  };
}
