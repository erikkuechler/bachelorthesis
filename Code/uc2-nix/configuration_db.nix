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
  
  services.mysql = {
    enable = true;
    package = pkgs.mariadb;
    settings.mysqld.bind-address = "0.0.0.0";
    initialScript = pkgs.writeText "init.sql" '' 
      CREATE DATABASE IF NOT EXISTS ${v.dbName}; USE ${v.dbName}; CREATE TABLE IF NOT EXISTS eintraege ( id INT AUTO_INCREMENT PRIMARY KEY, text VARCHAR(255) NOT NULL ); CREATE USER IF NOT EXISTS '${v.dbUser}'@'%' IDENTIFIED BY '${v.dbPassword}'; GRANT ALL PRIVILEGES ON ${v.dbName}.* TO '${v.dbUser}'@'%'; FLUSH PRIVILEGES; 
    '';
  };
  
}
