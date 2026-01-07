# modules/monitoring.nix
{
  config,
  lib,
  pkgs,
  ...
}: let
  grafanaConfiguration = pkgs.writeText "grafana.ini" ''
    [server]
    http_port = 3000

    [auth.anonymous]
    enabled = true
    org_role = Admin

    [panels]
    disable_sanitize_html = true
  '';
in {
  environment.systemPackages = [
  ];

  services = {
    prometheus = {
      enable = false;
      port = 9090;
      exporters = {
        node = {
          enable = true;
          enabledCollectors = ["systemd" "processes"];
          port = 9100;
        };
      };
      scrapeConfigs = [
        {
          job_name = "node";
          static_configs = [
            {
              targets = ["localhost:9100"];
            }
          ];
        }
      ];
    };

    grafana = {
      enable = false;
      settings = {
        server = {
          domain = "localhost";
          protocol = "http";
          http_addr = "127.0.0.1";
          http_port = 3000;
          root_url = "https://grafana.domain.com";
        };
      };
      provision = {
        enable = false;
        datasources = [
          {
            name = "Prometheus";
            type = "prometheus";
            url = "http://localhost:9090";
            isDefault = true;
          }
        ];
      };
    };

    loki = {
      enable = false;
      configuration = {
        server.http_listen_port = 3100;
        auth_enabled = false;

        ingester = {
          lifecycler = {
            address = "127.0.0.1";
            ring = {
              kvstore = {
                store = "inmemory";
              };
              replication_factor = 1;
            };
          };
          chunk_idle_period = "1h";
          max_chunk_age = "1h";
          chunk_target_size = 1048576;
          chunk_retain_period = "30s";
          max_transfer_retries = 0;
        };

        schema_config = {
          configs = [
            {
              from = "2020-10-24";
              store = "boltdb-shipper";
              object_store = "filesystem";
              schema = "v11";
              index = {
                prefix = "index_";
                period = "24h";
              };
            }
          ];
        };

        storage_config = {
          boltdb_shipper = {
            active_index_directory = "/var/lib/loki/boltdb-shipper-active";
            cache_location = "/var/lib/loki/boltdb-shipper-cache";
            cache_ttl = "24h";
            shared_store = "filesystem";
          };

          filesystem = {
            directory = "/var/lib/loki/chunks";
          };
        };

        limits_config = {
          enforce_metric_name = false;
          reject_old_samples = true;
          reject_old_samples_max_age = "168h";
        };

        chunk_store_config = {
          max_look_back_period = "0s";
        };

        table_manager = {
          retention_deletes_enabled = false;
          retention_period = "0s";
        };
      };
    };
  };
}
