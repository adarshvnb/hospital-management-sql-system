"""Simulated WhatsApp OP (outpatient) booking bot.

Run:  python3 whatsapp_bot.py
No real WhatsApp API key is needed for this simulation.

WHERE THE REAL API CONNECTS:
- Meta Cloud API: replace send_message() with a POST to
  https://graph.facebook.com/v21.0/<WHATSAPP_PHONE_NUMBER_ID>/messages
  using WHATSAPP_ACCESS_TOKEN from .env (see .env.example), and receive
  incoming messages on your HTTPS webhook.
- Twilio: replace send_message() with the Twilio Messages API using
  TWILIO_ACCOUNT_SID / TWILIO_AUTH_TOKEN / TWILIO_WHATSAPP_FROM.
Bookings map to the op_bookings table; messages map to
whatsapp_notifications (see schema.sql).
"""
from dataclasses import dataclass
from datetime import date

DEPARTMENTS = {
    "1": ("Cardiology", ["Dr A. Sharma", "Dr R. Khan"]),
    "2": ("Orthopaedics", ["Dr P. Nair"]),
    "3": ("Paediatrics", ["Dr V. Menon"]),
    "4": ("General Medicine", ["Dr S. Thomas"]),
}
SLOTS = {"1": "09:00", "2": "10:30", "3": "14:00", "4": "16:30"}
MENU = ("Welcome to CityCare Hospital. Reply with a number:\n"
        "1 Book OP appointment\n2 View appointment\n3 Cancel appointment\n"
        "4 Doctor list\n5 Reports")


@dataclass
class Booking:
    token: str
    name: str
    age: int
    department: str
    doctor: str
    day: str
    slot: str
    status: str = "Confirmed"


def send_message(text):
    """Simulation: prints exactly what the patient would receive.
    Replace with Meta Cloud API / Twilio call in production (see header)."""
    print(f"\nHospital: {text}")


def confirmation_message(b):
    return (f"Appointment confirmed. Token: {b.token}\nPatient: {b.name} (age {b.age})\n"
            f"Department: {b.department}\nDoctor: {b.doctor}\nDate: {b.day} at {b.slot}\n"
            "Please arrive 15 minutes early and show this token at reception.")


def reminder_message(b):
    return (f"Reminder: OP token {b.token} on {b.day} at {b.slot} "
            f"with {b.doctor} ({b.department}). Reply 3 to cancel.")


def cancellation_message(b):
    return (f"Your OP appointment {b.token} on {b.day} at {b.slot} "
            "has been cancelled. Reply Hi to book again.")


def ask(prompt, valid=None):
    while True:
        value = input(f"\nHospital: {prompt}\nPatient: ").strip()
        if valid is None and value:
            return value
        if valid is not None and value in valid:
            return value
        send_message("Sorry, I did not understand. Please try again.")


def book_op(counter):
    name = ask("Please enter the patient name:")
    while True:
        age_text = ask("Enter age:")
        if age_text.isdigit() and 0 <= int(age_text) <= 120:
            break
        send_message("Please enter a valid age between 0 and 120.")
    dept_menu = "Choose department:\n" + "\n".join(f"{k} {v[0]}" for k, v in DEPARTMENTS.items())
    department, doctors = DEPARTMENTS[ask(dept_menu, DEPARTMENTS)]
    doctor_menu = "Choose doctor:\n" + "\n".join(f"{i+1} {d}" for i, d in enumerate(doctors))
    doctor = doctors[int(ask(doctor_menu, {str(i+1) for i in range(len(doctors))})) - 1]
    while True:
        day = ask("Enter date (YYYY-MM-DD):")
        try:
            if date.fromisoformat(day) >= date.today():
                break
            send_message("Please choose today or a future date.")
        except ValueError:
            send_message("Please use YYYY-MM-DD, for example 2027-01-05.")
    slot = SLOTS[ask("Choose slot:\n" + "\n".join(f"{k} {v}" for k, v in SLOTS.items()), SLOTS)]
    token = f"OP-{day.replace('-', '')}-{counter:03d}"
    booking = Booking(token, name, int(age_text), department, doctor, day, slot)
    send_message(confirmation_message(booking))
    send_message("[Scheduled reminder]\n" + reminder_message(booking))
    return booking


def doctor_list():
    lines = [f"{dept}: {', '.join(docs)}" for dept, docs in DEPARTMENTS.values()]
    send_message("Our doctors:\n" + "\n".join(lines))


def main():
    print("Simulated WhatsApp chat. Type your replies; Ctrl+C to exit.")
    bookings = []
    counter = 1
    while True:
        choice = ask(MENU, {"1", "2", "3", "4", "5", "hi", "Hi"})
        if choice in ("hi", "Hi"):
            continue
        if choice == "1":
            bookings.append(book_op(counter))
            counter += 1
        elif choice == "2":
            active = [b for b in bookings if b.status != "Cancelled"]
            send_message("\n".join(confirmation_message(b) for b in active) or "No appointments yet. Reply 1 to book.")
        elif choice == "3":
            active = [b for b in bookings if b.status != "Cancelled"]
            if not active:
                send_message("No active appointment to cancel.")
            else:
                active[-1].status = "Cancelled"
                send_message(cancellation_message(active[-1]))
        elif choice == "4":
            doctor_list()
        elif choice == "5":
            send_message("Reports: your latest lab report is ready. "
                         "Visit reception with your token, or ask us to share a secure report link.")


if __name__ == "__main__":
    try:
        main()
    except (KeyboardInterrupt, EOFError):
        print("\nThank you. Stay healthy!")
