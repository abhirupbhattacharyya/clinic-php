-- Clinic System: database schema
-- Creates all 12 tables inside clinic_db

USE clinic_db;

-- 1. Everyone who logs in
CREATE TABLE users (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    email       VARCHAR(100) NOT NULL UNIQUE,
    password    VARCHAR(255) NOT NULL,
    role        ENUM('PATIENT','DOCTOR','ADMIN') NOT NULL,
    is_active   BOOLEAN NOT NULL DEFAULT TRUE,
    created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 2. Extra info for doctors
CREATE TABLE doctor_profiles (
    user_id        INT PRIMARY KEY,
    speciality     VARCHAR(100) NOT NULL,
    qualification  VARCHAR(100) NOT NULL,
    fee            DECIMAL(8,2) NOT NULL,
    day_off        ENUM('MON','TUE','WED','THU','FRI','SAT','SUN') NOT NULL,
    photo_path     VARCHAR(255) NULL,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

-- 3. Extra info for patients
CREATE TABLE patient_profiles (
    user_id             INT PRIMARY KEY,
    date_of_birth       DATE NULL,
    gender              ENUM('MALE','FEMALE','OTHER') NULL,
    phone               VARCHAR(15) NULL,
    address             VARCHAR(255) NULL,
    emergency_name      VARCHAR(100) NULL,
    emergency_relation  VARCHAR(50) NULL,
    emergency_phone     VARCHAR(15) NULL,
    blood_group         ENUM('A+','A-','B+','B-','AB+','AB-','O+','O-') NULL,
    allergies           TEXT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

-- 4. Doctors' working slots (one row per green cube)
CREATE TABLE doctor_slots (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    doctor_id  INT NOT NULL,
    slot_date  DATE NOT NULL,
    slot_time  TIME NOT NULL,
    UNIQUE (doctor_id, slot_date, slot_time),
    FOREIGN KEY (doctor_id) REFERENCES users(id)
);

-- 5. Bookings
CREATE TABLE appointments (
    id               INT AUTO_INCREMENT PRIMARY KEY,
    patient_id       INT NOT NULL,
    doctor_id        INT NOT NULL,
    appt_date        DATE NOT NULL,
    appt_time        TIME NOT NULL,
    status           ENUM('BOOKED','COMPLETED','CANCELLED') NOT NULL DEFAULT 'BOOKED',
    booked_at        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    moved_by_doctor  BOOLEAN NOT NULL DEFAULT FALSE,
    diagnosis        TEXT NULL,
    visit_notes      TEXT NULL,
    FOREIGN KEY (patient_id) REFERENCES users(id),
    FOREIGN KEY (doctor_id)  REFERENCES users(id)
);

-- 6. Bell notifications
CREATE TABLE notifications (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    user_id         INT NOT NULL,
    message         VARCHAR(255) NOT NULL,
    appointment_id  INT NULL,
    is_read         BOOLEAN NOT NULL DEFAULT FALSE,
    created_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id)        REFERENCES users(id),
    FOREIGN KEY (appointment_id) REFERENCES appointments(id)
);

-- 7. One prescription per visit
CREATE TABLE prescriptions (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id  INT NOT NULL UNIQUE,
    mode            ENUM('TABLE','FREE') NOT NULL,
    free_text       TEXT NULL,
    created_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (appointment_id) REFERENCES appointments(id)
);

-- 8. Medicine rows (table-mode prescriptions)
CREATE TABLE prescription_items (
    id               INT AUTO_INCREMENT PRIMARY KEY,
    prescription_id  INT NOT NULL,
    medicine         VARCHAR(100) NOT NULL,
    dose             VARCHAR(50) NOT NULL,
    frequency        VARCHAR(50) NOT NULL,
    days             INT NOT NULL,
    FOREIGN KEY (prescription_id) REFERENCES prescriptions(id)
);

-- 9. Doctor-to-doctor referrals
CREATE TABLE referrals (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id  INT NOT NULL,
    speciality      VARCHAR(100) NOT NULL,
    referred_to_id  INT NULL,
    reason          TEXT NOT NULL,
    created_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (appointment_id) REFERENCES appointments(id),
    FOREIGN KEY (referred_to_id) REFERENCES users(id)
);

-- 10. Uploaded report files (info only, files live in uploads/)
CREATE TABLE medical_reports (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    patient_id      INT NOT NULL,
    uploaded_by     INT NOT NULL,
    appointment_id  INT NULL,
    title           VARCHAR(100) NOT NULL,
    file_path       VARCHAR(255) NOT NULL,
    file_type       ENUM('PDF','JPG','PNG') NOT NULL,
    uploaded_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id)     REFERENCES users(id),
    FOREIGN KEY (uploaded_by)    REFERENCES users(id),
    FOREIGN KEY (appointment_id) REFERENCES appointments(id)
);

-- 11. Railway-style waitlist
CREATE TABLE waitlist (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    patient_id      INT NOT NULL,
    doctor_id       INT NOT NULL,
    pref_date       DATE NULL,
    pref_time       TIME NULL,
    status          ENUM('WAITING','CONFIRMED','EXPIRED','CANCELLED') NOT NULL DEFAULT 'WAITING',
    appointment_id  INT NULL,
    created_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id)     REFERENCES users(id),
    FOREIGN KEY (doctor_id)      REFERENCES users(id),
    FOREIGN KEY (appointment_id) REFERENCES appointments(id)
);

-- 12. One bill per completed visit
CREATE TABLE bills (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id  INT NOT NULL UNIQUE,
    amount          DECIMAL(8,2) NOT NULL,
    status          ENUM('UNPAID','PAID') NOT NULL DEFAULT 'UNPAID',
    payment_method  ENUM('CASH','UPI','CARD') NULL,
    created_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    paid_at         DATETIME NULL,
    FOREIGN KEY (appointment_id) REFERENCES appointments(id)
);