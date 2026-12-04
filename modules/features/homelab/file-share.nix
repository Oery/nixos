_:
let
  lan = "enp3s0";
in
{
  den.aspects.file-share.nixos = {
    services = {
      samba = {
        enable = true;
        # NetBIOS (nmbd, ports 137-139) is only needed by pre-SMB2 clients.
        nmbd.enable = false;
        settings = {
          global = {
            "server string" = "Fate";
            "server role" = "standalone server";
            "security" = "user";
            "map to guest" = "never";
            "server min protocol" = "SMB2_10";
          };

          oery = {
            path = "/home/oery";
            browseable = "yes";
            "read only" = "no";
            "guest ok" = "no";
            "valid users" = "oery";
            "create mask" = "0644";
            "directory mask" = "0755";
          };
        };
      };

      samba-wsdd = {
        enable = true;
        interface = lan;
        openFirewall = true;
      };

      # nixpkgs' Samba is built without avahi, so announce it with a static
      # service, and publish Fate's address so fate.local resolves.
      avahi = {
        settings.publish = {
          disable-publishing = false;
          publish-addresses = true;
        };
        extraServiceFiles.smb = ''
          <?xml version="1.0" standalone='no'?>
          <!DOCTYPE service-group SYSTEM "avahi-service.dtd">
          <service-group>
            <name replace-wildcards="yes">%h</name>
            <service>
              <type>_smb._tcp</type>
              <port>445</port>
            </service>
          </service-group>
        '';
      };
    };

    networking.firewall.interfaces.${lan}.allowedTCPPorts = [ 445 ];
  };
}
