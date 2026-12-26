# Hospital Management SQL System

A complete, runnable **MySQL 8** database project for a hospital, with a simulated **WhatsApp OP (outpatient) booking** flow. Generic sample data only — no real patient data.

## Overview
Models departments, doctors, nurses, patients, appointments, medical records, treatments, rooms, admissions, medicines, prescriptions, bills and payments, plus WhatsApp users, chat sessions, OP bookings and notifications. Normalised to 3NF with primary/foreign keys, constraints and indexes.

## Features
- Patient registration, appointments and OP token booking
- Doctor/department schedules and workload analytics
- Admissions, room occupancy and discharge tracking
- Medical records, treatments and prescriptions
- Billing, payments and pending-bill tracking
- Views, a stored procedure and triggers for common operations
- Simulated WhatsApp booking bot (`whatsapp_bot.py`) — no API key needed to try it

## Files
| File | Purpose |
|---|---|
| `schema.sql` | All tables, keys, constraints, indexes |
| `sample_data.sql` | Realistic sample rows for every table |
| `queries.sql` | 18 numbered analytical queries |
| `views_procedures_triggers.sql` | Views, `book_appointment`, triggers |
| `whatsapp_bot.py` | Simulated WhatsApp OP booking chat |
| `.env.example` | Placeholder settings for a real WhatsApp API |

## Tables
`departments`, `doctors`, `patients`, `appointments`, `medical_records`, `treatments`, `rooms`, `admissions`, `nurses`, `medicines`, `prescriptions`, `prescription_items`, `bills`, `payments`, `whatsapp_users`, `chat_sessions`, `op_bookings`, `whatsapp_notifications`.

## ER diagram
```mermaid
erDiagram
 DEPARTMENTS ||--o{ DOCTORS : has
 DEPARTMENTS ||--o{ NURSES : has
 DOCTORS ||--o{ APPOINTMENTS : sees
 PATIENTS ||--o{ APPOINTMENTS : books
 PATIENTS ||--o{ MEDICAL_RECORDS : has
 DOCTORS ||--o{ MEDICAL_RECORDS : writes
 MEDICAL_RECORDS ||--o{ TREATMENTS : includes
 PATIENTS ||--o{ ADMISSIONS : admitted
 ROOMS ||--o{ ADMISSIONS : hosts
 DOCTORS ||--o{ PRESCRIPTIONS : writes
 PATIENTS ||--o{ PRESCRIPTIONS : receives
 PRESCRIPTIONS ||--o{ PRESCRIPTION_ITEMS : contains
 MEDICINES ||--o{ PRESCRIPTION_ITEMS : listed_in
 PATIENTS ||--o{ BILLS : billed
 BILLS ||--o{ PAYMENTS : paid_by
 WHATSAPP_USERS ||--o{ CHAT_SESSIONS : chats
 WHATSAPP_USERS ||--o{ OP_BOOKINGS : books
 DEPARTMENTS ||--o{ OP_BOOKINGS : for
 DOCTORS ||--o{ OP_BOOKINGS : with
 WHATSAPP_USERS ||--o{ WHATSAPP_NOTIFICATIONS : receives
```

## How to run
Requirements: MySQL 8+.
```bash
mysql -u root -p < schema.sql
mysql -u root -p hospital_management < sample_data.sql
mysql -u root -p hospital_management < views_procedures_triggers.sql
mysql -u root -p hospital_management < queries.sql
python3 whatsapp_bot.py
```

## Analytics questions answered (`queries.sql`)
Doctor workload; department revenue; patient visit history; room occupancy; pending bills; most prescribed medicines; monthly admissions trend with `LAG`; average treatment cost by department; busiest appointment days; top patients by spending; doctor ranking with `RANK`; unpaid balance per patient; medicine stock alerts; average length of stay; WhatsApp OP bookings by department/status; notification delivery summary; repeat patients; revenue by payment method.

## SQL concepts demonstrated
3NF normalisation, primary/foreign keys, `CHECK`/`UNIQUE` constraints, joins (inner/left), views, stored procedures, triggers, indexes, aggregates with `GROUP BY`/`HAVING`, subqueries, CTEs, and window functions (`RANK`, `LAG`, running totals).

## WhatsApp OP booking
Patients book an outpatient token from WhatsApp instead of queueing at reception. `whatsapp_bot.py` simulates the full chat locally; the same flow maps onto the WhatsApp Business API.

### Flow
```mermaid
flowchart TD
 A[Patient says Hi on WhatsApp] --> B{Menu: 1 Book OP, 2 View, 3 Cancel, 4 Doctors, 5 Reports}
 B -->|1| C[Collect name and age]
 C --> D[Choose department]
 D --> E[Choose doctor]
 E --> F[Choose date and slot]
 F --> G[Generate token OP-YYYYMMDD-NNN]
 G --> H[Save op_bookings row]
 H --> I[Send confirmation message]
 I --> J[Reminder before visit]
 B -->|3| K[Cancel booking and send cancellation message]
```

### Example chat
```text
Patient: Hi
Hospital: Welcome to CityCare Hospital. Reply with a number:
1 Book OP appointment
2 View appointment
3 Cancel appointment
4 Doctor list
5 Reports
Patient: 1
Hospital: Please enter the patient name:
Patient: Sample Patient
Hospital: Enter age:
Patient: 34
Hospital: Choose department: 1 Cardiology 2 Orthopaedics 3 Paediatrics 4 General Medicine
Patient: 1
Hospital: Choose doctor: 1 Dr A. Sharma 2 Dr R. Khan
Patient: 1
Hospital: Enter date (YYYY-MM-DD):
Patient: 2027-01-05
Hospital: Choose slot: 1 09:00 2 10:30 3 14:00 4 16:30
Patient: 1
Hospital: Appointment confirmed. Token: OP-20270105-001 ...
```

### Connecting the real WhatsApp Business API
1. Create a Meta developer app and add the WhatsApp product (Meta Cloud API), or create a Twilio account with a WhatsApp sender.
2. Copy `.env.example` to `.env` and fill in your own tokens — never commit `.env`.
3. Expose a webhook (HTTPS) that receives incoming messages and passes the text to the bot logic in `whatsapp_bot.py`.
4. Replace the simulated `send_message()` with a POST to `https://graph.facebook.com/v21.0/<PHONE_NUMBER_ID>/messages` (Meta) or the Twilio Messages API, using the placeholders in `.env.example`.
5. Use approved message templates for reminders/notifications outside the 24-hour customer-service window.

### User-friendly features
Numbered menus (no typing commands), step-by-step prompts, input validation with friendly retries, instant token and confirmation, reminders, one-tap cancel/view, doctor list and report-ready alerts.

## Future improvements
Role-based access, audit log, insurance claims, lab tests module, real WhatsApp webhook server, appointment slot capacity checks, multi-language menus, and a web dashboard.
