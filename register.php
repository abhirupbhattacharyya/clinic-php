<?php
require_once 'auth.php';
require_once 'db.php';

redirect_if_logged_in();

$error = '';
$success = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {

    $name     = trim($_POST['name']);
    $email    = trim($_POST['email']);
    $password = $_POST['password'];
    $confirm  = $_POST['confirm'];

    if ($name === '' || $email === '' || $password === '') {
        $error = 'Please fill in all fields.';
    } elseif (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
        $error = 'Please enter a valid email address.';
    } elseif (strlen($password) < 6) {
        $error = 'Password must be at least 6 characters.';
    } elseif ($password !== $confirm) {
        $error = 'Passwords do not match.';
    } else {

        $stmt = mysqli_prepare($conn, "SELECT id FROM users WHERE email = ?");
        mysqli_stmt_bind_param($stmt, 's', $email);
        mysqli_stmt_execute($stmt);
        mysqli_stmt_store_result($stmt);

        if (mysqli_stmt_num_rows($stmt) > 0) {
            $error = 'An account with this email already exists.';
        } else {

            $hash = password_hash($password, PASSWORD_DEFAULT);

            $stmt = mysqli_prepare($conn,
                "INSERT INTO users (name, email, password, role) VALUES (?, ?, ?, 'PATIENT')");
            mysqli_stmt_bind_param($stmt, 'sss', $name, $email, $hash);
            mysqli_stmt_execute($stmt);

            $new_id = mysqli_insert_id($conn);

            $stmt = mysqli_prepare($conn, "INSERT INTO patient_profiles (user_id) VALUES (?)");
            mysqli_stmt_bind_param($stmt, 'i', $new_id);
            mysqli_stmt_execute($stmt);

            $success = 'Account created! You can now log in.';
            $name = $email = '';
        }
    }
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sign Up - Clinic</title>
</head>
<body>

    <h1>Patient Sign Up</h1>
    <?php if ($error !== ''): ?>
        <p style="color: red;"><?php echo $error; ?></p>
    <?php endif; ?>

    <?php if ($success !== ''): ?>
        <p style="color: green;"><?php echo $success; ?></p>
    <?php endif; ?>
    <form method="POST" action="register.php">

        <label for="name">Full name</label><br>
        <input type="text" id="name" name="name" value="<?php echo htmlspecialchars($name ?? ''); ?>" required><br><br>

        <label for="email">Email</label><br>
        <input type="email" id="email" name="email" value="<?php echo htmlspecialchars($email ?? ''); ?>" required><br><br>
        
        <label for="password">Password</label><br>
        <input type="password" id="password" name="password" minlength="6" required><br><br>

        <label for="confirm">Confirm password</label><br>
        <input type="password" id="confirm" name="confirm" required><br><br>

        <button type="submit">Sign Up</button>

    </form>

    <p>Already have an account? <a href="login.php">Log in</a></p>

</body>
</html>