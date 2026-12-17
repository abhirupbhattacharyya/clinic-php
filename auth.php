<?php
// Page protection and login helpers.

session_start();

// Gives back the dashboard address for a role
function dashboard_url($role) {
    if ($role === 'ADMIN') {
        return '/clinic-php/admin/dashboard.php';
    } elseif ($role === 'DOCTOR') {
        return '/clinic-php/doctor/dashboard.php';
    } else {
        return '/clinic-php/patient/dashboard.php';
    }
}

// For login and sign-up pages: already logged in? Go to your dashboard.
function redirect_if_logged_in() {
    if (isset($_SESSION['user_id'])) {
        header('Location: ' . dashboard_url($_SESSION['role']));
        exit;
    }
}

// For protected pages: only the given role may enter.
function require_role($role) {

    if (!isset($_SESSION['user_id'])) {
        header('Location: /clinic-php/login.php');
        exit;
    }

    if ($_SESSION['role'] !== $role) {
        http_response_code(403);
        exit('Access denied. You do not have permission to view this page.');
    }
}