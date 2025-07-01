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
    enablePHP = true;
    virtualHosts."localhost" = { 
      documentRoot = "/var/www/html"; 
      extraConfig = '' DirectoryIndex index.php '';
    };
  };
  environment.etc."index.php".text = ''
    <?php
    $pdo = new PDO('mysql:host=${v.dbHost};dbname=${v.dbName}', '${v.dbUser}', '${v.dbPassword}');
    if ($_SERVER["REQUEST_METHOD"] === "POST" && !empty($_POST["text"])) {
        $stmt = $pdo->prepare("INSERT INTO eintraege (text) VALUES (?)");
        $stmt->execute([$_POST["text"]]);
    }
    $eintraege = $pdo->query("SELECT id, text FROM eintraege ORDER BY id DESC")->fetchAll();
    ?>
    <!DOCTYPE html>
    <html>
    <head><title>Guestbook</title></head>
    <body>
        <h1>Guestbook</h1>
        <form method="post">
            <input name="text" required>
            <button>Eintragen</button>
        </form>
        <ul>
            <?php foreach ($eintraege as $eintrag): ?>
                <li><?= htmlspecialchars($eintrag["id"]) ?>: <?= htmlspecialchars($eintrag["text"]) ?></li>
            <?php endforeach; ?>
        </ul>
    </body>
    </html>
  '';

  fileSystems."/var/www/html/index.php" = {
    device = "/etc/index.php";
    options = [ "bind" ];
  };

}
