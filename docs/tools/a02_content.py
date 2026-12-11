"""Content of Assignment 02 - Implementation Report (change log, tests, build)."""

from a01_content import FR, shots, table

TITLE = "TurnBack - Assignment 02: Implementation Report"

# Requirement id -> (status, evidence). Status: done / no.
STATUS = {
    "FR-01": ("done", "TC-01; topic rule unit tests"),
    "FR-02": ("done", "TC-02"),
    "FR-03": ("done", "TC-03; unit test 'permission denied'"),
    "FR-04": ("done", "TC-04; return_clock_test"),
    "FR-05": ("done", "TC-05; unit test 'turn-back warning'"),
    "FR-06": ("done", "TC-06; unit test 'dead man's switch'"),
    "FR-07": ("done", "TC-07; alert message unit tests"),
    "FR-08": ("done", "TC-08; offline queue unit tests"),
    "FR-09": ("done", "TC-09; 2 unit tests"),
    "FR-10": ("done", "TC-10; unit test '+30 min'"),
    "FR-11": ("done", "TC-12"),
    "FR-12": ("done", "TC-15"),
    "FR-13": ("done", "TC-11; unit test 'resumed'"),
    "FR-14": ("done", "TC-13; server validator unit tests"),
    "FR-15": ("done", "TC-05"),
    "FR-16": ("done", "TC-14"),
    "FR-17": ("no", "Change log CL-01"),
    "FR-18": ("no", "Change log CL-02"),
    "FR-19": ("no", "Could - not planned"),
    "FR-20": ("no", "Could - not planned"),
    "FR-21": ("no", "Could - not planned"),
}

# Manual test cases: id, requirement, steps, expected, result, note.
# Result: PASS / TODO. Only tests that were really executed are marked PASS.
MANUAL = [
    ("TC-01", "FR-01", "Contacts > Add contact. Try to save with an empty name, then with topic 'abc'. Then save 'Mom' with the generated topic. Restart the app.",
     "Both invalid forms are refused with an inline message. 'Mom' is listed and still there after restart.", "{TC-01}", ""),
    ("TC-02", "FR-02", "Open https://ntfy.sh/&lt;topic&gt; in a browser. In Contacts, menu > Send test notification.",
     "'Test delivered' is shown and the browser displays 'TurnBack test'.", "{TC-02}", ""),
    ("TC-03", "FR-03, NFR-05", "Demo mode off. Fresh install. Tap START PROTECTION, refuse the permission. Tap START again and allow.",
     "No permission is asked at launch. After refusal a red card explains why. After allowing, the cockpit appears.", "{TC-03}", ""),
    ("TC-04", "FR-04", "During a session, observe the Return Clock card.",
     "Distance back, way back, 'turn back in' and pace are displayed and refresh every second.", "{TC-04}", ""),
    ("TC-05", "FR-05, FR-15", "Demo mode, motorbike, deadline +1 h. Wait about 26 s.",
     "Card turns amber 'TURN BACK NOW' with a U-turn icon; the phone vibrates.", "{TC-05}", ""),
    ("TC-06", "FR-06", "Same session, wait until 60 s.",
     "Card turns red 'CHECK IN NOW', countdown 'Alert in' starts from 15:00, alarm sound loops. Nothing is received on the channel.", "{TC-06}", ""),
    ("TC-07", "FR-07", "Same session, wait until 75 s with the channel open in a browser.",
     "Card shows 'ALERT SENT - delivered'. The browser shows the alert with coordinates; its link opens OpenStreetMap at that position.", "{TC-07}", ""),
    ("TC-08", "FR-08, NFR-01", "Start a demo session, turn airplane mode on, wait for 'ALERT SENT', then turn airplane mode off.",
     "While offline: 'Alert queued - waiting for network'. Within 15 s after reconnection: 'Alert delivered', received once.", "{TC-08}", ""),
    ("TC-09", "FR-09", "(a) Tap I AM BACK before the deadline. (b) Tap I AM SAFE during the grace period. (c) Tap I AM SAFE after an alert.",
     "(a) Confirmation dialog, nothing sent. (b) One tap, alarm stops, nothing sent. (c) 'TurnBack: all clear' received.", "{TC-09}", ""),
    ("TC-10", "FR-10", "During the grace period tap EXTEND +30 MIN.",
     "Alarm stops, deadline is 30 minutes later, status is PROTECTED or TURN BACK. Button absent after an alert.", "{TC-10}", ""),
    ("TC-11", "FR-13, NFR-10", "Real mode: start a session, force-stop the app from Android settings, reopen it.",
     "The cockpit reappears with the same deadline.", "{TC-11}", ""),
    ("TC-12", "FR-11", "Open History after two sessions; tap one.",
     "Both sessions listed newest first with their outcome; details show GPS point count and farthest distance.", "{TC-12}", ""),
    ("TC-13", "FR-14", "Settings: choose a 5-minute grace period and start a demo session. Enter 'http://ntfy.sh' as server and tap Save.",
     "The alert leaves 5 session-minutes after the deadline. The http address is refused.", "{TC-13}", ""),
    ("TC-14", "FR-16", "Contacts, menu > Copy subscription link; paste in a browser.",
     "The pasted text is https://ntfy.sh/&lt;topic&gt;.", "{TC-14}", ""),
    ("TC-15", "FR-12", "Demo mode on, deadline +1 h, start and time the full cycle.",
     "PROTECTED, TURN BACK, GRACE and ALERT are all reached in under 90 s; a 'DEMO MODE' banner is visible.", "{TC-15}", ""),
]

# Filled from docs/tools/manual_results.py so that results are recorded, not assumed.
from manual_results import RESULTS  # noqa: E402

AUTO = [
    ("return_clock_test.dart", "15", "Haversine distance; rolling speed (default, average, clamp, window); detour factor and safety margin; performance (NFR-02); the five rules of the state machine, including the clock-only dead man's switch."),
    ("alert_and_outbox_test.dart", "8", "Content of the alert and all-clear messages; channel name rules; outbox keeps a message while offline, delivers it once the network is back, never twice."),
    ("session_controller_test.dart", "9", "Permission denied; origin from first fix; turn-back warning; full cycle grace - alarm - alert; check-in during grace; +30 min; offline alert then delivery; all-clear after alert; resume after restart."),
    ("settings_and_gateway_test.dart", "4", "HTTPS-only server validation (NFR-06); mapping of a message to the ntfy JSON contract."),
]


def build():
    icon = {"done": "<span class='ok'>Delivered</span>", "no": "<span class='ko'>Not delivered</span>"}
    comp = [(i, p, r, icon[STATUS[i][0]], STATUS[i][1]) for i, p, r, _, _ in FR]
    must = [i for i, p, *_ in FR if p == "Must"]
    should = [i for i, p, *_ in FR if p == "Should"]
    must_done = sum(STATUS[i][0] == "done" for i in must)
    should_done = sum(STATUS[i][0] == "done" for i in should)

    def res(tc):
        r, who = RESULTS.get(tc, ("TODO", ""))
        cls = "ok" if r == "PASS" else ("ko" if r == "FAIL" else "part")
        return f"<span class='{cls}'>{r}</span><br><span class='small'>{who}</span>"

    manual = [(t, f, s, e, res(t)) for t, f, s, e, _, _ in MANUAL]
    n_pass = sum(RESULTS.get(t[0], ("TODO",))[0] == "PASS" for t in MANUAL)

    return f"""
<section class="cover">
  <p class="kicker">CO3043 - Mobile Application Development - HCMUT</p>
  <img src='../logo.png' style='width:84px;margin-bottom:14px'><h1>TurnBack</h1>
  <p class="subtitle">Outdoor &amp; solo trip safety companion</p>
  <p class="subtitle2">Assignment 02 - Implementation Report</p>
  <table class="meta">
    <tr><td>Student</td><td>Louis MOREL - 2660035 (individual project)</td></tr>
    <tr><td>Instructor</td><td>Dr. Phan Tran Minh Khue</td></tr>
    <tr><td>Version</td><td>1.0 - 11 December 2026</td></tr>
    <tr><td>Repository</td><td>github.com/LumeriosNet/TurnBack</td></tr>
    <tr><td>Build</td><td>Android APK (release), Flutter 3.50 / Dart 3.14, tested on ASUS Zenfone 10 (Android 15)</td></tr>
  </table>
  <p class="note">This report is read against the Assignment 01 specification (same repository,
  <code>docs/A01-Specification.pdf</code>). It contains the completeness check, the change log against the spec,
  the test report, the build instructions and the declaration of AI use.</p>
</section>

<h2>1. Summary</h2>
<p>TurnBack is an Android application for people who go out alone. The user states when they will be back;
the phone continuously computes whether there is still time to return (<b>Return Clock</b>) and, if the user
does not check in after the deadline and a grace period, sends the last known position to an emergency contact
(<b>dead man's switch</b>).</p>
<ul>
  <li><b>{must_done} of {len(must)} Must-have</b> requirements delivered; <b>{should_done} of {len(should)} Should-have</b>.</li>
  <li>36 automated tests, all passing; {n_pass} of {len(MANUAL)} manual test cases executed and passed on a physical phone (section 6).</li>
  <li>Two Should-have requirements were <b>not</b> delivered; the reasons are in the change log (section 3).</li>
</ul>
{shots([("cockpit-active", "Protected"), ("cockpit-warning", "Turn back"), ("cockpit-grace", "Grace period"), ("cockpit-alert", "Alert sent")])}

<h2>2. Completeness against the specification</h2>
{table(["ID", "Priority", "Requirement", "Status", "Evidence"], comp, ["7%", "9%", "50%", "14%", "20%"])}

<h2>3. Change log against the specification</h2>
<h3>3.1 Requirements specified but not delivered</h3>
{table(["#", "Requirement", "What happened", "Why", "Consequence and mitigation"], [
    ("CL-01", "FR-17 Background tracking with the screen off (Should)",
     "Not implemented. The session runs only while the app is on screen; the screen is kept on.",
     "A foreground service moves the engine (GPS + one-second tick) out of the UI process into a second Dart isolate that talks to the UI by messages. That is a different runtime architecture, not an add-on. It also only proves its value on phones that kill background work (Xiaomi, Oppo, Samsung...), each with its own battery settings; I have one test phone. An untested background mode would give users a false sense of safety, which is worse than a clear rule.",
     "The rule 'keep TurnBack open' is stated on the launcher and in Settings. The battery cost of the lit screen is accepted for this release. The controller already depends only on ports, so the service can host it without changing the domain."),
    ("CL-02", "FR-18 Server-side dead man's switch (Should)",
     "Not implemented. The alert is sent by the phone at the end of the grace period.",
     "The design in A01 section 4.7 (ntfy scheduled delivery + cancellation) removes the need for a backend, but it introduces distributed-state problems that must be handled correctly before it can be trusted: an extension made offline cannot reach the server, so the scheduled alert would fire although the user is fine (false alarm); the phone alert and the server alert must not both be delivered; a check-in made offline must cancel the server alert later. Each case needs its own outbox operation and tests against the real server.",
     "This is the main limitation of the release and is stated in the app (Settings > Good to know). The outbox covers temporary loss of network. It is the first item of the roadmap."),
    ("CL-03", "FR-19, FR-20, FR-21 (Could)", "Not implemented, as announced in the specification.", "Out of the planned scope.", "None."),
], ["6%", "15%", "19%", "36%", "24%"])}

<h3>3.2 Design changes made during implementation</h3>
{table(["#", "Change", "Rationale"], [
    ("CL-04", "Warning colour changed from #B26A00 to #9A5B00.", "The first amber gave a 4.24:1 contrast with white text, below the 4.5:1 required by NFR-07. The new value gives 5.43:1."),
    ("CL-05", "The demo mode closes a simulated session when the app restarts instead of resuming it (FR-13 applies to real sessions).", "A session on an accelerated clock cannot be resumed on the real clock without producing a meaningless state."),
    ("CL-06", "Check-in asks for confirmation only before the deadline.", "In the grace period every second counts and one tap must be enough; before the deadline an accidental tap would silently remove the protection."),
    ("CL-07", "The map link is sent as two action buttons, 'Open link' and 'Copy link', instead of a click target plus an 'Open map' button.", "Found when reading alerts as the contact: for a click target the ntfy web app adds its own 'open link' and 'copy link' buttons, translated into the reader's language, next to our English 'Open map' - three buttons, two languages, two of them doing the same thing. Trade-off accepted: tapping the notification body no longer opens the map directly; the button does."),
    ("CL-08", "Application logo and adaptive launcher icon added.", "Not specified in A01; release polish using the existing palette (forest green, cream)."),
], ["6%", "44%", "50%"])}

<h3>3.3 Changes between the proposal presentation (13 November) and the A01 baseline</h3>
<p class="small">For transparency: the proposal slides were more ambitious than the specification finally written.</p>
{table(["Proposal", "A01 specification", "Reason"], [
    ("Foreground GPS service listed as Must", "Should (FR-17)", "See CL-01: too risky to promise without several test devices."),
    ("Point A to B mode presented as a second mode", "Could (FR-19)", "Doubles the decision logic and its tests without changing what the project demonstrates."),
    ("Battery level in the alert, 'last gasp' at 10 %", "Could (FR-21)", "Needs background execution to be meaningful."),
    ("'Under 4 % battery per hour'", "Removed", "Could not be measured rigorously; replaced by requirements that can be verified (NFR-08)."),
    ("Manual SOS button, arrival geofence (Should)", "Dropped / Could (FR-20)", "Scope control for an individual project."),
], ["34%", "24%", "42%"])}

<h2>4. Architecture compliance and code quality</h2>
<p>The code follows the three layers of A01 section 4.2:</p>
<pre>lib/
  main.dart                      app entry, loading / fatal-error states
  domain/                        pure Dart: no Flutter, SQLite or HTTP import
    models.dart                  entities and enums
    return_clock.dart            Haversine, rolling speed, Return Clock, state machine
    alert_factory.dart           alert, all-clear and test messages
    outbox_service.dart          offline queue logic
    ports.dart                   interfaces implemented by the data layer
  data/
    app_database.dart            SQLite schema
    sqlite_repositories.dart     repositories
    ntfy_gateway.dart            HTTPS + JSON alert channel
    device_services.dart         GPS, simulated GPS, clocks, alarm
  presentation/
    session_controller.dart      ViewModel of the session
    app_services.dart            composition root, settings and contacts models
    ui_common.dart               design tokens, shared widgets
    screens/                     launcher + cockpit, history, contacts, settings
test/                            36 unit tests + in-memory fakes</pre>
<ul>
  <li><b>Dependency rule verified</b>: no file in <code>lib/domain</code> imports Flutter, sqflite, http or geolocator
  (checked with <code>grep -r "package:" lib/domain</code>: no result).</li>
  <li><b>State management</b>: one source of truth per concern (<code>SessionController</code>, <code>AppSettings</code>,
  <code>ContactsModel</code>), observed with <code>ListenableBuilder</code>; persistent state lives in SQLite.</li>
  <li><b>Static analysis</b>: <code>flutter analyze</code> reports no issue with the default Flutter lint set.</li>
  <li><b>Git</b>: feature branches (<code>feat/domain-core</code>, <code>feat/data-layer</code>, <code>feat/ui</code>,
  <code>docs/deliverables</code>) merged into <code>main</code> with merge commits; one commit per coherent step.
  <b>Limit:</b> the implementation was concentrated in the last days before the deadline, so the history is short
  in time even though it is split by feature.</li>
</ul>

<h2>5. Data, integration and error handling</h2>
{table(["Concern", "Implementation"], [
    ("Real API integration", "Alerts are published to a real ntfy server over HTTPS (<code>NtfyGateway</code>); verified by reading the channel back."),
    ("Network loss", "Outbox table + retry every 15 s + manual Retry; 8 s timeout per request; delivery marked only on HTTP 2xx."),
    ("Input validation", "Contact name and channel name, server address (https only), deadline at least 5 minutes ahead."),
    ("Permission errors", "Three distinct cases (refused, refused permanently, location turned off), each with its message and the right settings shortcut."),
    ("Lifecycle", "Running session restored from SQLite at launch; database failure at start shows an error screen with Try again."),
], ["22%", "78%"])}

<h2>6. Test report</h2>
<h3>6.1 Automated tests</h3>
<p>Run with <code>flutter test</code>. Result on 11 December 2026: <b>36 tests, 36 passed</b>.</p>
{table(["File", "Tests", "What is verified"], AUTO, ["27%", "8%", "65%"])}
<h3>6.2 Manual test cases mapped to the acceptance criteria</h3>
<p>Device: ASUS Zenfone 10, Android 15, release APK. A result is PASS only if the case was really executed;
TODO means not executed yet; PARTIAL means some steps remain. Most cases were driven through <code>adb</code> and checked on screenshots and by reading the ntfy channel back.</p>
{table(["Case", "Req.", "Steps", "Expected result", "Result"], manual, ["7%", "9%", "36%", "36%", "12%"])}

<p><b>TC-08 in pictures</b> - the alert is produced while the phone is in airplane mode, waits in the outbox,
and is delivered once the network is back:</p>
{shots([("offline-queued", "Airplane mode: alert queued"), ("offline-delivered", "Network back: alert delivered")], width=170)}
<h3>6.3 Defect found by the manual tests</h3>
<p><b>History showed 0 GPS points (TC-12).</b> Sessions were saved with SQLite <code>INSERT OR REPLACE</code>, which
deletes the existing row before inserting the new one; because <code>track_points</code> uses
<code>ON DELETE CASCADE</code>, every status change silently erased the recorded track. The unit tests did not see
it because they use in-memory fakes instead of SQLite. Fixed by an UPDATE followed by an INSERT only when no row
was updated; TC-12 passed after the fix (95 points). Lesson: fakes test the logic, not the SQL - a repository
test on a real database is the missing layer of the test pyramid for this project.</p>

<h2>7. Security and performance</h2>
<ul>
  <li>No API key, token or password exists in the project, so none can leak from the repository.</li>
  <li>Permissions: INTERNET and foreground location only; location is requested at session start.</li>
  <li>The position leaves the phone only inside an alert, to a random channel name chosen on the device.</li>
  <li>HTTPS enforced for the alert server; Android blocks clear-text traffic by default as well.</li>
  <li>One Return Clock computation takes microseconds (1 000 runs in under 500 ms, automated test); the UI
  rebuilds once per second.</li>
  <li><b>Known weakness:</b> anyone who learns a channel name can read its alerts. A self-hosted ntfy server with
  access control would remove it; the server address is configurable for that purpose.</li>
</ul>

<h2>8. Build, installation and demo</h2>
<pre>git clone https://github.com/LumeriosNet/TurnBack.git
cd TurnBack
flutter pub get
flutter test                 # 36 tests
flutter build apk --release  # build/app/outputs/flutter-apk/app-release.apk
flutter install              # or: adb install &lt;apk&gt;</pre>
<p>Requirements: Flutter 3.50 (stable), Android SDK 36, JDK 17 or later. No configuration file, key or account
is needed. Details and troubleshooting are in <code>README.md</code>.</p>
<p><b>90-second demo script:</b> (1) Settings: demo mode on. (2) Contacts: show the contact, open its channel in
a browser. (3) Protection: Motorbike, +1 h, START. (4) About 26 s: amber TURN BACK. (5) 60 s: red, alarm.
(6) 75 s: ALERT SENT, the browser shows the alert; open the map. (7) I AM SAFE: all-clear arrives. (8) History.</p>

<h2>9. Use of AI tools</h2>
<p>AI assistance was used extensively and is declared here as required by the course rules. The split is
simple: <b>the design is the author's, the implementation was delegated</b>. The concept, the two mechanisms
(Return Clock and dead man's switch), the persona, the visual identity (palette, four tabs, 64 dp targets) and the
feature priorities were defined by the author and presented in class on 13 November 2026, before any code existed.
The application implements that design.</p>
{table(["Aspect", "How AI (Claude Code, Anthropic) was used", "What the author did"], [
    ("Concept and product design", "None for the concept. Later proposed simplifications and pointed out the main design flaw (phone-side alert).", "Invented the concept and its two mechanisms, wrote the proposal, defined the persona and the visual identity, decided the priorities and what to cut."),
    ("Architecture", "Proposed the layered MVVM structure and the port interfaces.", "Validated the structure against chapter 4 of the course; reviewed the trade-offs recorded in the change log."),
    ("Code and tests", "Wrote the Dart code and the unit tests.", "Did not write the code. Directed the work, tested the application on his phone, read the code to be able to explain it."),
    ("Documents", "Drafted the text and generated the diagrams from Python scripts in <code>docs/tools</code>.", "Reviewed and corrected the content."),
], ["18%", "42%", "40%"])}

<h2>10. Roadmap</h2>
<ol>
  <li>FR-18 server-armed alert with ntfy scheduled delivery, with the three offline cases of CL-02 tested.</li>
  <li>FR-17 foreground service, tested on at least three manufacturers.</li>
  <li>A user study (5 to 8 solo travellers) to validate the defaults of the Return Clock.</li>
</ol>
"""
