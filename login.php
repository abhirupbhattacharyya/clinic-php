<?php
session_start();
require_once 'db.php';

$error = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {

    $email    = trim($_POST['email']);
    $password = $_POST['password'];

    $stmt = mysqli_prepare($conn,
        "SELECT id, name, password, role, is_active FROM users WHERE email = ?");
    mysqli_stmt_bind_param($stmt, 's', $email);
    mysqli_stmt_execute($stmt);
    $result = mysqli_stmt_get_result($stmt);
    $user = mysqli_fetch_assoc($result);

    if (!$user || !password_verify($password, $user['password'])) {
        $error = 'Invalid email or password.';
    } elseif (!$user['is_active']) {
        $error = 'This account has been deactivated. Please contact the clinic.';
    } else {
        session_regenerate_id(true);
        $_SESSION['user_id'] = $user['id'];
        $_SESSION['name']    = $user['name'];
        $_SESSION['role']    = $user['role'];

        // Send each role to its own dashboard
        if ($user['role'] === 'ADMIN') {
            header('Location: admin/dashboard.php');
        } elseif ($user['role'] === 'DOCTOR') {
            header('Location: doctor/dashboard.php');
        } else {
            header('Location: patient/dashboard.php');
        }
        exit;
    }
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Log In - Clinic</title>
</head>
<body>

    <h1>Log In</h1>

    <?php if ($error !== ''): ?>
        <p style="color: red;"><?php echo $error; ?></p>
    <?php endif; ?>

    <form method="POST" action="login.php">

        <label for="email">Email</label><br>
        <input type="email" id="email" name="email" required><br><br>

        <label for="password">Password</label><br>
        <input type="password" id="password" name="password" required><br><br>

        <button type="submit">Log In</button>

    </form>

    <p>New patient? <a href="register.php">Sign up</a></p>

</body>
</html>