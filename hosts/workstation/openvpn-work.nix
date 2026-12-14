# On-demand OpenVPN client. Secrets come from sops-nix (see modules/secrets.nix).
# Start/stop: systemctl start|stop openvpn-work (or click the Waybar VPN module).
{ config, pkgs, lib, ... }:

let
  # true : all traffic goes through the VPN while it runs
  # false: ignore the pushed default gateway (only pushed routes + DNS apply)
  fullTunnel = true;

  resolvedScript =
    "${pkgs.update-systemd-resolved}/libexec/openvpn/update-systemd-resolved";
in
{
  # networkd keeps pushed routes instead of removing them as "foreign" ones.
  # Intentionally no .network unit for tun0: it would reset the DNS settings
  # that update-systemd-resolved pushes into resolved.
  systemd.network.config.networkConfig.ManageForeignRoutes = false;

  sops.secrets."vpn/remote" = { };
  sops.secrets."vpn/server-name" = { };
  sops.secrets."vpn/ca" = { };
  sops.secrets."vpn/cert" = { };
  sops.secrets."vpn/key" = { };
  sops.secrets."vpn/tls-crypt" = { };

  # Rendered at activation into /run/secrets/rendered/work.ovpn
  sops.templates."work.ovpn".content = ''
    client
    dev tun0
    dev-type tun
    proto udp
    remote ${config.sops.placeholder."vpn/remote"} 1194
    resolv-retry infinite
    nobind
    persist-key
    persist-tun
    remote-cert-tls server
    verify-x509-name ${config.sops.placeholder."vpn/server-name"} name
    auth SHA256
    auth-nocache
    cipher AES-128-GCM
    tls-client
    tls-version-min 1.2
    tls-cipher TLS-ECDHE-ECDSA-WITH-AES-128-GCM-SHA256
    verb 3

    ca        ${config.sops.secrets."vpn/ca".path}
    cert      ${config.sops.secrets."vpn/cert".path}
    key       ${config.sops.secrets."vpn/key".path}
    tls-crypt ${config.sops.secrets."vpn/tls-crypt".path}
  '';

  services.openvpn.servers.work = {
    autoStart = false;
    updateResolvConf = false;   # resolved handles DNS via the script below
    config = ''
      config ${config.sops.templates."work.ovpn".path}

      ${lib.optionalString (!fullTunnel) ''
        pull-filter ignore "redirect-gateway"
      ''}
      script-security 2
      setenv PATH ${pkgs.coreutils}/bin
      up ${resolvedScript}
      up-restart
      down ${resolvedScript}
      down-pre
    '';
  };

  # Start/stop without a password prompt, for wheel members and this unit only.
  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (action.id == "org.freedesktop.systemd1.manage-units" &&
          action.lookup("unit") == "openvpn-work.service" &&
          subject.isInGroup("wheel")) {
        return polkit.Result.YES;
      }
    });
  '';
}
