{ config, pkgs, ... }:
let v = import ./vars.nix;
in {
  imports = [ ./hardware-configuration.nix ];
  boot.loader.grub.enable = true;
  boot.loader.grub.device = "/dev/sda";
  networking.hostName = "nixos1"; 
  networking.interfaces.ens18.ipv4.addresses = [{
    address = "192.168.100.20";
    prefixLength = 24;
  }];
  networking.defaultGateway = "192.168.100.1";
  networking.nameservers = [ "8.8.8.8" ];
  networking.firewall.allowedTCPPorts = [ 22 80 3306 ];
  time.timeZone = "Europe/Berlin";
  i18n.defaultLocale = "de_DE.UTF-8";
  console.keyMap = "de";
  services.openssh = {
    enable = true;
    permitRootLogin = "yes";
  };
  users.users.root.openssh.authorizedKeys.keys = [
    "ssh-rsa ..."
  ];
  system.stateVersion = "25.05";
  
  services.httpd = { 
    enable = true;
    virtualHosts."localhost" = { documentRoot = "/var/www/html"; }; 
  };
  environment.etc."index.html".text = "<h1>Hallo Welt</h1>";
  fileSystems."/var/www/html/index.html" = {
    device = "/etc/index.html";
    options = [ "bind" ];
  };

  services.haproxy = {
    enable = true;
    config = ''
      defaults
        mode http
      frontend f
        bind *:80
        default_backend b
      backend b
        server w1 192.168.100.22:80
        server w2 192.168.100.23:80
        server w3 192.168.100.24:80
    '';
  };

}
