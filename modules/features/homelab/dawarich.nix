_: {
  den.aspects.dawarich = {
    nixos = {
      services.dawarich = {
        enable = true;
        configureNginx = false;
        localDomain = "fate";
        webPort = 3002;
        environment.APPLICATION_HOSTS = "127.0.0.1,::1,fate,100.124.121.72,192.168.1.18";
      };

      services.nginx.virtualHosts."dawarich" = {
        listen = [
          {
            addr = "0.0.0.0";
            port = 3000;
          }
        ];

        locations."/" = {
          proxyPass = "http://127.0.0.1:3002";
          # recommendedProxySettings uses `Host $host` (drops :3000), and its
          # include lands after extraConfig, so overriding there is silently
          # ignored. Define the full header set here instead.
          recommendedProxySettings = false;
          proxyWebsockets = true;

          extraConfig = ''
            client_max_body_size 500m;
            # $host:$server_port keeps the :3000 port so Rails redirects stay
            # on this vhost instead of dropping to port 80. ($http_host would
            # also work but trips the nginx gixy host_spoofing check.)
            proxy_set_header Host $host:$server_port;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
            proxy_set_header X-Forwarded-Host $host:$server_port;
            proxy_set_header X-Forwarded-Server $hostname;
            proxy_set_header X-Forwarded-Port $server_port;
          '';
        };
      };

      networking.firewall.allowedTCPPorts = [ 3000 ];
    };
  };
}
