"""Results of the manual test cases. Only cases that were really executed are PASS.

Device: ASUS Zenfone 10 (Android 15), release APK, 11 December 2026.
"adb" = executed on the phone through adb input events, checked on screenshots and by
reading the ntfy channel back. "author" = executed by hand by the author.
"""

RESULTS = {
    "TC-01": ("PASS", "adb, 00:38"),
    "TC-02": ("PASS", "adb, message read back on ntfy"),
    "TC-03": ("PARTIAL", "refusal path passed (adb); 'allow' path to be run by the author"),
    "TC-04": ("PASS", "adb, demo session"),
    "TC-05": ("PASS", "adb (screen); vibration to be confirmed by hand"),
    "TC-06": ("PASS", "adb (screen, nothing on channel); alarm sound to be confirmed by hand"),
    "TC-07": ("PASS", "adb, alert read back on ntfy with map link"),
    "TC-08": ("TODO", "covered by unit tests only"),
    "TC-09": ("PASS", "adb, three variants"),
    "TC-10": ("PASS", "adb, deadline 01:44 to 02:14"),
    "TC-11": ("TODO", "real mode, needs the location permission"),
    "TC-12": ("PASS", "adb, 3 sessions, 95 GPS points"),
    "TC-13": ("TODO", ""),
    "TC-14": ("TODO", ""),
    "TC-15": ("PASS", "adb, alert at 83 s"),
}
