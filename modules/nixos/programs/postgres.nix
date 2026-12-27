# features.postgres: PostgreSQL 18 with pgvector and Apache AGE, over the
# socket in /run/postgresql, with the user as superuser, backed up by pgBackRest.
{ config, lib, pkgs, ... }:

let
  s = config.dotfiles.settings;
  backups = config.services.pgbackrest.repos.localhost.path;
  backupAsPostgres = {
    serviceConfig.User = lib.mkForce "postgres";
    serviceConfig.Group = lib.mkForce "postgres";
    unitConfig.RequiresMountsFor = [ backups ];
  };
in
lib.mkIf s.features.postgres {
  services.postgresql = {
    enable = true;
    package = pkgs.postgresql_18;
    extensions = ps: [ ps.pgvector ps.age ];
    settings.shared_preload_libraries = "age";
    # Superuser: migrations create extensions, and tests create their own databases.
    ensureUsers = [{ name = s.user; ensureClauses.superuser = true; }];
  };

  # Point-in-time recovery for every database on this PC: WAL archived and a
  # full backup on Sunday, a differential on the other days, two weeks kept.
  # Move the repository with services.pgbackrest.repos.localhost.path.
  services.pgbackrest = {
    enable = true;
    repos.localhost = {
      path = lib.mkDefault "/var/lib/pgbackrest/repo";
      retention-full = 2;
    };
    settings = {
      compress-type = "zst";
      start-fast = true;
    };
    stanzas.default.jobs = {
      weekly = { schedule = "Sun 03:00"; type = "full"; };
      daily = { schedule = "Mon..Sat 03:00"; type = "diff"; };
    };
  };
  systemd.services.postgresql.unitConfig.RequiresMountsFor = [ backups ];
  # One machine: postgres pushes the WAL and runs the backups, so it owns the repository
  # (the module expects a separate backup host as the pgbackrest user).
  users.users.pgbackrest.home = lib.mkForce "/var/lib/pgbackrest";
  systemd.services.pgbackrest-default-weekly = backupAsPostgres;
  systemd.services.pgbackrest-default-daily = backupAsPostgres;
  # The repository for postgres, and group read on the data for pgBackRest (files from before
  # group access were 0600). Not tmpfiles: it refuses paths under a user-owned mount.
  systemd.services.postgresql-backup-paths = {
    description = "pgBackRest's repository and group read on PostgreSQL's data";
    wantedBy = [ "postgresql.service" ];
    before = [ "postgresql.service" ];
    unitConfig.RequiresMountsFor = [ config.services.postgresql.dataDir backups ];
    path = [ pkgs.coreutils ];
    serviceConfig.Type = "oneshot";
    script = ''
      install -d -m 0750 -o postgres -g postgres ${backups}
      chown -R postgres:postgres ${backups}
      chmod -R g+rX,g-w ${config.services.postgresql.dataDir}
    '';
  };
}
