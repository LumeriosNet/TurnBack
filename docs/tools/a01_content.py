"""Content of Assignment 01 - Comprehensive Specification Document."""

from diagrams import (AMBER, CREAM, PALE, RED, actor, box, ellipse, line, sequence, svg,
                      table_entity, text)

TITLE = "TurnBack - Assignment 01: Comprehensive Specification"


def use_case_diagram():
    b = [f"<rect x='170' y='10' width='440' height='400' rx='10' fill='{CREAM}' stroke='#2E5A27'/>",
         text(390, 28, "TurnBack mobile application", 12, weight="bold")]
    left = [("UC-01 Manage contacts", 65), ("UC-02 Start protection", 115), ("UC-03 Follow Return Clock", 165),
            ("UC-04 Check in", 215), ("UC-05 Extend deadline", 265), ("UC-07 Review history", 315),
            ("UC-08 Run demo mode", 365)]
    for label, y in left:
        b.append(ellipse(280, y, 92, 21, label))
        b.append(line(88, 200, 188, y, arrow=False))
    for label, y in [("Send test\nnotification", 65), ("UC-06 Dispatch alert\n(triggered by time)", 215),
                     ("Queue alert\noffline", 315)]:
        b.append(ellipse(510, y, 86, 23, label))
    b.append(actor(70, 170, "Traveller"))
    b.append(actor(700, 90, "Emergency\ncontact"))
    b.append(actor(700, 270, "ntfy server"))
    b.append(line(682, 120, 596, 212, arrow=False))
    b.append(line(682, 110, 596, 68, arrow=False))
    b.append(line(682, 290, 596, 220, arrow=False))
    b.append(line(424, 65, 374, 65, dash=True, label="«extend»", dy=-10))
    b.append(line(510, 292, 510, 240, dash=True))
    b.append(text(545, 266, "«extend»", 10))
    return svg(770, 420, "".join(b))


def context_diagram():
    b = [
        f"<rect x='10' y='20' width='300' height='230' rx='12' fill='{CREAM}' stroke='#2E5A27'/>",
        text(160, 38, "Traveller's Android phone", 12, weight="bold"),
        box(30, 55, 260, 50, "TurnBack app (Flutter)\nUI + Return Clock + state machine", size=11, weight="bold"),
        box(30, 125, 120, 46, "GPS receiver\n(geolocator)", fill="white", size=11),
        box(170, 125, 120, 46, "SQLite database\n(sqflite)", fill="white", size=11),
        box(30, 190, 260, 44, "Outbox: alerts waiting for network", fill=AMBER, size=11),
        line(90, 125, 90, 105), line(230, 105, 230, 125), line(160, 105, 160, 190),
        box(420, 70, 150, 60, "ntfy server\n(ntfy.sh, open source)", size=11, weight="bold"),
        line(310, 100, 420, 100, label="HTTPS POST / (JSON)"),
        line(420, 118, 310, 118, dash=True, label="200 OK / 4xx / 5xx", dy=12),
        box(640, 40, 150, 56, "Contact's browser\nor ntfy app", fill="white", size=11),
        line(570, 90, 640, 72, label="push", dy=-9),
        box(640, 150, 150, 50, "OpenStreetMap\n(map of last position)", fill="white", size=11),
        line(715, 96, 715, 150, label="opens link", dy=0),
        text(495, 160, "No TurnBack backend:\nzero hosting cost", 10.5),
    ]
    return svg(800, 265, "".join(b))


def layer_diagram():
    b = [
        f"<rect x='10' y='10' width='740' height='92' rx='10' fill='{CREAM}' stroke='#2E5A27'/>",
        text(80, 28, "PRESENTATION", 11, weight="bold"),
        box(30, 42, 210, 48, "Screens (widgets)\nLauncher, Cockpit, History, Contacts, Settings", fill="white", size=10),
        box(260, 42, 200, 48, "SessionController\n(ViewModel, ChangeNotifier)", size=10.5, weight="bold"),
        box(480, 42, 250, 48, "AppSettings, ContactsModel\nAppServices (composition root)", fill="white", size=10),
        line(240, 66, 260, 66),
        f"<rect x='10' y='128' width='740' height='92' rx='10' fill='{PALE}' stroke='#2E5A27'/>",
        text(60, 146, "DOMAIN", 11, weight="bold"),
        text(400, 146, "pure Dart - no Flutter, no SQLite, no HTTP import", 10),
        box(30, 160, 150, 48, "Entities\nTripSession, Contact...", fill="white", size=10),
        box(195, 160, 170, 48, "return_clock.dart\nHaversine, state machine", fill="white", size=10),
        box(380, 160, 160, 48, "OutboxService\nalert_factory.dart", fill="white", size=10),
        box(555, 160, 175, 48, "Ports (interfaces)\nrepositories, gateway, clock", size=10, weight="bold"),
        f"<rect x='10' y='246' width='740' height='92' rx='10' fill='{CREAM}' stroke='#2E5A27'/>",
        text(50, 264, "DATA", 11, weight="bold"),
        box(30, 278, 200, 48, "SQLite repositories\n(sessions, contacts, outbox, settings)", fill="white", size=10),
        box(250, 278, 160, 48, "NtfyGateway\n(HTTPS + JSON)", fill="white", size=10),
        box(430, 278, 300, 48, "Device services: GPS, simulated GPS,\nsystem / accelerated clock, alarm sound", fill="white", size=10),
        line(360, 102, 360, 128, label="calls", dy=0), line(300, 246, 300, 220), line(560, 246, 600, 220),
        text(680, 234, "implements ports", 10),
    ]
    return svg(760, 348, "".join(b))


def state_diagram():
    b = [
        box(20, 60, 110, 44, "ACTIVE", fill="#DCEBD8", weight="bold"),
        box(190, 60, 150, 44, "TURN-BACK\nWARNING", fill=AMBER, weight="bold", size=11),
        box(400, 60, 130, 44, "GRACE PERIOD\n(alarm rings)", fill=RED, weight="bold", size=11),
        box(590, 60, 120, 44, "ALERT SENT", fill="#F3C4C4", weight="bold"),
        box(320, 190, 130, 44, "COMPLETED", fill="white", weight="bold"),
        line(130, 82, 190, 82), text(160, 50, "now + return\n>= deadline", 9.5),
        line(340, 82, 400, 82), text(370, 50, "now >=\ndeadline", 9.5),
        line(530, 82, 590, 82), text(560, 50, "now >= deadline\n+ grace", 9.5),
        "<path d='M465,60 C465,10 75,10 75,60' fill='none' stroke='#1d2a1b' stroke-width='1.2' marker-end='url(#arr)'/>",
        text(270, 16, "Extend +30 min (deadline moves, alarm stops)", 10),
        line(75, 104, 330, 190), line(265, 104, 365, 190), line(465, 104, 405, 190), line(650, 104, 450, 200),
        text(150, 160, "Check in", 10), text(470, 150, "Check in", 10),
        text(620, 160, "Check in\n+ all-clear message", 10),
    ]
    return svg(730, 245, "".join(b))


def seq_start():
    return sequence(
        ["Traveller", "Launcher", "SessionController", "LocationSource", "SessionRepository"],
        [
            (0, 1, "taps START PROTECTION", False),
            (1, 2, "start(activity, deadline, contact)", False),
            (2, 3, "ensureAccess()", False),
            (3, 2, "granted / denied / serviceDisabled", True),
            ("note", "if not granted: no session is created, the launcher shows the error state"),
            (2, 4, "save(session: ACTIVE)", False),
            (2, 3, "positions().listen()", False),
            (2, 1, "notifyListeners(): cockpit replaces launcher", True),
            (3, 2, "first GPS fix", True),
            (2, 4, "save(origin) + addPoint()", False),
            (2, 2, "tick() every second", False),
        ],
    )


def seq_alert():
    return sequence(
        ["SessionController", "AlarmSounder", "OutboxService", "SQLite outbox", "NtfyGateway", "ntfy server"],
        [
            (0, 0, "tick(): now >= deadline", False),
            (0, 1, "start() looping alarm", False),
            (0, 0, "tick(): now >= deadline + grace", False),
            (0, 1, "stop()", False),
            (0, 2, "enqueue(overdue alert)", False),
            (2, 3, "INSERT (sent_at = NULL)", False),
            (0, 2, "flush()", False),
            (2, 4, "send(message)", False),
            (4, 5, "POST / {topic,title,message,click}", False),
            ("note", "offline or HTTP error: retry_count + 1, the row stays pending, retried every 15 s"),
            (5, 4, "200 OK", True),
            (2, 3, "UPDATE sent_at = now", False),
            (0, 0, "status = ALERT SENT, UI shows 'delivered'", False),
        ],
        width=800,
    )


def erd():
    parts = []
    e1, _ = table_entity(10, 10, 170, "contacts", ["id INTEGER PK", "name TEXT", "topic TEXT"])
    e2, _ = table_entity(230, 10, 210, "sessions", [
        "id TEXT PK (random hex)", "activity TEXT", "started_at INTEGER (ms)", "deadline INTEGER (ms)",
        "grace_minutes INTEGER", "status TEXT", "contact_name TEXT", "contact_topic TEXT",
        "is_demo INTEGER", "origin_lat / origin_lon REAL", "ended_at INTEGER NULL", "alert_sent_at INTEGER NULL"])
    e3, _ = table_entity(500, 10, 200, "track_points", [
        "id INTEGER PK", "session_id TEXT FK", "latitude REAL", "longitude REAL", "accuracy_m REAL",
        "recorded_at INTEGER (ms)"])
    e4, _ = table_entity(500, 170, 200, "outbox", [
        "id INTEGER PK", "topic, title, body TEXT", "priority INTEGER", "tags TEXT", "click_url TEXT NULL",
        "created_at INTEGER", "retry_count INTEGER", "sent_at INTEGER NULL"])
    e5, _ = table_entity(10, 130, 170, "settings", ["key TEXT PK", "value TEXT"])
    parts += [e1, e2, e3, e4, e5,
              line(440, 60, 500, 60, arrow=False), text(450, 50, "1", 11), text(490, 50, "N", 11),
              line(180, 60, 230, 60, arrow=False, dash=True), text(205, 48, "copied", 9.5)]
    return svg(710, 345, "".join(parts))


def flow_diagram():
    b = []
    steps = ["Open app", "Launcher:\nactivity, deadline,\ncontact", "Location\npermission", "Cockpit:\nPROTECTED",
             "TURN BACK\nwarning", "I AM BACK\n(confirm)", "History"]
    x = 5
    for i, s in enumerate(steps):
        b.append(box(x, 30, 98, 56, s, size=10, fill=PALE if i != 4 else AMBER))
        if i < len(steps) - 1:
            b.append(line(x + 98, 58, x + 110, 58))
        x += 110
    b.append(box(335, 130, 98, 50, "GRACE PERIOD\nalarm", fill=RED, size=10))
    b.append(box(445, 130, 98, 50, "ALERT SENT\nto contact", fill="#F3C4C4", size=10))
    b.append(box(555, 130, 98, 50, "I AM SAFE\n+ all-clear", size=10))
    b.append(line(384, 86, 384, 130)); b.append(line(433, 155, 445, 155)); b.append(line(543, 155, 555, 155))
    b.append(line(604, 130, 604, 86)); b.append(text(330, 110, "no check-in", 9.5))
    b.append(box(225, 130, 98, 50, "Error state:\nwhy + fix button", fill=RED, size=10))
    b.append(line(274, 86, 274, 130)); b.append(text(240, 110, "denied", 9.5))
    b.append(box(5, 130, 98, 50, "Empty state:\nadd a contact", fill="white", size=10))
    b.append(line(164, 86, 104, 132)); b.append(text(165, 110, "no contact", 9.5))
    return svg(775, 190, "".join(b))


def shots(names, width=150):
    cells = "".join(
        f"<figure><img src='../screenshots/{f}.png' style='width:{width}px'><figcaption>{c}</figcaption></figure>"
        for f, c in names)
    return f"<div class='shots'>{cells}</div>"


FR = [
    # id, priority, requirement, acceptance criterion, use case
    ("FR-01", "Must", "Manage emergency contacts (create, edit, delete). A contact is a name and an alert channel (ntfy topic).",
     "A contact with an empty name or a topic that is not 6-64 characters of letters, digits, '-' or '_' cannot be saved and the field shows the reason. A saved contact is still listed after the app is restarted.", "UC-01"),
    ("FR-02", "Must", "Send a test notification to a contact.",
     "Tapping 'Send test notification' delivers a message titled 'TurnBack test' on the contact's channel; without network a message explains that sending failed.", "UC-01"),
    ("FR-03", "Must", "Start a protection session from three inputs: activity, return deadline, contact.",
     "From the launcher, a session can be started with at most 3 selections and 1 tap on START. A deadline less than 5 minutes ahead is refused with a message. The location permission is requested at that moment, never at app launch.", "UC-02"),
    ("FR-04", "Must", "Compute and display the Return Clock: distance back, time back, time left before turning back, pace.",
     "With the origin and a current GPS fix, way back = Haversine distance x detour factor / rolling speed x 1.10. For 10 km straight-line, hiking at the default 3.5 km/h, the app shows 13.5 km and about 4 h 15. Values refresh every second.", "UC-03"),
    ("FR-05", "Must", "Warn the traveller when it is time to turn back.",
     "When current time + way back >= deadline, the status card turns amber, shows 'TURN BACK NOW' with an icon, and the phone vibrates once.", "UC-03"),
    ("FR-06", "Must", "Start a grace period with an audible alarm when the deadline passes without check-in.",
     "At the deadline the card turns red ('CHECK IN NOW'), a looping alarm plays and a countdown to the alert is shown. No message is sent yet.", "UC-06"),
    ("FR-07", "Must", "Dispatch an emergency alert to the contact when the grace period expires.",
     "At deadline + grace the contact's channel receives a priority-5 message containing the activity, start time, deadline, last recorded coordinates with their time, and a link opening OpenStreetMap at that position.", "UC-06"),
    ("FR-08", "Must", "Queue alerts locally when the network is unavailable and deliver them when it returns.",
     "With airplane mode on at grace expiry, the cockpit shows 'Alert queued'; after airplane mode is turned off the alert is delivered within 15 s without user action and the cockpit shows 'Alert delivered'. The alert is delivered exactly once.", "UC-06"),
    ("FR-09", "Must", "Check in ('I am back' / 'I am safe') to end the session.",
     "Before the deadline, check-in asks for confirmation and sends nothing. During the grace period, one tap stops the alarm and no alert is sent. After an alert, check-in also sends an 'all clear' message to the contact.", "UC-04"),
    ("FR-10", "Must", "Extend the deadline by 30 minutes.",
     "Tapping EXTEND +30 MIN moves the deadline 30 minutes later; if the alarm was ringing it stops and the status returns to PROTECTED. The button is not offered once an alert has been sent.", "UC-05"),
    ("FR-11", "Must", "Keep a local history of sessions.",
     "Every session appears in History with activity, start, deadline and outcome (checked in, or alert sent). Tapping it shows the number of GPS points and the farthest distance from the start.", "UC-07"),
    ("FR-12", "Must", "Demo mode: time accelerated 60x with a simulated GPS track.",
     "With demo mode on and a 1-hour deadline, the full cycle PROTECTED, TURN BACK, GRACE, ALERT plays in under 90 seconds and a real alert reaches the contact's channel. A banner shows that the session is simulated.", "UC-08"),
    ("FR-13", "Must", "Resume a running session after the app is closed or killed.",
     "After force-stopping and reopening the app during a real session, the cockpit reappears with the same deadline and the status that matches the current time.", "UC-02"),
    ("FR-14", "Should", "Let the user change the grace period (5/10/15/30 min) and the ntfy server address.",
     "The chosen grace period is used by the next session. A server address that is not an https URL is refused.", "UC-02"),
    ("FR-15", "Should", "Haptic feedback on every status change.",
     "The phone vibrates when the status becomes TURN BACK, GRACE or ALERT.", "UC-03"),
    ("FR-16", "Should", "Copy the subscription link of a contact, to share it with them.",
     "'Copy subscription link' puts https://&lt;server&gt;/&lt;topic&gt; in the clipboard.", "UC-01"),
    ("FR-17", "Should", "Keep tracking with the screen off (Android foreground service with a persistent notification).",
     "With the screen locked for 30 minutes during a session, GPS points keep being recorded and the alert is still dispatched on time.", "UC-03"),
    ("FR-18", "Should", "Server-side dead man's switch: the alert is armed on the server at session start, so it fires even if the phone is destroyed or out of coverage.",
     "With the phone switched off after the session start, the contact still receives an alert at deadline + grace; a check-in before that cancels it.", "UC-06"),
    ("FR-19", "Could", "Point A to point B mode with pace warning and 'point of safe return'.", "Not planned for this release.", "-"),
    ("FR-20", "Could", "Automatic arrival detection (geofence around the start point).", "Not planned for this release.", "-"),
    ("FR-21", "Could", "'Last gasp': send the position when the battery drops below 10 %.", "Not planned for this release.", "-"),
]

NFR = [
    ("NFR-01", "Offline behaviour", "Return Clock, state machine, alarm and local storage work with no network at all.", "Complete session run in airplane mode (test case TC-08)."),
    ("NFR-02", "Responsiveness", "Status and Return Clock recomputed every 1 s; one computation takes less than 5 ms.", "Unit test: 1 000 computations in under 500 ms."),
    ("NFR-03", "Network resilience", "Each alert request times out after 8 s; pending alerts are retried every 15 s until delivered; an alert is never delivered twice.", "Unit tests on OutboxService + TC-08."),
    ("NFR-04", "Platform", "Android 7.0 (API 24) or later; compiled against API 36. Portrait phone layouts from 360 dp wide.", "Build configuration; run on ASUS Zenfone 10 (Android 15)."),
    ("NFR-05", "Permissions", "Only INTERNET and foreground location (fine + coarse). No background location, no contacts, no storage. Location is requested when the user starts a session, with a rationale if refused.", "AndroidManifest.xml review + TC-03."),
    ("NFR-06", "Security & privacy", "No account, no password, no API key, no secret in the repository. The position leaves the phone only inside an alert. Alert channel names are random (12 characters among 32, about 10^18 combinations) and act as a shared secret. HTTPS only.", "Code review; server URL validator test."),
    ("NFR-07", "Accessibility", "Touch targets at least 48 dp, primary actions 64 dp (gloves). Status is conveyed by colour + icon + text, never colour alone. White text on status colours has a contrast ratio of at least 4.5:1 (measured: 8.05, 5.43, 5.62, 11.04).", "Design tokens in ui_common.dart; contrast computed with the WCAG formula."),
    ("NFR-08", "Battery", "GPS sampled every 5 s / 5 m only while a session runs. The screen is kept on during a session, which is the main energy cost of this release (see FR-17).", "Code review of GpsLocationSource."),
    ("NFR-09", "Storage", "One row per GPS fix: at most 5 760 rows for an 8-hour session (under 1 MB).", "Schema review."),
    ("NFR-10", "Reliability", "A session survives an app restart (state is in SQLite, not only in memory).", "Unit test 'resumed after restart' + TC-11."),
]

TRACE = [
    ("FR-01, FR-02, FR-16", "UC-01", "Contacts", "ContactsModel, SqliteContactRepository, NtfyGateway", "alert_and_outbox_test (topic rules), TC-01, TC-02"),
    ("FR-03", "UC-02", "Launcher", "SessionController.start, GpsLocationSource", "session_controller_test (permission denied), TC-03"),
    ("FR-04, FR-05, FR-15", "UC-03", "Cockpit", "return_clock.dart (computeReturn, evaluateStatus)", "return_clock_test, TC-04, TC-05"),
    ("FR-06, FR-07", "UC-06", "Cockpit", "SessionController.tick, AssetAlarmSounder, alert_factory.dart", "session_controller_test (dead man's switch), TC-06, TC-07"),
    ("FR-08", "UC-06", "Cockpit, Launcher banner", "OutboxService, SqliteOutboxRepository, NtfyGateway", "alert_and_outbox_test (offline queue), TC-08"),
    ("FR-09, FR-10", "UC-04, UC-05", "Cockpit", "SessionController.checkIn / extend", "session_controller_test, TC-09, TC-10"),
    ("FR-11", "UC-07", "History", "SqliteSessionRepository", "TC-12"),
    ("FR-12", "UC-08", "Settings, Cockpit", "AcceleratedClock, SimulatedLocationSource", "TC-06, TC-07 (run in demo mode)"),
    ("FR-13", "UC-02", "Cockpit", "SessionController.restore", "session_controller_test (restart), TC-11"),
    ("FR-14", "UC-02", "Settings", "AppSettings, SqliteSettingsRepository", "TC-13"),
]


def table(headers, rows, widths=None):
    cols = "".join(f"<col style='width:{w}'>" for w in widths) if widths else ""
    head = "".join(f"<th>{h}</th>" for h in headers)
    body = "".join("<tr>" + "".join(f"<td>{c}</td>" for c in r) + "</tr>" for r in rows)
    return f"<table><colgroup>{cols}</colgroup><thead><tr>{head}</tr></thead><tbody>{body}</tbody></table>"


def build():
    prio_class = {"Must": "must", "Should": "should", "Could": "could"}
    fr_rows = [(i, f"<span class='tag {prio_class[p]}'>{p}</span>", r, a, u) for i, p, r, a, u in FR]
    return f"""
<section class="cover">
  <p class="kicker">CO3043 - Mobile Application Development - HCMUT</p>
  <img src='../logo.png' style='width:84px;margin-bottom:14px'><h1>TurnBack</h1>
  <p class="subtitle">Outdoor &amp; solo trip safety companion</p>
  <p class="subtitle2">Assignment 01 - Comprehensive Specification Document</p>
  <table class="meta">
    <tr><td>Student</td><td>Louis MOREL - 2660035 (individual project)</td></tr>
    <tr><td>Instructor</td><td>Dr. Phan Tran Minh Khue</td></tr>
    <tr><td>Topic</td><td>Entertainment app - outdoor recreation &amp; leisure</td></tr>
    <tr><td>Version</td><td>1.0 - 11 December 2026</td></tr>
    <tr><td>Repository</td><td>github.com/LumeriosNet/TurnBack</td></tr>
  </table>
  <p class="note"><b>Use of AI tools.</b> This document and the application were produced with the assistance of
  an AI coding assistant (Claude Code, Anthropic), used for drafting text, generating diagrams and writing code
  under the author's direction. The concept, its two mechanisms (Return Clock, dead man's switch), the persona,
  the visual identity and the priorities are the author's own work, presented in class on 13 November 2026 before
  implementation started. Details are given in the README of the repository.</p>
</section>

<h2>1. Problem analysis and requirements elicitation</h2>
<h3>1.1 Problem statement</h3>
<p>People who hike, cycle or ride a motorbike <b>alone</b> have nobody with them to raise the alarm if something goes
wrong. A solo accident starts with silence: relatives only start worrying hours later, and when they do, all they
can say is "somewhere between Ho Chi Minh City and Da Lat". Two things are missing:</p>
<ol>
  <li><b>Before the incident</b> - a signal telling the traveller "turn around now or you will not be back in time".
  Most late returns are not accidents; they are people who went too far and are caught by night.</li>
  <li><b>After the incident</b> - an automatic message to a relative, with the last known position, sent
  <i>because</i> the traveller did not confirm their return (a "dead man's switch").</li>
</ol>
<p><b>One-sentence problem:</b> a solo traveller needs to know when to turn back, and needs someone to be warned
with a position if they do not come back - without being tracked all day and without paying a subscription.</p>

<h3>1.2 Stakeholders</h3>
{table(["Stakeholder", "Role", "What they need from TurnBack"], [
    ("Traveller (primary user)", "Starts and ends sessions", "Start in seconds, be warned early, never trigger a false alarm by accident."),
    ("Emergency contact", "Receives alerts", "Receive nothing when all is well; receive a clear message with a position when it is not. Install nothing mandatory, create no account."),
    ("ntfy service operator", "External system", "Requests that respect its rate limits and message size."),
    ("Course instructor", "Evaluator", "A build that runs from the repository and a demonstration that fits in a few minutes (demo mode)."),
], ["22%", "22%", "56%"])}

<h3>1.3 Persona</h3>
<div class="persona">
  <p><b>Susan, 20, university student in Ho Chi Minh City.</b> Rides her motorbike alone to Da Lat on some weekends
  and hikes in the Central Highlands.</p>
  <p><b>Frustrations:</b> long stretches without mobile coverage on mountain passes; a mother who worries; refuses to be
  located all day by a family-tracking app; student budget.</p>
  <p><b>Goal:</b> "Before I leave I say when I will be back. If I am back, nobody hears about it. If I am not,
  my mother gets my last position."</p>
</div>
<p class="small">This is a <i>proto-persona</i>: it is built from the author's own practice of solo motorbike trips and
hiking and from the competitor analysis below, not from a survey (see 1.5).</p>

<h3>1.4 Competitor analysis</h3>
<p>Elicitation was done mainly by analysing how existing products handle "I am going out alone" and where they
leave a gap. The comparison is based on the publicly documented behaviour of each product, to the author's
knowledge at the time of writing.</p>
{table(["Product", "How it works", "Gap for a solo traveller"], [
    ("Life360 and similar family locators", "Continuous location sharing inside a private group.", "Permanent tracking: the traveller is visible all day, not only when something is wrong. Needs a data connection to be useful."),
    ("Live location in messaging apps (WhatsApp, Zalo)", "Manual, time-limited live location sharing.", "Someone must watch the map. No deadline, no automatic alert. Needs a continuous data connection."),
    ("Strava Beacon / Garmin LiveTrack", "Sends contacts a link to follow the activity live.", "Live tracking again: nothing happens automatically if the traveller stops moving or goes out of coverage."),
    ("Apple Check In (Messages)", "Timer or destination based check-in; notifies a contact if it is not completed.", "Closest to the dead man's switch, but only between iPhones."),
    ("Google Safety Check (Personal Safety app)", "Timer; shares location with emergency contacts if the user does not respond.", "Tied to specific Android phones and to a Google account; no notion of turning back."),
    ("<b>TurnBack</b>", "Deadline + grace period; alert only on failure; Return Clock computed on the phone.", "-"),
], ["24%", "34%", "42%"])}
<p><b>Findings turned into requirements:</b></p>
<ul>
  <li>None of the products tells the user <i>when to turn back</i>: this became the Return Clock (FR-04, FR-05).</li>
  <li>Alert-on-failure exists only inside closed ecosystems: TurnBack uses an open channel that any phone or browser can receive (FR-07).</li>
  <li>Live tracking is the dominant model and the main reason to refuse these apps: TurnBack sends a position only inside an alert (NFR-06).</li>
  <li>Every product assumes a data connection: the decision logic must run on the phone and alerts must be queued (NFR-01, FR-08).</li>
</ul>

<h3>1.5 Limits of the elicitation</h3>
<p>No survey or formal interview campaign was carried out for this individual project. The requirements rest on
the competitor analysis and on the author's field experience. The persona and the default values (grace period, detour factors,
speed bounds) are therefore assumptions that a user study should confirm before any real-world use.</p>

<h2>2. Functional requirements</h2>
<h3>2.1 Use case diagram</h3>
{use_case_diagram()}
<p class="caption">Figure 1 - Use cases. UC-06 is triggered by time, not by the user; offline queuing extends it when the network is down.</p>

<h3>2.2 Use case specifications (main flows)</h3>
{table(["", "UC-02 Start protection"], [
    ("Actor", "Traveller"),
    ("Precondition", "At least one contact exists; no session is running."),
    ("Main flow", "1. The traveller selects an activity. 2. Selects a deadline (quick chips or time picker). 3. Selects a contact. 4. Taps START PROTECTION. 5. The app asks for the location permission if needed. 6. The session is stored and the cockpit is displayed. 7. The first GPS fix becomes the origin."),
    ("Alternatives", "5a. Permission refused or location turned off: no session is created; an error card explains why and offers the relevant settings screen. 2a. Deadline less than 5 minutes ahead: refused with a message."),
    ("Postcondition", "A session with status ACTIVE exists in the database."),
], ["18%", "82%"])}
{table(["", "UC-06 Dispatch alert (dead man's switch)"], [
    ("Actor", "Time (system), ntfy server, Emergency contact"),
    ("Precondition", "A session is running and the deadline has passed without check-in."),
    ("Main flow", "1. At the deadline the alarm starts and the grace countdown is displayed. 2. At deadline + grace the alarm stops. 3. The app builds the alert (last position, times, map link) and stores it in the outbox. 4. The app posts it to the ntfy server. 5. The server answers 200 and the alert is marked delivered. 6. The contact receives the notification and opens the map link."),
    ("Alternatives", "1a. The traveller checks in or extends during the grace period: the alarm stops, nothing is sent. 4a. No network or server error: the alert stays in the outbox and is retried every 15 s; the cockpit shows 'Alert queued'. 3a. No GPS fix was ever obtained: the alert says so and has no map link."),
    ("Postcondition", "Session status is ALERT SENT; the outbox row has a delivery time."),
], ["18%", "82%"])}
{table(["", "UC-04 Check in"], [
    ("Actor", "Traveller"),
    ("Main flow", "1. The traveller taps I AM BACK. 2. The app asks for confirmation. 3. The session is closed and appears in the history."),
    ("Alternatives", "1a. During the grace period the button reads I AM SAFE and acts in one tap (no confirmation), stopping the alarm. 1b. After an alert was sent, checking in also queues an 'all clear' message for the contact."),
], ["18%", "82%"])}
<p class="small">UC-01 (contacts), UC-03 (follow the Return Clock), UC-05 (extend), UC-07 (history) and UC-08 (demo mode)
are simple single-screen interactions; their behaviour is fully defined by the acceptance criteria below.</p>

<h3>2.3 Requirements, MoSCoW priority and acceptance criteria</h3>
<p>The <b>Must</b> requirements are the acceptance baseline for Assignment 02. <b>Should</b> requirements are
expected if time allows. <b>Could</b> are ideas kept for later. <b>Won't</b> (explicitly out of scope): continuous
live location sharing, user accounts and login, paid SMS gateways, an iOS build.</p>
{table(["ID", "Priority", "Requirement", "Acceptance criterion (testable)", "UC"], fr_rows, ["7%", "9%", "30%", "47%", "7%"])}

<h3>2.4 Core user story in Given / When / Then form</h3>
<div class="story">
<p><b>As a</b> solo traveller, <b>I want</b> an alert to be sent automatically if I fail to check in,
<b>so that</b> someone knows where I last was.</p>
<p><b>Scenario 1 - false alarm prevention.</b> <i>Given</i> a running session with a deadline at 18:30,
<i>when</i> the clock reaches 18:30 without check-in, <i>then</i> a 15-minute grace period starts with a red
screen, a countdown and a looping alarm, <i>and</i> no message is sent.</p>
<p><b>Scenario 2 - alert.</b> <i>Given</i> the grace period has started, <i>when</i> it expires at 18:45 without
check-in, <i>then</i> the contact's channel receives a priority-5 message with the last coordinates and a map
link, <i>and</i> the screen shows "ALERT SENT".</p>
<p><b>Scenario 3 - no network.</b> <i>Given</i> the phone is offline at 18:45, <i>when</i> the grace period expires,
<i>then</i> the alert is stored and the screen shows "Alert queued", <i>and when</i> the network returns the alert
is delivered once, within 15 seconds, without user action.</p>
</div>

<h2>3. Non-functional requirements and mobile constraints</h2>
{table(["ID", "Category", "Requirement (measurable)", "How it is verified"], NFR, ["8%", "15%", "50%", "27%"])}
<p><b>Mobile constraints that shaped the design.</b> (1) <i>Unreliable network</i>: all decisions are taken on the
phone and the network is used only to deliver alerts, through an outbox. (2) <i>Lifecycle</i>: Android can kill
the app at any time, so the session lives in SQLite and is resumed at launch. (3) <i>Background execution
limits</i>: Android manufacturers aggressively stop background work; this release therefore requires the app to
stay on screen and keeps the screen on, and reliable background tracking is a separate requirement (FR-17).
(4) <i>Battery</i>: no continuous upload, GPS only during a session. (5) <i>Outdoor use</i>: large targets, high
contrast, status readable at a glance.</p>

<h2>4. System architecture</h2>
<h3>4.1 Overall architecture</h3>
{context_diagram()}
<p class="caption">Figure 2 - System context. TurnBack has no backend of its own.</p>
<p>The phone computes; the remote channel only delivers. The single external service is an <b>ntfy</b> server
(public instance ntfy.sh by default, self-hostable): an open-source publish/subscribe notification service with a
plain HTTPS API. The contact subscribes to a channel in a browser or in the ntfy app - no TurnBack account, no
TurnBack app on their side.</p>

<h3>4.2 In-app architecture: layered MVVM</h3>
{layer_diagram()}
<p class="caption">Figure 3 - Three layers. Dependencies point towards the domain.</p>
<ul>
  <li><b>Presentation</b> - widgets observe ViewModels (<code>ChangeNotifier</code>) through <code>ListenableBuilder</code>.
  <code>SessionController</code> is the ViewModel of the session: it exposes state and intents
  (<code>start</code>, <code>checkIn</code>, <code>extend</code>) and contains no widget code.</li>
  <li><b>Domain</b> - pure Dart. Entities, the Return Clock and state machine as pure functions, the outbox
  service, and <b>ports</b>: the interfaces the domain needs (repositories, alert gateway, location source, clock,
  alarm).</li>
  <li><b>Data</b> - implementations of the ports: SQLite repositories, the ntfy HTTP gateway, GPS, clocks.</li>
</ul>
<p><b>Why this shape.</b> Dependency inversion (the "D" of SOLID, chapter 4 of the course) makes the safety logic
testable without a phone: tests replace GPS, clock, network and database by in-memory fakes. The same mechanism
gives the <b>demo mode</b> for free: it is just another clock (60x) and another location source (simulated)
plugged into the same controller.</p>

<h3>4.3 Session state machine</h3>
{state_diagram()}
<p class="caption">Figure 4 - Status of a session. The status is derived from the clock; GPS only influences the turn-back warning.</p>
<p>The status is computed by one pure function, <code>evaluateStatus(now, deadline, grace, estimate)</code>.
The dead man's switch depends on time only, so it still works if no GPS fix is ever obtained.</p>

<h3>4.4 Return Clock algorithm</h3>
<div class="formula">
distance back = Haversine(origin, current position) x detour factor<br>
speed = average over the last 15 minutes of GPS points, clamped to the activity bounds<br>
way back = distance back / speed x 1.10 (safety margin)<br>
turn back when: now + way back >= deadline
</div>
{table(["Activity", "Detour factor", "Speed bounds (km/h)", "Default speed (km/h)"], [
    ("Hiking", "1.35", "2 - 6", "3.5"), ("Cycling", "1.25", "8 - 35", "15"), ("Motorbike", "1.20", "15 - 90", "35")],
    ["25%", "25%", "25%", "25%"])}
<p class="small">The detour factor compensates for the straight-line distance being shorter than a real path; the
clamp removes stops and GPS jitter. No routing server is needed, so the computation works offline.</p>

<h3>4.5 Sequence diagrams</h3>
{seq_start()}
<p class="caption">Figure 5 - Starting a session.</p>
{seq_alert()}
<p class="caption">Figure 6 - Deadline, grace period and alert dispatch, including the offline path.</p>

<h3>4.6 Technology choices</h3>
{table(["Choice", "Reason", "Alternative considered"], [
    ("Flutter 3 / Dart 3", "One codebase, fast iteration, strong typing, good testing tools. Android is the target of this release.", "Kotlin + Jetpack Compose: best for background services, but Android only and slower to prototype for a solo developer."),
    ("ChangeNotifier + ListenableBuilder (MVVM)", "Built into Flutter: no dependency, small API, enough for 3 ViewModels.", "Riverpod / BLoC: more structure than this app needs (YAGNI)."),
    ("sqflite (SQLite)", "Relational data (session - points), transactions, survives restarts, no code generation step.", "Key-value storage: unsuited to one-to-many data; Drift: needs a build step."),
    ("ntfy over HTTPS", "Open source, no account for sender or receiver, plain JSON, self-hostable, zero cost.", "Firebase Cloud Messaging: needs the contact to install an app and a Google project; SMS gateway: paid."),
    ("geolocator", "Maintained plugin wrapping the platform location APIs, including the permission flow.", "Writing a platform channel by hand: unnecessary."),
], ["24%", "42%", "34%"])}

<h3>4.7 Planned design for the two technical "Should" requirements</h3>
<p><b>FR-17 Background tracking.</b> An Android foreground service (type <code>location</code>) with a persistent
notification owns the GPS subscription and the one-second tick; the UI becomes a client of that service.
Requires the <code>FOREGROUND_SERVICE_LOCATION</code> and <code>POST_NOTIFICATIONS</code> permissions.</p>
<p><b>FR-18 Server-side dead man's switch.</b> ntfy supports <i>scheduled delivery</i> and its cancellation. At
session start the app would publish the alert with a delivery time of deadline + grace; a check-in sends a
<code>DELETE</code> for that scheduled message; an extension re-schedules it. The alert would then fire even if the
phone is destroyed, with the position known at the last synchronisation.</p>

<h2>5. Data and API design</h2>
<h3>5.1 Data model</h3>
{erd()}
<p class="caption">Figure 7 - Local SQLite schema (version 1). Times are Unix milliseconds.</p>
<ul>
  <li>A session <b>copies</b> the contact's name and channel instead of referencing it: the history stays correct
  if the contact is later edited or deleted, and an alert in flight cannot lose its destination.</li>
  <li><code>track_points.session_id</code> is a foreign key with <code>ON DELETE CASCADE</code>, indexed with <code>recorded_at</code>.</li>
  <li><code>outbox</code> is the offline queue: a row is pending while <code>sent_at IS NULL</code>.</li>
</ul>
<h3>5.2 Local storage strategy</h3>
<p>SQLite is the single source of truth: the UI state is rebuilt from it at launch. Nothing is stored remotely by
TurnBack; the ntfy server keeps messages for a limited time so that a contact who was offline still receives them.
No personal data other than the contact's display name and the positions of the user's own sessions is stored.</p>

<h3>5.3 API contract (ntfy publish API)</h3>
{table(["Operation", "Request", "Success", "Used for"], [
    ("Publish a message", "<code>POST https://ntfy.sh/</code><br>Header <code>Content-Type: application/json</code>", "<code>200</code> + JSON echo of the stored message", "Alert, all-clear, test"),
    ("Subscribe (contact side)", "Open <code>https://ntfy.sh/{{topic}}</code> in a browser, or add the topic in the ntfy app", "Web page / push notification", "Receiving alerts"),
], ["18%", "42%", "22%", "18%"])}
<pre>{{
  "topic":    "turnback-k3m9x2q7hc4p",
  "title":    "TurnBack ALERT: no check-in",
  "message":  "Motorbike trip started at 14:05. Expected back by 18:30, no check-in after a
               15-minute grace period. Last known position (18:31): 11.48221, 107.71234.",
  "priority": 5,
  "tags":     ["rotating_light", "sos"],
  "click":    "https://www.openstreetmap.org/?mlat=11.48221&amp;mlon=107.71234#map=16/11.48221/107.71234",
  "actions":  [{{ "action": "view", "label": "Open map", "url": "https://www.openstreetmap.org/..." }}]
}}</pre>
{table(["Situation", "Signal", "App behaviour"], [
    ("Delivered", "HTTP 200", "Outbox row marked sent; cockpit shows 'Alert delivered'."),
    ("Invalid request", "HTTP 400", "Kept pending, retry counter incremented (should not happen: topics are validated on input)."),
    ("Rate limited", "HTTP 429", "Kept pending, retried at the next 15 s cycle."),
    ("Message too large", "HTTP 413", "Cannot happen: messages are under 500 bytes for a 4 096-byte limit."),
    ("Server error", "HTTP 5xx", "Kept pending, retried."),
    ("No network / timeout", "Exception after at most 8 s", "Kept pending, retried; cockpit shows 'Alert queued - waiting for network'."),
], ["22%", "26%", "52%"])}

<h2>6. UI/UX design</h2>
<h3>6.1 Design principles</h3>
<ul>
  <li><b>Material Design 3</b> components and navigation (bottom navigation bar with 4 destinations).</li>
  <li><b>One primary action per screen</b>, full width, 64 dp high, at the bottom within thumb reach.</li>
  <li><b>Status first</b>: in the cockpit the coloured status card answers "am I fine?" before any number.</li>
  <li><b>Design tokens</b> (colours, radius, button height) defined once in <code>ui_common.dart</code>.</li>
</ul>
{table(["Token", "Value", "Use"], [
    ("Background", "#F5F7F2 (cream)", "Low glare outdoors"), ("Primary / protected", "#2E5A27 (forest green)", "Primary buttons, PROTECTED status"),
    ("Warning", "#9A5B00 (amber)", "TURN BACK status"), ("Danger", "#C62828 / #7F0000", "GRACE and ALERT status"),
    ("Corner radius", "16 dp", "Cards and buttons"), ("Primary button height", "64 dp", "Glove-friendly"),
], ["28%", "32%", "40%"])}

<h3>6.2 User flow</h3>
{flow_diagram()}
<p class="caption">Figure 8 - Main flow with its empty, error and emergency branches.</p>

<h3>6.3 High-fidelity screens</h3>
<p class="small">For this individual project the interface was designed directly in Flutter rather than in a separate
design tool: the screens below are the high-fidelity design, and the <b>demo mode of the application is the
clickable prototype</b> (the whole flow can be exercised in 90 seconds).</p>
{shots([("launcher", "Launcher: 3 inputs, 1 action"), ("cockpit-active", "Cockpit: protected"), ("cockpit-warning", "Turn-back warning"), ("cockpit-grace", "Grace period")])}
{shots([("cockpit-alert", "Alert sent"), ("contacts", "Contacts"), ("contact-dialog", "Contact form"), ("history", "History")])}

<h3>6.4 Loading, empty and error states</h3>
{table(["Screen", "Loading", "Empty", "Error"], [
    ("App start", "Centered progress indicator while the database opens", "-", "'TurnBack could not start' + Try again"),
    ("Launcher", "START button shows a spinner while permission and session are set up", "No contact: 'Add an emergency contact first' + button to Contacts", "Location refused / turned off: red card with the reason and a button to the right settings screen; deadline too close: message"),
    ("Cockpit", "'Waiting for a GPS fix...' (the deadline alert already works)", "-", "No network at alert time: amber 'waiting for network' card with Retry"),
    ("Contacts", "Progress indicator", "'No contact yet' + Add a contact", "Invalid form fields explained inline; test send failure message"),
    ("History", "Progress indicator", "'No trips yet'", "'History unavailable' + Try again"),
], ["14%", "28%", "28%", "30%"])}
{shots([("empty-contacts", "Empty state (launcher)"), ("empty-history", "Empty state (history)"), ("error-location", "Error state (location)"), ("settings", "Settings")])}

<h3>6.5 Accessibility</h3>
<ul>
  <li>Touch targets of 48 dp minimum; primary actions 64 dp.</li>
  <li>Status never relies on colour alone: each status has its own icon and wording.</li>
  <li>Contrast of white text on the four status colours: 8.05, 5.43, 5.62 and 11.04 to 1 (WCAG AA needs 4.5).</li>
  <li>The status card is a live region, so a screen reader announces status changes; icon-only buttons have tooltips.</li>
  <li>Text uses the system font scale; numbers use tabular figures so that they do not jump while counting down.</li>
</ul>

<h2>7. Traceability matrix</h2>
{table(["Requirement", "Use case", "Screen", "Architecture component", "Verification"], TRACE, ["16%", "10%", "14%", "32%", "28%"])}
<p class="small">Test case identifiers (TC-xx) refer to the manual test plan delivered with Assignment 02
(test report in <code>docs/A02-Implementation-Report.pdf</code>, section 6); test file names refer to the automated tests in <code>test/</code>.</p>

<h2>8. Known limitations accepted in this specification</h2>
<ul>
  <li>Until FR-17 is delivered, the application must stay on screen during a session.</li>
  <li>Until FR-18 is delivered, the alert is sent <i>by the phone</i>: if the phone is destroyed or never regains
  network, no alert leaves. The outbox covers temporary loss of coverage only.</li>
  <li>The Return Clock uses straight-line distance and assumes the way back is as fast as the way out; it is a
  decision aid, not a navigation tool.</li>
  <li>Anyone who knows a channel name can read its messages: the name is random and must be shared privately.</li>
  <li>TurnBack is a course project and is not a certified emergency device.</li>
</ul>
"""
