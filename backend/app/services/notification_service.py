import json
import os
import smtplib
from datetime import datetime, timedelta
from email.message import EmailMessage
from urllib import request as urllib_request
from urllib.error import URLError

from app.models.notification import Notification
from app.models.rendez_vous import RendezVous, StatutRDV
from app.models.user import User


STATUS_LABELS = {
    "EN_ATTENTE": "en_attente",
    "EN_COURS": "en_cours",
    "ACCEPTEE": "valide",
    "REFUSEE": "rejete",
    "PRETE": "pret",
    "TERMINEE": "termine",
}


def notification_to_dict(item: Notification) -> dict:
    return {
        "id": item.id,
        "user_id": item.user_id,
        "request_id": item.request_id,
        "appointment_id": item.appointment_id,
        "titre": item.titre or item.type or "Notification",
        "title": item.titre or item.type or "Notification",
        "message": item.message,
        "type": item.type or "general",
        "canal": item.canal,
        "channel": item.canal,
        "lu": item.lu,
        "is_read": item.lu,
        "sms_sent": item.sms_sent,
        "email_sent": item.email_sent,
        "push_sent": item.push_sent,
        "delivery_status": item.delivery_status,
        "date_creation": item.date_envoi.isoformat() if item.date_envoi else None,
        "created_at": item.date_envoi.isoformat() if item.date_envoi else None,
    }


def create_notification(
    db,
    user_id: int,
    title: str,
    message: str,
    type_: str = "general",
    channels: list[str] | None = None,
    request_id: int | None = None,
    appointment_id: int | None = None,
    scheduled_for: datetime | None = None,
) -> Notification:
    channels = channels or ["in_app"]
    user = db.query(User).filter(User.id == user_id).first()
    notification = Notification(
        user_id=user_id,
        request_id=request_id,
        appointment_id=appointment_id,
        titre=title,
        message=message,
        type=type_,
        canal=",".join(channels),
        lu=False,
        scheduled_for=scheduled_for,
        delivery_status="scheduled" if scheduled_for else "created",
    )
    db.add(notification)
    db.flush()

    if scheduled_for is None:
        _deliver_now(notification, user, channels)
    return notification


def deliver_due_reminders(db, now: datetime | None = None) -> list[Notification]:
    now = now or datetime.now()
    due = (
        db.query(Notification)
        .filter(Notification.scheduled_for.isnot(None))
        .filter(Notification.scheduled_for <= now)
        .filter(Notification.delivery_status == "scheduled")
        .all()
    )
    for item in due:
        user = db.query(User).filter(User.id == item.user_id).first()
        channels = [part.strip() for part in (item.canal or "in_app").split(",") if part.strip()]
        _deliver_now(item, user, channels)
    db.commit()
    return due


def create_appointment_reminders(db, hours_before: int = 24) -> list[Notification]:
    now = datetime.now()
    until = now + timedelta(hours=hours_before)
    appointments = (
        db.query(RendezVous)
        .filter(RendezVous.statut == StatutRDV.PLANIFIE)
        .all()
    )
    created = []
    for appointment in appointments:
        appointment_dt = datetime.combine(appointment.date, appointment.heure)
        if not (now <= appointment_dt <= until):
            continue
        exists = (
            db.query(Notification)
            .filter(Notification.appointment_id == appointment.id)
            .filter(Notification.type == "appointment_reminder")
            .first()
        )
        if exists:
            continue
        created.append(
            create_notification(
                db,
                appointment.citoyen_id,
                "Rappel de rendez-vous",
                f"Votre rendez-vous est prevu le {appointment.date.isoformat()} a {appointment.heure.strftime('%H:%M')}.",
                "appointment_reminder",
                ["in_app", "push", "sms"],
                appointment_id=appointment.id,
            )
        )
    db.commit()
    return created


def _deliver_now(notification: Notification, user: User | None, channels: list[str]) -> None:
    if user is None:
        notification.delivery_status = "user_not_found"
        return
    statuses = []
    if "push" in channels:
        notification.push_sent = _send_push(user, notification.titre or "IDARATI", notification.message)
        statuses.append("push_sent" if notification.push_sent else "push_skipped")
    if "sms" in channels:
        notification.sms_sent = _send_sms(user.telephone, notification.message)
        statuses.append("sms_sent" if notification.sms_sent else "sms_skipped")
    if "email" in channels:
        notification.email_sent = _send_email(user.email, notification.titre or "IDARATI", notification.message)
        statuses.append("email_sent" if notification.email_sent else "email_skipped")
    if not statuses:
        statuses.append("in_app")
    notification.delivery_status = ",".join(statuses)


def _send_push(user: User, title: str, body: str) -> bool:
    server_key = os.getenv("FCM_SERVER_KEY")
    if not server_key or not user.fcm_token:
        return False
    payload = {
        "to": user.fcm_token,
        "notification": {"title": title, "body": body},
        "data": {"source": "idarati"},
    }
    req = urllib_request.Request(
        "https://fcm.googleapis.com/fcm/send",
        data=json.dumps(payload).encode("utf-8"),
        headers={
            "Authorization": f"key={server_key}",
            "Content-Type": "application/json",
        },
        method="POST",
    )
    try:
        with urllib_request.urlopen(req, timeout=6) as response:
            return 200 <= response.status < 300
    except URLError:
        return False


def _send_sms(phone: str | None, body: str) -> bool:
    webhook = os.getenv("SMS_WEBHOOK_URL")
    if not webhook or not phone:
        return False
    payload = {"to": phone, "message": body}
    req = urllib_request.Request(
        webhook,
        data=json.dumps(payload).encode("utf-8"),
        headers={"Content-Type": "application/json"},
        method="POST",
    )
    try:
        with urllib_request.urlopen(req, timeout=6) as response:
            return 200 <= response.status < 300
    except URLError:
        return False


def _send_email(to_email: str | None, subject: str, body: str) -> bool:
    host = os.getenv("SMTP_HOST")
    if not host or not to_email:
        return False
    port = int(os.getenv("SMTP_PORT", "587"))
    username = os.getenv("SMTP_USERNAME")
    password = os.getenv("SMTP_PASSWORD")
    sender = os.getenv("SMTP_FROM", username or "noreply@idarati.local")
    message = EmailMessage()
    message["From"] = sender
    message["To"] = to_email
    message["Subject"] = subject
    message.set_content(body)
    try:
        with smtplib.SMTP(host, port, timeout=6) as smtp:
            smtp.starttls()
            if username and password:
                smtp.login(username, password)
            smtp.send_message(message)
        return True
    except (OSError, smtplib.SMTPException):
        return False
