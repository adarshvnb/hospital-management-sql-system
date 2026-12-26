-- Generic sample data only. Run after schema.sql.
USE hospital_management;
INSERT INTO departments(name,location,phone) VALUES
('Cardiology','Block A, Floor 2','+91-00000-10001'),('Orthopaedics','Block B, Floor 1','+91-00000-10002'),('Paediatrics','Block A, Floor 1','+91-00000-10003'),('General Medicine','Block C, Floor 1','+91-00000-10004'),('Neurology','Block B, Floor 3','+91-00000-10005');
INSERT INTO doctors(department_id,first_name,last_name,specialisation,email,phone,consultation_fee,hired_on) VALUES
(1,'Ananya','Sharma','Interventional Cardiology','a.sharma@example.com','+91-00000-20001',800,'2019-04-01'),(1,'Rahul','Khan','Cardiology','r.khan@example.com','+91-00000-20002',700,'2020-06-15'),(2,'Priya','Nair','Orthopaedic Surgery','p.nair@example.com','+91-00000-20003',750,'2018-01-10'),(3,'Vikram','Menon','Paediatrics','v.menon@example.com','+91-00000-20004',500,'2021-03-01'),(4,'Sara','Thomas','Internal Medicine','s.thomas@example.com','+91-00000-20005',450,'2017-09-01'),(5,'Arjun','Das','Neurology','a.das@example.com','+91-00000-20006',900,'2016-11-20');
INSERT INTO nurses(department_id,first_name,last_name,shift,phone) VALUES
(1,'Meera','Jose','Morning','+91-00000-30001'),(2,'Kavya','Rao','Evening','+91-00000-30002'),(3,'Divya','Pillai','Night','+91-00000-30003'),(4,'Neha','Gupta','Morning','+91-00000-30004');
INSERT INTO patients(first_name,last_name,date_of_birth,gender,blood_group,phone,email,address,registered_on) VALUES
('Aarav','Patel','1990-05-12','Male','B+','+91-00000-40001','aarav@example.com','Sample Street 1','2025-01-05'),('Isha','Reddy','1995-08-23','Female','O+','+91-00000-40002','isha@example.com','Sample Street 2','2025-01-12'),('Rohan','Singh','1982-02-17','Male','A+','+91-00000-40003','rohan@example.com','Sample Street 3','2025-02-03'),('Anika','Iyer','2016-11-30','Female','AB+','+91-00000-40004','anika@example.com','Sample Street 4','2025-02-18'),('Kabir','Malhotra','1975-07-09','Male','O-','+91-00000-40005','kabir@example.com','Sample Street 5','2025-03-02'),('Zoya','Ahmed','2000-04-14','Female','B-','+91-00000-40006','zoya@example.com','Sample Street 6','2025-03-20');
INSERT INTO appointments(patient_id,doctor_id,appointment_date,appointment_time,status,reason) VALUES
(1,1,'2025-04-01','09:00','Completed','Chest pain review'),(2,5,'2025-04-01','10:30','Completed','Fever'),(3,3,'2025-04-02','11:00','Completed','Knee pain'),(4,4,'2025-04-03','09:30','Completed','Routine check-up'),(5,2,'2025-05-06','14:00','Completed','BP review'),(6,6,'2025-05-07','16:30','Scheduled','Migraine review'),(1,1,'2025-06-10','09:00','Scheduled','Follow-up'),(2,5,'2025-06-11','10:30','Cancelled','Fever follow-up');
INSERT INTO medical_records(patient_id,doctor_id,visit_date,diagnosis,symptoms,notes) VALUES
(1,1,'2025-04-01','Hypertension','Headache','Start medication'),(2,5,'2025-04-01','Viral fever','Fever, fatigue','Rest and fluids'),(3,3,'2025-04-02','Knee osteoarthritis','Knee pain','Physiotherapy'),(4,4,'2025-04-03','Healthy child check','None','Vaccinations up to date'),(5,2,'2025-05-06','Hypertension','Dizziness','Adjust dosage');
INSERT INTO treatments(record_id,name,description,cost,treatment_date) VALUES
(1,'ECG and consultation','ECG with review',1200,'2025-04-01'),(2,'Blood tests','CBC and CRP',900,'2025-04-01'),(3,'Physiotherapy session','Knee strengthening',600,'2025-04-02'),(4,'General check-up','Growth assessment',500,'2025-04-03'),(5,'Echocardiogram','Heart imaging',2500,'2025-05-06');
INSERT INTO rooms(room_number,room_type,daily_rate,status) VALUES
('101','General',1000,'Available'),('102','General',1000,'Occupied'),('201','Semi-Private',2000,'Occupied'),('301','Private',4000,'Available'),('401','ICU',8000,'Available');
INSERT INTO admissions(patient_id,room_id,doctor_id,admitted_on,discharged_on,reason) VALUES
(3,2,3,'2025-03-10 10:00','2025-03-13 11:00','Knee procedure'),(5,3,2,'2025-04-15 09:00','2025-04-18 10:00','Cardiac observation'),(1,2,1,'2025-05-20 08:30',NULL,'BP monitoring'),(6,3,6,'2025-06-01 12:00',NULL,'Neurology observation');
INSERT INTO medicines(name,manufacturer,unit_price,stock_quantity,expiry_date) VALUES
('Paracetamol 500mg','Sample Pharma',2.50,500,'2027-12-31'),('Amlodipine 5mg','Sample Pharma',4.00,300,'2027-06-30'),('Ibuprofen 400mg','Sample Labs',3.50,40,'2026-09-30'),('Cetirizine 10mg','Sample Labs',2.00,200,'2027-03-31'),('Metformin 500mg','Sample Pharma',3.00,15,'2026-12-31');
INSERT INTO prescriptions(patient_id,doctor_id,prescribed_on,notes) VALUES
(1,1,'2025-04-01','Review in one month'),(2,5,'2025-04-01','Take after food'),(3,3,'2025-04-02','With physiotherapy'),(5,2,'2025-05-06','Morning dose');
INSERT INTO prescription_items VALUES
(1,2,'1 tablet daily',30,30),(2,1,'1 tablet every 8 hours',3,9),(2,4,'1 tablet at night',5,5),(3,3,'1 tablet twice daily',7,14),(4,2,'1 tablet daily',30,30);
INSERT INTO bills(patient_id,bill_date,consultation_amount,treatment_amount,medicine_amount,room_amount,total_amount,status) VALUES
(1,'2025-04-01',800,1200,120,0,2120,'Paid'),(2,'2025-04-01',450,900,28,0,1378,'Paid'),(3,'2025-04-02',750,600,49,3000,4399,'Partially Paid'),(5,'2025-05-06',700,2500,120,6000,9320,'Pending'),(4,'2025-04-03',500,500,0,0,1000,'Pending');
INSERT INTO payments(bill_id,paid_on,amount,method,reference) VALUES
(1,'2025-04-01 12:00',2120,'UPI','SAMPLE-TXN-001'),(2,'2025-04-01 13:00',1378,'Card','SAMPLE-TXN-002'),(3,'2025-04-05 10:00',2000,'Cash','SAMPLE-TXN-003');
INSERT INTO whatsapp_users(phone,display_name,patient_id) VALUES
('+91-00000-40001','Aarav Patel',1),('+91-00000-40002','Isha Reddy',2),('+91-00000-40006','Zoya Ahmed',6);
INSERT INTO chat_sessions(whatsapp_user_id,current_step,context,status) VALUES
(1,'menu',JSON_OBJECT('last_action','booking'),'Completed'),(3,'choose_slot',JSON_OBJECT('department','Neurology'),'Active');
INSERT INTO op_bookings(token_number,whatsapp_user_id,patient_id,patient_name,age,department_id,doctor_id,booking_date,slot_time,status) VALUES
('OP-20250610-001',1,1,'Aarav Patel',35,1,1,'2025-06-10','09:00','Confirmed'),('OP-20250611-001',2,2,'Isha Reddy',29,4,5,'2025-06-11','10:30','Booked'),('OP-20250612-001',3,6,'Zoya Ahmed',25,5,6,'2025-06-12','16:30','Cancelled');
INSERT INTO whatsapp_notifications(whatsapp_user_id,op_booking_id,type,message_text,status,sent_at) VALUES
(1,1,'appointment_confirmation','Appointment confirmed. Token: OP-20250610-001. Cardiology, Dr Ananya Sharma, 2025-06-10 at 09:00. Please arrive 15 minutes early.','Delivered','2025-06-01 10:00'),
(1,1,'appointment_reminder','Reminder: OP token OP-20250610-001 tomorrow at 09:00 with Dr Ananya Sharma.','Queued',NULL),
(2,2,'report_ready','Your lab report is ready. Reply 5 in the menu to view report options.','Sent','2025-06-02 09:00'),
(2,NULL,'bill_summary','Bill summary: total 1378.00, paid 1378.00, balance 0.00. Thank you.','Delivered','2025-04-01 13:05'),
(3,3,'cancellation','Your OP appointment OP-20250612-001 has been cancelled. Reply Hi to book again.','Delivered','2025-06-03 11:00');
