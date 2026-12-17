<?php
require_once 'db.php';

echo "Connected to clinic_db! ✅<br>";

$result = mysqli_query($conn, "SHOW TABLES");
echo "Number of tables: " . mysqli_num_rows($result);