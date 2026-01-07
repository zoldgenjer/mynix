# modules/tracing.nix
{
  config,
  lib,
  pkgs,
  ...
}: {
  environment.systemPackages = [
  ];

  # OpenTelemetry Collector Configuration
  services.opentelemetry-collector = {
    enable = false;
    settings = {
      receivers = {
        jaeger = {
          protocols = {
            grpc = {endpoint = "0.0.0.0:14250";};
            thrift_http = {endpoint = "0.0.0.0:14268";};
          };
        };
        otlp = {
          protocols = {
            grpc = {endpoint = "0.0.0.0:4317";};
            http = {endpoint = "0.0.0.0:4318";};
          };
        };
      };

      processors = {
        batch = {};
      };

      exporters = {
        debug = {
          verbosity = "detailed";
        };
        jaeger = {
          endpoint = "localhost:14250";
          tls = {insecure = true;};
        };
        prometheus = {
          endpoint = "0.0.0.0:8889";
        };
        loki = {
          endpoint = "http://localhost:3100/loki/api/v1/push";
        };
      };

      service = {
        pipelines = {
          traces = {
            receivers = ["jaeger" "otlp"];
            processors = ["batch"];
            exporters = ["jaeger" "debug"];
          };
          metrics = {
            receivers = ["otlp"];
            processors = ["batch"];
            exporters = ["prometheus" "debug"];
          };
          logs = {
            receivers = ["otlp"];
            processors = ["batch"];
            exporters = ["loki" "debug"];
          };
        };
      };
    };
  };
}
