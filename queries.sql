-- Analytical queries. Run after schema.sql and sample_data.sql.
USE hospital_management;

-- 1. Doctor workload: appointments per doctor
SELECT d.doctor_id, CONCAT(d.first_name,' ',d.last_name) doctor, dep.name department, COUNT(a.appointment_id) appointments FROM doctors d JOIN departments dep ON dep.department_id=d.department_id LEFT JOIN appointments a ON a.doctor_id=d.doctor_id GROUP BY d.doctor_id,doctor,dep.name ORDER BY appointments DESC;

-- 2. Department revenue from completed appointments and treatments
SELECT dep.name department, SUM(t.cost) treatment_revenue FROM departments dep JOIN doctors d ON d.department_id=dep.department_id JOIN medical_records mr ON mr.doctor_id=d.doctor_id JOIN treatments t ON t.record_id=mr.record_id GROUP BY dep.name ORDER BY treatment_revenue DESC;

-- 3. Patient visit history (example patient 1)
SELECT p.first_name,p.last_name,a.appointment_date,a.appointment_time,CONCAT(d.first_name,' ',d.last_name) doctor,a.status,a.reason FROM appointments a JOIN patients p ON p.patient_id=a.patient_id JOIN doctors d ON d.doctor_id=a.doctor_id WHERE p.patient_id=1 ORDER BY a.appointment_date,a.appointment_time;

-- 4. Room occupancy summary
SELECT room_type,status,COUNT(*) rooms FROM rooms GROUP BY room_type,status ORDER BY room_type,status;

-- 5. Pending bills with balance
SELECT b.bill_id,CONCAT(p.first_name,' ',p.last_name) patient,b.total_amount,COALESCE(SUM(pay.amount),0) paid,b.total_amount-COALESCE(SUM(pay.amount),0) balance,b.status FROM bills b JOIN patients p ON p.patient_id=b.patient_id LEFT JOIN payments pay ON pay.bill_id=b.bill_id WHERE b.status<>'Paid' GROUP BY b.bill_id,patient,b.total_amount,b.status HAVING balance>0 ORDER BY balance DESC;

-- 6. Most prescribed medicines
SELECT m.name,SUM(pi.quantity) total_quantity,COUNT(*) prescriptions FROM prescription_items pi JOIN medicines m ON m.medicine_id=pi.medicine_id GROUP BY m.name ORDER BY total_quantity DESC;

-- 7. Monthly admissions trend with LAG
WITH monthly AS (SELECT DATE_FORMAT(admitted_on,'%Y-%m') month,COUNT(*) admissions FROM admissions GROUP BY month)
SELECT month,admissions,LAG(admissions) OVER(ORDER BY month) previous_month,admissions-LAG(admissions) OVER(ORDER BY month) change_from_previous FROM monthly ORDER BY month;

-- 8. Average treatment cost by department
SELECT dep.name department,ROUND(AVG(t.cost),2) avg_treatment_cost,COUNT(*) treatments FROM treatments t JOIN medical_records mr ON mr.record_id=t.record_id JOIN doctors d ON d.doctor_id=mr.doctor_id JOIN departments dep ON dep.department_id=d.department_id GROUP BY dep.name ORDER BY avg_treatment_cost DESC;

-- 9. Busiest appointment days
SELECT DAYNAME(appointment_date) day_of_week,COUNT(*) appointments FROM appointments GROUP BY day_of_week ORDER BY appointments DESC;

-- 10. Top patients by total billed amount
SELECT CONCAT(p.first_name,' ',p.last_name) patient,SUM(b.total_amount) total_billed FROM bills b JOIN patients p ON p.patient_id=b.patient_id GROUP BY patient ORDER BY total_billed DESC LIMIT 5;

-- 11. Doctor ranking by completed appointments (window function)
SELECT CONCAT(d.first_name,' ',d.last_name) doctor,COUNT(a.appointment_id) completed,RANK() OVER(ORDER BY COUNT(a.appointment_id) DESC) rank_no FROM doctors d LEFT JOIN appointments a ON a.doctor_id=d.doctor_id AND a.status='Completed' GROUP BY doctor ORDER BY completed DESC;

-- 12. Patients whose bills exceed the average bill (subquery)
SELECT DISTINCT CONCAT(p.first_name,' ',p.last_name) patient,b.total_amount FROM bills b JOIN patients p ON p.patient_id=b.patient_id WHERE b.total_amount>(SELECT AVG(total_amount) FROM bills) ORDER BY b.total_amount DESC;

-- 13. Medicine stock alerts
SELECT name,stock_quantity,expiry_date FROM medicines WHERE stock_quantity<50 ORDER BY stock_quantity;

-- 14. Average length of stay in days
SELECT ROUND(AVG(DATEDIFF(discharged_on,admitted_on)),2) avg_stay_days FROM admissions WHERE discharged_on IS NOT NULL;

-- 15. WhatsApp OP bookings by department and status
SELECT dep.name department,ob.status,COUNT(*) bookings FROM op_bookings ob JOIN departments dep ON dep.department_id=ob.department_id GROUP BY dep.name,ob.status ORDER BY dep.name,ob.status;

-- 16. WhatsApp notification summary by type and status
SELECT type,status,COUNT(*) notifications FROM whatsapp_notifications GROUP BY type,status ORDER BY type,status;

-- 17. Repeat patients (more than one appointment)
SELECT CONCAT(p.first_name,' ',p.last_name) patient,COUNT(*) visits FROM appointments a JOIN patients p ON p.patient_id=a.patient_id GROUP BY patient HAVING visits>1 ORDER BY visits DESC;

-- 18. Revenue collected by payment method, with running total
SELECT method,SUM(amount) collected,SUM(SUM(amount)) OVER(ORDER BY SUM(amount) DESC) running_total FROM payments GROUP BY method ORDER BY collected DESC;
