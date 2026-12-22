{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    concatLists
    concatMapStringsSep
    escapeShellArg
    mapAttrsToList
    unique
    ;

  dataDir = config.homelab.dataDir;
  musicLibrary = config.homelab.libraries.music.path;

  localResticRepository = "/mnt/backup/restic/homestation";
  nextcloudAioBackupDirectory = "/mnt/backup";
  nextcloudAioRepository = "${nextcloudAioBackupDirectory}/borg";
  aioMasterContainer = "nextcloud-aio-mastercontainer";
  aioBorgContainer = "nextcloud-aio-borgbackup";

  oneDriveRemote = "onedrive";
  oneDriveResticRepository = "rclone:${oneDriveRemote}:backups/homestation/restic";
  oneDriveAioRepository = "${oneDriveRemote}:backups/homestation/nextcloud-aio-borg";

  localResticPassword = config.sops.secrets."backup/restic-password".path;
  offsiteResticPassword = config.sops.secrets."backup/offsite-restic-password".path;
  # sops-nix re-renders secrets on every switch/reboot, but rclone rotates the
  # OneDrive refresh token inside its config. Keep the live copy in StateDirectory
  # seeded once from sops so switches don't roll back the rotated token.
  oneDriveRcloneConfigSeed = config.sops.secrets."backup/onedrive-rclone-config".path;
  offsiteStateDirectory = "homestation-offsite";
  oneDriveRcloneConfig = "/var/lib/${offsiteStateDirectory}/rclone.conf";

  resticProgressFps = 1.0 / 30;
  localBackupRuntimeDirectory = "/run/restic-backups-local";
  localBackupStagingDirectory = "/mnt/backup/.local-backup-staging";
  stoppedServicesFile = "${localBackupRuntimeDirectory}/stopped-services";
  aioPauseMarker = "${localBackupRuntimeDirectory}/aio-paused";
  aioOperationTimeoutSeconds = 8 * 60 * 60;

  directPaths = [
    "${dataDir}/adventure-log/data"
    "${dataDir}/bookorbit/books"
    "${dataDir}/immich/library"
    musicLibrary
    "${dataDir}/rdtclient/downloads"
    "${dataDir}/vikunja/files"
  ];

  # Stage names are part of the snapshot format; keep them independent of list order.
  mkMutable =
    app: subs:
    map (sub: {
      path = "${dataDir}/${app}/${sub}";
      service = if app == "caddy" then "docker-caddy.service" else "homelab-${app}.service";
      stageName = "${app}-${sub}";
    }) subs;

  mutableSourceDirs = {
    caddy = [
      "data"
      "config"
    ];
    beets = [ "config" ];
    bookorbit = [
      "data"
      "book-dock"
    ];
    freshrss = [
      "data"
      "extensions"
    ];
    navidrome = [ "data" ];
    pocket-id = [ "data" ];
    paperless = [
      "data"
      "media"
    ];
    prowlarr = [ "data" ];
    rdtclient = [ "db" ];
    shelfmark = [ "config" ];
    vaultwarden = [ "data" ];
    vikunja = [ "db" ];
    wealthfolio = [ "data" ];
    floppy = [
      "db"
      "backups"
    ];
    forgejo = [ "data" ];
    home-assistant = [ "config" ];
  };

  mutableSources = concatLists (mapAttrsToList mkMutable mutableSourceDirs);

  runtimeVolumes = [
    {
      volume = "audiomuse-ai_plugins-flask";
      destination = "audiomuse/plugins-flask";
      service = "homelab-audiomuse-ai.service";
    }
    {
      volume = "audiomuse-ai_plugins-worker";
      destination = "audiomuse/plugins-worker";
      service = "homelab-audiomuse-ai.service";
    }
  ];

  mkPgDump =
    app: extra:
    {
      container = "${app}-db";
      database = app;
      passwordFile = config.sops.secrets."${app}/db-password".path;
      outputName = "postgres/${app}.sql.gz";
      user = app;
    }
    // extra;

  postgresDumps = [
    (mkPgDump "adventure-log" {
      container = "adventurelog-db";
      database = "database";
      user = "adventure";
    })
    (mkPgDump "audiomuse-ai" {
      container = "audiomuse-postgres";
      database = "audiomusedb";
      outputName = "postgres/audiomuse.sql.gz";
      user = "audiomuse";
    })
    (mkPgDump "bookorbit" { })
    (mkPgDump "ente" {
      container = "ente-postgres";
      database = "ente_db";
      user = "pguser";
    })
    (mkPgDump "forgejo" { })
    (mkPgDump "immich" {
      container = "immich_postgres";
      user = "postgres";
    })
    (mkPgDump "paperless" { })
  ];

  mutableServices = unique (
    map (source: source.service) mutableSources ++ map (volume: volume.service) runtimeVolumes
  );

  dockerFieldFn = ''
    docker_field() {
      docker inspect --format "$1" "$2" 2>/dev/null || true
    }
  '';

  assertAioPausedForReplication = ''
    if [[ ! -e "$aio_pause_marker" ]]; then
      die "AIO pause is not owned by the local backup run"
    fi
    if [[ "$(docker_field '{{.State.Paused}}' ${aioMasterContainer})" != "true" ]]; then
      die "AIO mastercontainer is not paused"
    fi
    if [[ "$(docker_field '{{.State.Status}}' ${aioBorgContainer})" != "exited" ]]; then
      die "AIO Borg container is active"
    fi
    if [[ ! -f "$aio_repository/config" ]]; then
      die "local AIO Borg repository is unavailable"
    fi
  '';

  directPathChecks = concatMapStringsSep "\n" (
    path: "require_path ${escapeShellArg path}"
  ) directPaths;
  requireServiceCommands = concatMapStringsSep "\n" (
    service: "require_service ${escapeShellArg service}"
  ) mutableServices;
  mutablePathChecks = concatMapStringsSep "\n" (
    source: "require_path ${escapeShellArg source.path}"
  ) mutableSources;
  runtimeVolumeChecks = concatMapStringsSep "\n" (
    volume: "require_volume ${escapeShellArg volume.volume}"
  ) runtimeVolumes;
  postgresDumpCommands = concatMapStringsSep "\n" (
    dump:
    "dump_postgres ${escapeShellArg dump.container} ${escapeShellArg dump.database} ${escapeShellArg dump.user} ${escapeShellArg dump.passwordFile} \"$stage_dir/${dump.outputName}\""
  ) postgresDumps;

  # Stop, stage, and restart each service individually to minimize downtime.
  stagePerServiceCommands = concatMapStringsSep "\n" (
    service:
    let
      sources = builtins.filter (s: s.service == service) mutableSources;
      volumes = builtins.filter (v: v.service == service) runtimeVolumes;
    in
    lib.concatStringsSep "\n" (
      [ "stop_service ${escapeShellArg service}" ]
      ++ map (s: "capture_path ${escapeShellArg s.path} \"$stage_dir/sources/${s.stageName}\"") sources
      ++ map (v: "capture_volume ${escapeShellArg v.volume} ${escapeShellArg v.destination}") volumes
      ++ [ "restart_stopped_services" ]
    )
  ) mutableServices;

  prepareScript = pkgs.writeShellApplication {
    name = "homestation-backup-prepare";
    runtimeInputs = with pkgs; [
      coreutils
      docker
      gnugrep
      gzip
      systemd
      util-linux
    ];
    text = ''
      stage_dir=${escapeShellArg localBackupStagingDirectory}
      stopped_services_file=${escapeShellArg stoppedServicesFile}
      aio_pause_marker=${escapeShellArg aioPauseMarker}
      aio_backup_directory=${escapeShellArg nextcloudAioBackupDirectory}
      aio_repository=${escapeShellArg nextcloudAioRepository}
      aio_operation_timeout=${toString aioOperationTimeoutSeconds}

      die() {
        printf 'homestation backup: %s\n' "$*" >&2
        exit 1
      }
      ${dockerFieldFn}
      if ! mountpoint --quiet -- /mnt/backup; then
        die "backup filesystem is not mounted at /mnt/backup"
      fi
      if [[ ! -r ${escapeShellArg localResticPassword} ]]; then
        die "local Restic password file is unavailable"
      fi
      if [[ -e "$aio_pause_marker" ]]; then
        die "a previous backup run still owns the AIO pause marker"
      fi

      rm -rf -- "$stage_dir"
      install -d -m 0700 -- "$stage_dir" "$(dirname -- "$stopped_services_file")"
      : >"$stopped_services_file"

      require_path() {
        [[ -e "$1" ]] || die "backup source is missing: $1"
      }
      require_service() {
        systemctl cat "$1" >/dev/null 2>&1 || die "required service unit is missing: $1"
      }
      volume_mountpoint() {
        local mp
        mp="$(docker volume inspect --format '{{.Mountpoint}}' "$1" 2>/dev/null)" ||
          die "required Docker volume is missing: $1"
        [[ -d "$mp" ]] || die "Docker volume has no readable mountpoint: $1"
        printf '%s\n' "$mp"
      }
      require_volume() {
        volume_mountpoint "$1" >/dev/null
      }

      dump_postgres() {
        local container="$1" database="$2" user="$3" dump_password_file="$4" output="$5"
        local temporary_output="''${output}.partial" password pgpass_password

        docker inspect "$container" >/dev/null 2>&1 || die "PostgreSQL container $container is missing"
        [[ "$(docker_field '{{.State.Running}}' "$container")" == "true" ]] ||
          die "PostgreSQL container $container is not running"
        [[ -r "$dump_password_file" ]] || die "PostgreSQL password file is unavailable for $container"

        password="$(<"$dump_password_file")"
        pgpass_password=''${password//\\/\\\\}
        pgpass_password=''${pgpass_password//:/\\:}
        pgpass_password=''${pgpass_password//$'\n'/\\n}
        mkdir -p -- "$(dirname -- "$output")"
        rm -f -- "$temporary_output"
        if ! printf '*:*:*:*:%s\n' "$pgpass_password" | docker exec -i "$container" sh -c '
          umask 077
          password_file="$(mktemp)"
          cleanup_password_file() {
            rm -f -- "$password_file"
          }
          trap cleanup_password_file EXIT
          cat >"$password_file"
          PGPASSFILE="$password_file" pg_dump \
            --no-password --clean --if-exists --no-owner --no-privileges \
            --format=plain --username="$1" --dbname="$2"
        ' -- "$user" "$database" | gzip --stdout >"$temporary_output"; then
          rm -f -- "$temporary_output"
          die "PostgreSQL logical dump failed for $container"
        fi
        mv -- "$temporary_output" "$output"
      }

      stop_service() {
        local service="$1"
        if systemctl is-active --quiet "$service"; then
          printf '%s\n' "$service" >>"$stopped_services_file"
          printf 'homestation backup: stopping %s\n' "$service" >&2
          systemctl stop "$service"
        fi
      }

      restart_stopped_services() {
        if [[ -s "$stopped_services_file" ]]; then
          while IFS= read -r service; do
            systemctl start "$service" || die "could not restart $service; cleanup will retry"
          done <"$stopped_services_file"
          : >"$stopped_services_file"
        fi
      }

      capture_path() {
        local source="$1" destination="$2"
        require_path "$source"
        if [[ -d "$source" ]]; then
          install -d -m 0700 -- "$destination"
          cp -a -- "$source"/. "$destination"/
        else
          install -d -m 0700 -- "$(dirname -- "$destination")"
          cp -a -- "$source" "$destination"
        fi
      }

      capture_volume() {
        local mountpoint
        mountpoint="$(volume_mountpoint "$1")"
        install -d -m 0700 -- "$stage_dir/runtime/$2"
        cp -a -- "$mountpoint"/. "$stage_dir/runtime/$2"/
      }

      ${directPathChecks}
      ${postgresDumpCommands}
      ${requireServiceCommands}
      ${mutablePathChecks}
      ${runtimeVolumeChecks}
      ${stagePerServiceCommands}

      wait_for_aio_borg() {
        local previous_id="$1" previous_started_at="$2" operation="$3" deadline="$4"
        local current_id="" current_started_at="" state="" exit_code=""

        while :; do
          current_id="$(docker_field '{{.Id}}' ${aioBorgContainer})"
          current_started_at="$(docker_field '{{.State.StartedAt}}' ${aioBorgContainer})"
          if [[ -n "$current_id" && ("$current_id" != "$previous_id" || "$current_started_at" != "$previous_started_at") ]]; then
            break
          fi
          (( $(date +%s) >= deadline )) && die "AIO $operation did not start within $aio_operation_timeout seconds"
          sleep 5
        done

        while :; do
          state="$(docker_field '{{.State.Status}}' ${aioBorgContainer})"
          case "$state" in
            exited)
              exit_code="$(docker inspect --format '{{.State.ExitCode}}' ${aioBorgContainer})"
              [[ "$exit_code" == "0" ]] || die "AIO $operation failed (Borg container exit code $exit_code)"
              return 0
              ;;
            created|running|restarting)
              (( $(date +%s) >= deadline )) && die "AIO $operation did not finish within $aio_operation_timeout seconds"
              sleep 30
              ;;
            *)
              die "AIO $operation ended in unexpected Borg container state: $state"
              ;;
          esac
        done
      }

      run_aio_operation() {
        local operation="$1" previous_id previous_started_at deadline
        local -a trigger_environment

        # AIO's trigger doesn't surface the Borg child's exit code and check is
        # asynchronous; wait on the child container transition and exit code.
        docker inspect ${aioMasterContainer} >/dev/null 2>&1 || die "AIO mastercontainer is missing"
        [[ "$(docker_field '{{.State.Running}}' ${aioMasterContainer})" == "true" ]] ||
          die "AIO mastercontainer is not running"
        docker exec ${aioMasterContainer} test -e /mnt/docker-aio-config/data/daily_backup_time >/dev/null 2>&1 &&
          die "disable AIO's native daily schedule before using this timer"
        docker exec ${aioMasterContainer} test -e /mnt/docker-aio-config/data/daily_backup_running >/dev/null 2>&1 &&
          die "another AIO backup operation is already running"

        previous_id="$(docker_field '{{.Id}}' ${aioBorgContainer})"
        previous_started_at="$(docker_field '{{.State.StartedAt}}' ${aioBorgContainer})"
        deadline=$(($(date +%s) + aio_operation_timeout))
        if [[ "$operation" == "backup" ]]; then
          trigger_environment=(--env DAILY_BACKUP=1 --env START_CONTAINERS=1)
        else
          trigger_environment=(--env CHECK_BACKUP=1)
        fi

        timeout --foreground --kill-after=1m "$aio_operation_timeout" \
          docker exec "''${trigger_environment[@]}" ${aioMasterContainer} /daily-backup.sh ||
          die "AIO $operation trigger failed or exceeded $aio_operation_timeout seconds"
        wait_for_aio_borg "$previous_id" "$previous_started_at" "$operation" "$deadline"
      }

      run_aio_operation backup
      run_aio_operation check

      [[ ! -e "$aio_pause_marker" ]] || die "AIO pause marker already exists"
      : >"$aio_pause_marker"
      if ! docker pause ${aioMasterContainer} >/dev/null; then
        rm -f -- "$aio_pause_marker"
        die "could not pause AIO before repository replication"
      fi

      [[ "$(docker_field '{{.State.Paused}}' ${aioMasterContainer})" == "true" ]] ||
        die "AIO mastercontainer did not remain paused"
      [[ "$(docker_field '{{.State.Status}}' ${aioBorgContainer})" == "exited" ]] ||
        die "AIO Borg container is active after its check"
      if docker inspect --format '{{range .Config.Env}}{{println .}}{{end}}' ${aioBorgContainer} |
        grep -Eq '^BORG_REMOTE_REPO=.+$'; then
        die "AIO is configured with a remote Borg repository"
      fi
      actual_backup_directory="$(docker inspect --format '{{range .Mounts}}{{if eq .Destination "/mnt/borgbackup"}}{{.Source}}{{end}}{{end}}' ${aioBorgContainer})"
      [[ "$actual_backup_directory" == "$aio_backup_directory" ]] ||
        die "AIO Borg mount is $actual_backup_directory, expected $aio_backup_directory"
      [[ -f "$aio_repository/config" ]] || die "AIO Borg repository is unavailable at $aio_repository"

      printf 'homestation backup: AIO Borg repository is ready for replication\n' >&2
    '';
  };

  cleanupScript = pkgs.writeShellApplication {
    name = "homestation-backup-cleanup";
    runtimeInputs = with pkgs; [
      coreutils
      docker
      systemd
    ];
    text = ''
      stage_dir=${escapeShellArg localBackupStagingDirectory}
      stopped_services_file=${escapeShellArg stoppedServicesFile}
      aio_pause_marker=${escapeShellArg aioPauseMarker}
      cleanup_status=0

      set +e
      ${dockerFieldFn}
      if [[ -e "$aio_pause_marker" ]]; then
        unpaused=false
        if ! docker inspect ${aioMasterContainer} >/dev/null 2>&1; then
          printf 'homestation backup: AIO mastercontainer disappeared while paused\n' >&2
          cleanup_status=1
        elif [[ "$(docker_field '{{.State.Paused}}' ${aioMasterContainer})" != "true" ]]; then
          printf 'homestation backup: AIO mastercontainer was not paused during cleanup\n' >&2
          cleanup_status=1
        else
          for ((attempt = 1; attempt <= 3; attempt++)); do
            if docker unpause ${aioMasterContainer} >/dev/null; then
              unpaused=true
              printf 'homestation backup: AIO mastercontainer unpaused\n' >&2
              break
            fi
            sleep 1
          done
          if [[ "$unpaused" != "true" ]]; then
            printf 'homestation backup: could not unpause AIO mastercontainer\n' >&2
            cleanup_status=1
          fi
        fi
        if [[ "$unpaused" == "true" || ! -e "$aio_pause_marker" ]]; then
          rm -f -- "$aio_pause_marker" || cleanup_status=1
        fi
      fi

      if [[ -f "$stopped_services_file" ]]; then
        mapfile -t stopped_services <"$stopped_services_file"
        for ((index = ''${#stopped_services[@]} - 1; index >= 0; index--)); do
          service="''${stopped_services[index]}"
          [[ -z "$service" ]] && continue
          printf 'homestation backup: starting %s\n' "$service" >&2
          if ! systemctl start "$service"; then
            printf 'homestation backup: could not start %s\n' "$service" >&2
            cleanup_status=1
          fi
        done
      fi

      if ! rm -rf -- "$stage_dir"; then
        printf 'homestation backup: could not remove staging data\n' >&2
        cleanup_status=1
      fi
      exit "$cleanup_status"
    '';
  };

  offsiteMirrorScript = pkgs.writeShellApplication {
    name = "homestation-offsite-mirror";
    runtimeInputs = with pkgs; [
      docker
      rclone
    ];
    text = ''
      aio_repository=${escapeShellArg nextcloudAioRepository}
      aio_pause_marker=${escapeShellArg aioPauseMarker}
      remote_aio_repository=${escapeShellArg oneDriveAioRepository}
      rclone_config=${escapeShellArg oneDriveRcloneConfig}

      die() {
        printf 'homestation offsite backup: %s\n' "$*" >&2
        exit 1
      }
      ${dockerFieldFn}
      ${assertAioPausedForReplication}
      printf 'homestation offsite backup: mirroring AIO Borg repository\n' >&2
      rclone --config "$rclone_config" sync "$aio_repository" "$remote_aio_repository"
      rclone --config "$rclone_config" lsf "$remote_aio_repository/config" >/dev/null
    '';
  };

  offsitePrepareScript = pkgs.writeShellApplication {
    name = "homestation-offsite-prepare";
    runtimeInputs = with pkgs; [
      coreutils
      docker
      rclone
      restic
      systemd
    ];
    text = ''
      local_repository=${escapeShellArg localResticRepository}
      local_password_file=${escapeShellArg localResticPassword}
      remote_repository=${escapeShellArg oneDriveResticRepository}
      remote_password_file=${escapeShellArg offsiteResticPassword}
      rclone_config=${escapeShellArg oneDriveRcloneConfig}
      rclone_config_seed=${escapeShellArg oneDriveRcloneConfigSeed}
      remote_name=${escapeShellArg oneDriveRemote}
      aio_repository=${escapeShellArg nextcloudAioRepository}
      aio_pause_marker=${escapeShellArg aioPauseMarker}

      die() {
        printf 'homestation offsite backup: %s\n' "$*" >&2
        exit 1
      }
      ${dockerFieldFn}
      # Seed only when absent: the live copy holds the newest rotated token.
      if [[ ! -s "$rclone_config" ]]; then
        [[ -r "$rclone_config_seed" ]] || die "the OneDrive rclone seed config is unavailable"
        printf 'homestation offsite backup: seeding the persistent rclone config from sops\n' >&2
        install -D -m 0600 -- "$rclone_config_seed" "$rclone_config"
      fi

      local_state="$(systemctl show --property=ActiveState --value restic-backups-local.service)"
      [[ "$local_state" == "active" || "$local_state" == "activating" ]] ||
        die "the local backup service is not active"
      ${assertAioPausedForReplication}
      restic --repo "$local_repository" --password-file "$local_password_file" cat config >/dev/null 2>&1 ||
        die "local Restic repository is unavailable"
      [[ -r "$remote_password_file" && -r "$rclone_config" ]] || die "offsite secret is unavailable"
      rclone --config "$rclone_config" lsd "$remote_name:" >/dev/null ||
        die "OneDrive rclone remote $remote_name is unavailable"
      export RCLONE_CONFIG="$rclone_config"

      if ! restic --repo "$remote_repository" --password-file "$remote_password_file" cat config >/dev/null 2>&1; then
        printf 'homestation offsite backup: initializing the independent remote Restic repository\n' >&2
        restic --repo "$remote_repository" --password-file "$remote_password_file" init
      fi

      printf 'homestation offsite backup: copying Restic snapshots\n' >&2
      restic \
        --repo "$remote_repository" --password-file "$remote_password_file" \
        --from-repo "$local_repository" --from-password-file "$local_password_file" \
        copy
    '';
  };

  dockerUnitDeps = {
    after = [
      "docker.service"
      "docker.socket"
    ];
    requires = [
      "docker.service"
      "docker.socket"
    ];
  };
in
{
  services.restic.backups = {
    local = {
      repository = localResticRepository;
      passwordFile = localResticPassword;
      initialize = true;
      paths = directPaths ++ [ localBackupStagingDirectory ];
      backupPrepareCommand = "${prepareScript}/bin/homestation-backup-prepare";
      backupCleanupCommand = "${cleanupScript}/bin/homestation-backup-cleanup";
      extraBackupArgs = [
        "--one-file-system"
        "--exclude-caches"
        "--tag local-application"
      ];
      pruneOpts = [
        "--tag local-application"
        "--keep-daily 7"
        "--keep-weekly 4"
        "--keep-monthly 12"
      ];
      runCheck = true;
      progressFps = resticProgressFps;
      timerConfig = {
        OnCalendar = "*-*-* 03:30:00";
        RandomizedDelaySec = "30m";
        Persistent = true;
      };
    };

    offsite = {
      repository = oneDriveResticRepository;
      passwordFile = offsiteResticPassword;
      rcloneConfigFile = oneDriveRcloneConfig;
      backupPrepareCommand = "${offsitePrepareScript}/bin/homestation-offsite-prepare";
      runCheck = true;
      progressFps = resticProgressFps;
      timerConfig = null;
    };
  };

  systemd.services = {
    "restic-backups-local" = dockerUnitDeps // {
      unitConfig.RequiresMountsFor = [
        "/mnt/backup"
        localBackupStagingDirectory
        localResticRepository
        nextcloudAioRepository
      ];
      serviceConfig = {
        TimeoutStartSec = "24h";
        ExecStartPost = "${pkgs.systemd}/bin/systemctl start --wait restic-backups-offsite.service";
      };
    };

    "restic-backups-offsite" = dockerUnitDeps // {
      path = [ pkgs.rclone ];
      unitConfig = {
        ConditionPathExists = aioPauseMarker;
        RequiresMountsFor = [
          "/mnt/backup"
          localResticRepository
          nextcloudAioRepository
        ];
      };
      serviceConfig = {
        TimeoutStartSec = "24h";
        ExecStartPost = "${offsiteMirrorScript}/bin/homestation-offsite-mirror";
        StateDirectory = offsiteStateDirectory;
        StateDirectoryMode = "0700";
      };
    };
  };
}
