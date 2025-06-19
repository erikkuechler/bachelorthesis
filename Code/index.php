<?php
$pdo = new PDO('mysql:host=localhost;dbname=gaestebuch', 'user', 'pass');
if ($_SERVER["REQUEST_METHOD"] === "POST" && !empty($_POST["text"])) {
    $stmt = $pdo->prepare("INSERT INTO eintraege (text) VALUES (?)");
    $stmt->execute([$_POST["text"]]);
}
$eintraege = $pdo->query("SELECT id, text FROM eintraege ORDER BY id DESC")->fetchAll();
?>
<!DOCTYPE html>
<html>
<head><title>Gästebuch</title></head>
<body>
    <h1>Gästebuch</h1>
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
