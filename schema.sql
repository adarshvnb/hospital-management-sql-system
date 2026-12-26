-- Hospital Management System schema (MySQL 8)
CREATE DATABASE IF NOT EXISTS hospital_management;
USE hospital_management;
SET FOREIGN_KEY_CHECKS=0;
DROP TABLE IF EXISTS whatsapp_notifications,op_bookings,chat_sessions,whatsapp_users,payments,bills,prescription_items,prescriptions,medicines,admissions,rooms,treatments,medical_records,appointments,nurses,patients,doctors,departments;
SET FOREIGN_KEY_CHECKS=1;

CREATE TABLE departments(
 department_id INT AUTO_INCREMENT PRIMARY KEY,
 name VARCHAR(80) NOT NULL UNIQUE,
 location VARCHAR(80), phone VARCHAR(20));

CREATE TABLE doctors(
 doctor_id INT AUTO_INCREMENT PRIMARY KEY,
 department_id INT NOT NULL,
 first_name VARCHAR(50) NOT NULL, last_name VARCHAR(50) NOT NULL,
 specialisation VARCHAR(80) NOT NULL,
 email VARCHAR(120) UNIQUE, phone VARCHAR(20),
 consultation_fee DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK(consultation_fee>=0),
 hired_on DATE,
 FOREIGN KEY(department_id) REFERENCES departments(department_id),
 INDEX idx_doctors_dept(department_id));

CREATE TABLE nurses(
 nurse_id INT AUTO_INCREMENT PRIMARY KEY,
 department_id INT NOT NULL,
 first_name VARCHAR(50) NOT NULL, last_name VARCHAR(50) NOT NULL,
 shift ENUM('Morning','Evening','Night') NOT NULL DEFAULT 'Morning',
 phone VARCHAR(20),
 FOREIGN KEY(department_id) REFERENCES departments(department_id),
 INDEX idx_nurses_dept(department_id));

CREATE TABLE patients(
 patient_id INT AUTO_INCREMENT PRIMARY KEY,
 first_name VARCHAR(50) NOT NULL, last_name VARCHAR(50) NOT NULL,
 date_of_birth DATE NOT NULL, gender ENUM('Female','Male','Other') NOT NULL,
 blood_group VARCHAR(5), phone VARCHAR(20) UNIQUE, email VARCHAR(120) UNIQUE,
 address VARCHAR(255), registered_on DATE NOT NULL DEFAULT (CURRENT_DATE),
 INDEX idx_patients_name(last_name,first_name));

CREATE TABLE appointments(
 appointment_id INT AUTO_INCREMENT PRIMARY KEY,
 patient_id INT NOT NULL, doctor_id INT NOT NULL,
 appointment_date DATE NOT NULL, appointment_time TIME NOT NULL,
 status ENUM('Scheduled','Completed','Cancelled','No-show') NOT NULL DEFAULT 'Scheduled',
 reason VARCHAR(255),
 UNIQUE KEY uq_doctor_slot(doctor_id,appointment_date,appointment_time),
 FOREIGN KEY(patient_id) REFERENCES patients(patient_id),
 FOREIGN KEY(doctor_id) REFERENCES doctors(doctor_id),
 INDEX idx_appt_date(appointment_date), INDEX idx_appt_patient(patient_id));

CREATE TABLE medical_records(
 record_id INT AUTO_INCREMENT PRIMARY KEY,
 patient_id INT NOT NULL, doctor_id INT NOT NULL,
 visit_date DATE NOT NULL, diagnosis VARCHAR(255) NOT NULL,
 symptoms TEXT, notes TEXT,
 FOREIGN KEY(patient_id) REFERENCES patients(patient_id),
 FOREIGN KEY(doctor_id) REFERENCES doctors(doctor_id),
 INDEX idx_records_patient(patient_id,visit_date));

CREATE TABLE treatments(
 treatment_id INT AUTO_INCREMENT PRIMARY KEY,
 record_id INT NOT NULL, name VARCHAR(120) NOT NULL,
 description TEXT, cost DECIMAL(10,2) NOT NULL CHECK(cost>=0),
 treatment_date DATE NOT NULL,
 FOREIGN KEY(record_id) REFERENCES medical_records(record_id),
 INDEX idx_treatments_record(record_id));

CREATE TABLE rooms(
 room_id INT AUTO_INCREMENT PRIMARY KEY,
 room_number VARCHAR(10) NOT NULL UNIQUE,
 room_type ENUM('General','Semi-Private','Private','ICU') NOT NULL,
 daily_rate DECIMAL(10,2) NOT NULL CHECK(daily_rate>=0),
 status ENUM('Available','Occupied','Maintenance') NOT NULL DEFAULT 'Available');

CREATE TABLE admissions(
 admission_id INT AUTO_INCREMENT PRIMARY KEY,
 patient_id INT NOT NULL, room_id INT NOT NULL, doctor_id INT NOT NULL,
 admitted_on DATETIME NOT NULL, discharged_on DATETIME NULL,
 reason VARCHAR(255),
 CHECK(discharged_on IS NULL OR discharged_on>=admitted_on),
 FOREIGN KEY(patient_id) REFERENCES patients(patient_id),
 FOREIGN KEY(room_id) REFERENCES rooms(room_id),
 FOREIGN KEY(doctor_id) REFERENCES doctors(doctor_id),
 INDEX idx_admissions_patient(patient_id), INDEX idx_admissions_dates(admitted_on));

CREATE TABLE medicines(
 medicine_id INT AUTO_INCREMENT PRIMARY KEY,
 name VARCHAR(100) NOT NULL UNIQUE, manufacturer VARCHAR(100),
 unit_price DECIMAL(10,2) NOT NULL CHECK(unit_price>=0),
 stock_quantity INT NOT NULL DEFAULT 0 CHECK(stock_quantity>=0),
 expiry_date DATE);

CREATE TABLE prescriptions(
 prescription_id INT AUTO_INCREMENT PRIMARY KEY,
 patient_id INT NOT NULL, doctor_id INT NOT NULL,
 prescribed_on DATE NOT NULL DEFAULT (CURRENT_DATE), notes TEXT,
 FOREIGN KEY(patient_id) REFERENCES patients(patient_id),
 FOREIGN KEY(doctor_id) REFERENCES doctors(doctor_id),
 INDEX idx_rx_patient(patient_id));

CREATE TABLE prescription_items(
 prescription_id INT NOT NULL, medicine_id INT NOT NULL,
 dosage VARCHAR(80) NOT NULL, duration_days INT NOT NULL CHECK(duration_days>0),
 quantity INT NOT NULL CHECK(quantity>0),
 PRIMARY KEY(prescription_id,medicine_id),
 FOREIGN KEY(prescription_id) REFERENCES prescriptions(prescription_id) ON DELETE CASCADE,
 FOREIGN KEY(medicine_id) REFERENCES medicines(medicine_id));

CREATE TABLE bills(
 bill_id INT AUTO_INCREMENT PRIMARY KEY,
 patient_id INT NOT NULL, bill_date DATE NOT NULL DEFAULT (CURRENT_DATE),
 consultation_amount DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK(consultation_amount>=0),
 treatment_amount DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK(treatment_amount>=0),
 medicine_amount DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK(medicine_amount>=0),
 room_amount DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK(room_amount>=0),
 total_amount DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK(total_amount>=0),
 status ENUM('Pending','Partially Paid','Paid','Cancelled') NOT NULL DEFAULT 'Pending',
 FOREIGN KEY(patient_id) REFERENCES patients(patient_id),
 INDEX idx_bills_patient(patient_id), INDEX idx_bills_status(status));

CREATE TABLE payments(
 payment_id INT AUTO_INCREMENT PRIMARY KEY,
 bill_id INT NOT NULL, paid_on DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 amount DECIMAL(10,2) NOT NULL CHECK(amount>0),
 method ENUM('Cash','Card','UPI','Insurance','Bank Transfer') NOT NULL,
 reference VARCHAR(80),
 FOREIGN KEY(bill_id) REFERENCES bills(bill_id),
 INDEX idx_payments_bill(bill_id));

-- WhatsApp OP booking
CREATE TABLE whatsapp_users(
 whatsapp_user_id INT AUTO_INCREMENT PRIMARY KEY,
 phone VARCHAR(20) NOT NULL UNIQUE,
 display_name VARCHAR(100), patient_id INT NULL,
 opted_in BOOLEAN NOT NULL DEFAULT TRUE,
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(patient_id) REFERENCES patients(patient_id));

CREATE TABLE chat_sessions(
 session_id INT AUTO_INCREMENT PRIMARY KEY,
 whatsapp_user_id INT NOT NULL,
 current_step VARCHAR(50) NOT NULL DEFAULT 'menu',
 context JSON NULL,
 started_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 last_message_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 status ENUM('Active','Completed','Expired') NOT NULL DEFAULT 'Active',
 FOREIGN KEY(whatsapp_user_id) REFERENCES whatsapp_users(whatsapp_user_id),
 INDEX idx_sessions_user(whatsapp_user_id,status));

CREATE TABLE op_bookings(
 op_booking_id INT AUTO_INCREMENT PRIMARY KEY,
 token_number VARCHAR(30) NOT NULL UNIQUE,
 whatsapp_user_id INT NOT NULL, patient_id INT NULL,
 patient_name VARCHAR(100) NOT NULL,
 age INT NOT NULL CHECK(age BETWEEN 0 AND 120),
 department_id INT NOT NULL, doctor_id INT NOT NULL,
 booking_date DATE NOT NULL, slot_time TIME NOT NULL,
 status ENUM('Booked','Confirmed','Cancelled','Completed','No-show') NOT NULL DEFAULT 'Booked',
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 UNIQUE KEY uq_op_doctor_slot(doctor_id,booking_date,slot_time),
 FOREIGN KEY(whatsapp_user_id) REFERENCES whatsapp_users(whatsapp_user_id),
 FOREIGN KEY(patient_id) REFERENCES patients(patient_id),
 FOREIGN KEY(department_id) REFERENCES departments(department_id),
 FOREIGN KEY(doctor_id) REFERENCES doctors(doctor_id),
 INDEX idx_op_date(booking_date,status));

CREATE TABLE whatsapp_notifications(
 notification_id INT AUTO_INCREMENT PRIMARY KEY,
 whatsapp_user_id INT NOT NULL, op_booking_id INT NULL,
 type ENUM('appointment_confirmation','appointment_reminder','report_ready','bill_summary','cancellation') NOT NULL,
 message_text TEXT NOT NULL,
 status ENUM('Queued','Sent','Delivered','Read','Failed') NOT NULL DEFAULT 'Queued',
 scheduled_at DATETIME NULL, sent_at DATETIME NULL,
 FOREIGN KEY(whatsapp_user_id) REFERENCES whatsapp_users(whatsapp_user_id),
 FOREIGN KEY(op_booking_id) REFERENCES op_bookings(op_booking_id),
 INDEX idx_notifications_status(status,scheduled_at));
