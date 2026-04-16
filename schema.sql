-- Database Schema + Stored Procedures
CREATE DATABASE IF NOT EXISTS hospital_db;
USE hospital_db;

DROP TABLE IF EXISTS treatments;
DROP TABLE IF EXISTS appointments;
DROP TABLE IF EXISTS patients;
DROP TABLE IF EXISTS doctors;

CREATE TABLE patients(
patient_id INT AUTO_INCREMENT PRIMARY KEY,
name VARCHAR(100) NOT NULL,
age INT NOT NULL,
gender ENUM('Male','Female','Other') NOT NULL,
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE doctors(
doctor_id INT AUTO_INCREMENT PRIMARY KEY,
name VARCHAR(100) NOT NULL,
specialization VARCHAR(100) NOT NULL
);

CREATE TABLE appointments(
appointment_id INT AUTO_INCREMENT PRIMARY KEY,
patient_id INT NOT NULL,
doctor_id INT NOT NULL,
appointment_date DATE NOT NULL,
FOREIGN KEY(patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE,
FOREIGN KEY(doctor_id) REFERENCES doctors(doctor_id) ON DELETE CASCADE
);

CREATE TABLE treatments(
treatment_id INT AUTO_INCREMENT PRIMARY KEY,
patient_id INT NOT NULL,
diagnosis VARCHAR(200) NOT NULL,
cost DECIMAL(10,2) NOT NULL,
treatment_date DATE DEFAULT(CURRENT_DATE),
FOREIGN KEY(patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE
);

-- STORED PROCEDURES
-- most consulted doctors
DROP PROCEDURE IF EXISTS sptopdocs;
DELIMITER //
CREATE PROCEDURE sptopdocs()
BEGIN
SELECT d.doctor_id,d.name,d.specialization,
COUNT(a.appointment_id) AS total_consultations
FROM doctors d
LEFT JOIN appointments a ON d.doctor_id=a.doctor_id
GROUP BY d.doctor_id,d.name,d.specialization
ORDER BY total_consultations DESC;
END //
DELIMITER ;

-- revenue per month
DROP PROCEDURE IF EXISTS sprevenue;
DELIMITER //
CREATE PROCEDURE sprevenue()
BEGIN
SELECT DATE_FORMAT(treatment_date,'%Y-%m') AS month,
SUM(cost) AS total_revenue,
COUNT(*) AS total_treatments
FROM treatments
GROUP BY DATE_FORMAT(treatment_date,'%Y-%m')
ORDER BY month DESC;
END //
DELIMITER ;

-- common diseases
DROP PROCEDURE IF EXISTS spdiseases;
DELIMITER //
CREATE PROCEDURE spdiseases()
BEGIN
SELECT diagnosis,COUNT(*) AS cases
FROM treatments
GROUP BY diagnosis
ORDER BY cases DESC;
END //
DELIMITER ;

-- patient visit frequency
DROP PROCEDURE IF EXISTS spvisitfreq;
DELIMITER //
CREATE PROCEDURE spvisitfreq()
BEGIN
SELECT p.patient_id,p.name,p.age,p.gender,
COUNT(a.appointment_id) AS total_visits,
MAX(a.appointment_date) AS last_visit
FROM patients p
LEFT JOIN appointments a ON p.patient_id=a.patient_id
GROUP BY p.patient_id,p.name,p.age,p.gender
ORDER BY total_visits DESC;
END //
DELIMITER ;

-- doctor performance
DROP PROCEDURE IF EXISTS spdocperf;
DELIMITER //
CREATE PROCEDURE spdocperf()
BEGIN
SELECT d.doctor_id,d.name,d.specialization,
COUNT(DISTINCT a.patient_id) AS unique_patients,
COUNT(a.appointment_id) AS total_appointments,
COALESCE(SUM(t.cost),0) AS revenue_generated
FROM doctors d
LEFT JOIN appointments a ON d.doctor_id=a.doctor_id
LEFT JOIN treatments t ON a.patient_id=t.patient_id
GROUP BY d.doctor_id,d.name,d.specialization
ORDER BY total_appointments DESC;
END //
DELIMITER ;

-- add patient
DROP PROCEDURE IF EXISTS spaddpat;
DELIMITER //
CREATE PROCEDURE spaddpat(IN pname VARCHAR(100),IN page INT,IN pgender VARCHAR(10))
BEGIN
INSERT INTO patients(name,age,gender) VALUES(pname,page,pgender);
SELECT LAST_INSERT_ID() AS patient_id;
END //
DELIMITER ;

-- add doctor
DROP PROCEDURE IF EXISTS spadddoc;
DELIMITER //
CREATE PROCEDURE spadddoc(IN pname VARCHAR(100),IN pspec VARCHAR(100))
BEGIN
INSERT INTO doctors(name,specialization) VALUES(pname,pspec);
SELECT LAST_INSERT_ID() AS doctor_id;
END //
DELIMITER ;

-- add appointment
DROP PROCEDURE IF EXISTS spaddappt;
DELIMITER //
CREATE PROCEDURE spaddappt(IN ppid INT,IN pdid INT,IN pdate DATE)
BEGIN
INSERT INTO appointments(patient_id,doctor_id,appointment_date) VALUES(ppid,pdid,pdate);
SELECT LAST_INSERT_ID() AS appointment_id;
END //
DELIMITER ;

-- add treatment
DROP PROCEDURE IF EXISTS spaddtreat;
DELIMITER //
CREATE PROCEDURE spaddtreat(IN ppid INT,IN pdiag VARCHAR(200),IN pcost DECIMAL(10,2),IN pdate DATE)
BEGIN
INSERT INTO treatments(patient_id,diagnosis,cost,treatment_date) VALUES(ppid,pdiag,pcost,pdate);
SELECT LAST_INSERT_ID() AS treatment_id;
END //
DELIMITER ;

-- get all patients
DROP PROCEDURE IF EXISTS spgetpat;
DELIMITER //
CREATE PROCEDURE spgetpat()
BEGIN
SELECT * FROM patients ORDER BY patient_id;
END //
DELIMITER ;

-- get all doctors
DROP PROCEDURE IF EXISTS spgetdoc;
DELIMITER //
CREATE PROCEDURE spgetdoc()
BEGIN
SELECT * FROM doctors ORDER BY doctor_id;
END //
DELIMITER ;

-- get all appointments
DROP PROCEDURE IF EXISTS spgetappt;
DELIMITER //
CREATE PROCEDURE spgetappt()
BEGIN
SELECT a.appointment_id,a.appointment_date,
p.patient_id,p.name AS patient_name,
d.doctor_id,d.name AS doctor_name,d.specialization
FROM appointments a
JOIN patients p ON a.patient_id=p.patient_id
JOIN doctors d ON a.doctor_id=d.doctor_id
ORDER BY a.appointment_date DESC;
END //
DELIMITER ;

-- get all treatments
DROP PROCEDURE IF EXISTS spgettreat;
DELIMITER //
CREATE PROCEDURE spgettreat()
BEGIN
SELECT t.treatment_id,t.diagnosis,t.cost,t.treatment_date,
p.patient_id,p.name AS patient_name
FROM treatments t
JOIN patients p ON t.patient_id=p.patient_id
ORDER BY t.treatment_date DESC;
END //
DELIMITER ;