-- Views, stored procedure and triggers (MySQL 8)
USE hospital_management;

CREATE OR REPLACE VIEW doctor_schedule AS
SELECT a.appointment_date,a.appointment_time,CONCAT(d.first_name,' ',d.last_name) doctor,dep.name department,CONCAT(p.first_name,' ',p.last_name) patient,a.status FROM appointments a JOIN doctors d ON d.doctor_id=a.doctor_id JOIN departments dep ON dep.department_id=d.department_id JOIN patients p ON p.patient_id=a.patient_id;

CREATE OR REPLACE VIEW pending_bills AS
SELECT b.bill_id,CONCAT(p.first_name,' ',p.last_name) patient,b.bill_date,b.total_amount,COALESCE(SUM(pay.amount),0) paid_amount,b.total_amount-COALESCE(SUM(pay.amount),0) balance,b.status FROM bills b JOIN patients p ON p.patient_id=b.patient_id LEFT JOIN payments pay ON pay.bill_id=b.bill_id WHERE b.status IN ('Pending','Partially Paid') GROUP BY b.bill_id,patient,b.bill_date,b.total_amount,b.status;

CREATE OR REPLACE VIEW room_occupancy AS
SELECT r.room_number,r.room_type,r.daily_rate,r.status,CONCAT(p.first_name,' ',p.last_name) patient,a.admitted_on FROM rooms r LEFT JOIN admissions a ON a.room_id=r.room_id AND a.discharged_on IS NULL LEFT JOIN patients p ON p.patient_id=a.patient_id;

CREATE OR REPLACE VIEW whatsapp_op_bookings AS
SELECT ob.token_number,ob.patient_name,ob.age,dep.name department,CONCAT(d.first_name,' ',d.last_name) doctor,ob.booking_date,ob.slot_time,ob.status,wu.phone FROM op_bookings ob JOIN departments dep ON dep.department_id=ob.department_id JOIN doctors d ON d.doctor_id=ob.doctor_id JOIN whatsapp_users wu ON wu.whatsapp_user_id=ob.whatsapp_user_id;

DROP PROCEDURE IF EXISTS book_appointment;
DELIMITER //
CREATE PROCEDURE book_appointment(IN p_patient_id INT,IN p_doctor_id INT,IN p_date DATE,IN p_time TIME,IN p_reason VARCHAR(255))
BEGIN
 IF EXISTS(SELECT 1 FROM appointments WHERE doctor_id=p_doctor_id AND appointment_date=p_date AND appointment_time=p_time AND status='Scheduled') THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Doctor already has an appointment at that time';
 END IF;
 INSERT INTO appointments(patient_id,doctor_id,appointment_date,appointment_time,status,reason) VALUES(p_patient_id,p_doctor_id,p_date,p_time,'Scheduled',p_reason);
 SELECT LAST_INSERT_ID() appointment_id,'Booked' status;
END//
DELIMITER ;
-- Example: CALL book_appointment(1,1,'2025-07-01','09:00','Follow-up');

DROP TRIGGER IF EXISTS trg_room_occupied_on_admission;
DROP TRIGGER IF EXISTS trg_room_available_on_discharge;
DROP TRIGGER IF EXISTS trg_bill_total_insert;
DROP TRIGGER IF EXISTS trg_bill_total_update;
DELIMITER //
CREATE TRIGGER trg_room_occupied_on_admission AFTER INSERT ON admissions FOR EACH ROW
BEGIN
 IF NEW.discharged_on IS NULL THEN UPDATE rooms SET status='Occupied' WHERE room_id=NEW.room_id; END IF;
END//
CREATE TRIGGER trg_room_available_on_discharge AFTER UPDATE ON admissions FOR EACH ROW
BEGIN
 IF OLD.discharged_on IS NULL AND NEW.discharged_on IS NOT NULL THEN UPDATE rooms SET status='Available' WHERE room_id=NEW.room_id; END IF;
END//
CREATE TRIGGER trg_bill_total_insert BEFORE INSERT ON bills FOR EACH ROW
BEGIN
 SET NEW.total_amount=NEW.consultation_amount+NEW.treatment_amount+NEW.medicine_amount+NEW.room_amount;
END//
CREATE TRIGGER trg_bill_total_update BEFORE UPDATE ON bills FOR EACH ROW
BEGIN
 SET NEW.total_amount=NEW.consultation_amount+NEW.treatment_amount+NEW.medicine_amount+NEW.room_amount;
END//
DELIMITER ;
