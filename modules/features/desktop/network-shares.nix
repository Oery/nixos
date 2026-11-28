# Find and open SMB shares on the LAN from Nautilus (gvfs is in gnome-services).
_: {
  den.aspects.network-shares = {
    nixos = _: {
      services = {
        # Bonjour/mDNS discovery: how the Seagate Central (and most NAS boxes)
        # announce themselves. openFirewall (default true) opens UDP 5353.
        avahi = {
          enable = true;
          nssmdns4 = true;
        };

        # Avahi owns mDNS; resolved's own responder would fight it for port 5353.
        resolved.settings.Resolve.MulticastDNS = "no";
      };

      # Client-only config read by libsmbclient (gvfs, smbclient); no smbd runs.
      # The Seagate Central only speaks SMB1, so allow it as the floor.
      environment.etc."samba/smb.conf".text = ''
        [global]
          client min protocol = NT1
      '';
    };
  };
}
