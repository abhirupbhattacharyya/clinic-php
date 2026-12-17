<?php
// Page protection: include this at the top of every protected page.

session_start();

function require_role($role) {

    // Not logged in at all? Send to the login page.
    if (!isset($_SESSION['user_id'])) {
        header('Location: /clinic-php/login.php');
        exit;
    }

    // Logged in, but the wrong role? Block the page.
    if ($_SESSION['role'] !== $role) {
        http_response_code(403);
        exit('Access denied. You do not have permission to view this page.');
    }
}