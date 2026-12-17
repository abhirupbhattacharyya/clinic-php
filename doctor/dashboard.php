<?php
require_once __DIR__ . '/../auth.php';
require_role('DOCTOR');
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Doctor Dashboard - Clinic</title>
</head>
<body>
    <h1>Doctor Dashboard</h1>
    <p>Welcome, <?php echo htmlspecialchars($_SESSION['name']); ?>!</p>
    <p><a href="../logout.php">Log out</a></p>
</body>
</html>