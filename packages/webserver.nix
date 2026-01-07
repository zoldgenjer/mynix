{pkgs, ...}:{

  environment.systemPackages = [
    pkgs.nssTools
    pkgs.openssl
    pkgs.coreutils
  ];
  
  services.caddy = {
    enable = false;
    virtualHosts = {
      "lanlocalhost" = {
        serverAliases = ["www.toko.com"];
        extraConfig = ''
          tls internal
          reverse_proxy localhost:3000
          encode gzip
          root * /srv/http
          log {
            output file /var/log/caddy/access.log
          }
        '';
      };
    };
  };

  services.envoy = {
    enable = false;
    settings = {
      listeners = [
        {
        name = "listener_0";
        address = {
          socket_address = {
            address = "0.0.0.0";
            port_value = 80;
          };
       };
       filter_chains = [
         {
         filters = [
           {
           name = "envoy.filters.network.http_connection_manager";
           typed_config = {
             "@type" = "type.googleapis.com";
             stat_prefix = "ingress_http";
             codec_type = "AUTO";
             route_config = {
               name = "local_route";
               virtual_hosts = [
                 {
                 name = "backend";
                 domains = ["*"];
                 routes = [{
                   match = { prefix = "/"; };
                   route = { cluster = "your_cluster_name"; };
                   }];
                 }
               ];
             };
             http_filters = [
               {
               name = "envoy.filters.http.router";
               typed_config = {
                 "@type" = "type.googleapis.com";
               };
               }
            ];
          };
            }
          ];
        }
      ];
    }
  ];
  clusters = [
    {
      name = "your_cluster_name";
      type = "STATIC";
      lb_policy = "ROUND_ROBIN";
      load_assignment = {
        cluster_name = "your_cluster_name";
        endpoints = [
          {
            lb_endpoints = [
              {
                endpoint = {
                  address = {
                    socket_address = {
                      address = "127.0.0.1"; # Replace with your backend IP
                      port_value = 8080; # Replace with your backend port
                    };
                  };
                };
              }
            ];
          }
        ];
      };
    }
  ];
};

};
  


  networking.extraHosts = "127.0.0.1 lanlocalhost";
  networking.firewall.allowedTCPPorts = [80 443];
}
