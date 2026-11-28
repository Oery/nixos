# Find and open SMB shares on the LAN from Nautilus (gvfs is in gnome-services).
_: {
  den.aspects.network-shares = {
    nixos =
      { config, lib, ... }:
      {
        services = {
          # Bonjour/mDNS discovery: how the Seagate Central (and most NAS boxes)
          # announce themselves. openFirewall (default true) opens UDP 5353.
          avahi = {
            enable = true;
            nssmdns4 = true;
          };

          # Avahi owns mDNS; resolved's own responder would fight it for port 5353.
          resolved.settings.Resolve.MulticastDNS = "no";

          # On a host that also runs the Samba server (file-share), its module
          # owns smb.conf, so the client setting below goes there instead.
          samba.settings.global."client min protocol" = "NT1";
        };

        # Client-only config read by libsmbclient (gvfs, smbclient).
        # The Seagate Central only speaks SMB1, so allow it as the floor.
        environment.etc."samba/smb.conf" = lib.mkIf (!config.services.samba.enable) {
          text = ''
            [global]
              client min protocol = NT1
          '';
        };
      };
  };
}
