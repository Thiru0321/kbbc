# WTLC Patron App – Release Notes V1.0.0 B3

**Release:** V1.0.0 B3  
**Based on:** V1.0.0 B2 issues retested and resolved in B3  
**Document date:** 3 February 2026  

---

## Summary

This release addresses multiple issues reported during V1.0.0 B2 testing and retested in V1.0.0 B3. The following items have been **resolved** and are included in this build.

---

## Resolved Issues

### 1. Home – My Rewards title formatting  
**Task ID:** 35928411  

- **Issue:** On Home → My Rewards, the title was shown in full caps (“MY REWARDS”) instead of initial caps (“My Rewards”) as in the mockup.  
- **Resolution:** Title now displays in initial caps (“My Rewards”) on the Home page widget.

---

### 2. More → Functions → Weddings – HTML page layout  
**Task ID:** 35928539  

- **Issue:** On More → Functions → Weddings, the “WEDDING” text and top header blue banner were touching; text appeared chopped.  
- **Resolution:** Layout adjusted so the heading no longer touches the header bar.

---

### 3. Offline pull-to-refresh – Error dialog title  
**Task ID:** 35928548  

- **Issue:** With no internet, pull-to-refresh on What’s On showed an error box titled “wtlc” instead of the full app name.  
- **Resolution:** Error message box title now shows “West Tamworth Leagues Club” consistently.

---

### 4. Home – Giftshop widget and list (partial)  
**Task ID:** 35933334  

- **Issue:** Giftshop widget on Home showed a cut preview image in the square box; list view showed cut image and wrong default app logo; outline border not filled correctly.  
- **Resolution:** Default app logo issue fixed; outline border (Issue 4) resolved. Other Giftshop items may be tracked separately.

---

### 5. Play to Win – Pick A Box – 502 and behaviour  
**Task ID:** 35933683  

- **Issue:** After playing Pick A Box, the game reward popup did not show for a long time and the game UI did not dismiss; 502 PMGWID calls were observed.  
- **Resolution:** 502 command calls resolved; backend/command handling corrected so the flow completes as expected.

---

### 6. Claim Success and Perform Action popups – Design and colours  
**Task ID:** 35933676  

- **Issue:** Claim Success and Perform Action (e.g. claimed eTicket) popups had description text in grey and did not match mockup (e.g. button background, close icon).  
- **Resolution:** Popup design and colours updated; description text now uses black as per mockup.

---

### 7. Profile – Log Out button and RXPatronProfileLock DAF  
**Task ID:** 35934182  

- **Issue:** With DAF “RXPatronProfileLock” turned OFF, the Profile page still showed the Log Out button; with it ON, Log Out disappeared. Behaviour was reversed.  
- **Resolution:** DAF behaviour corrected: Log Out is hidden when RXPatronProfileLock is ON and shown when it is OFF.

---

### 8. Learning – “Try as Guest” navigation  
**Task ID:** 35933445  

- **Issue:** From Learning pages, tapping “Try as Guest” took the user to the Home page instead of the Guest registration page.  
- **Resolution:** “Try as Guest” now correctly navigates to the Guest registration page.

---

### 9. Push notification – Message box and buttons  
**Task ID:** 35933781  

- **Issue:** After opening a PURL from a push and closing the HTML page, the original message box (OK/Cancel) reappeared; tapping “Cancel” did not dismiss the message box.  
- **Resolution:** Issue 1 (message box reappearing after closing PURL) and Issue 2 (Cancel not closing the box) are resolved. Issue 3 (notifications list) is tracked as server-side.

---

### 10. Member/Guest registration – Register button after validation  
**Task ID:** 35928549  

- **Issue:** If the user tapped Register with no data, saw the validation alert and tapped OK, then filled the form and tapped Register again, nothing happened (same on Guest registration).  
- **Resolution:** Validation flow fixed; an alternative in-app popup is used for validation errors so the form remains usable and Register works after correcting the data.

---

### 11. List view pages – Border outline (default/no preview image)  
**Task ID:** 35933481  

- **Issue:** On list views (What’s On, Giftshop, About Us, etc.), when an item had no preview image and the default app image was shown, the rectangular border (e.g. top corners) was not filled properly.  
- **Resolution:** Border outline is now drawn correctly for all list items, including those with default image.

---

### 12. Home – Widget square box borders (My Rewards, Play to Win, Giftshop)  
**Task ID:** 35933596  

- **Issue:** On Home, the square box borders for My Rewards, Play to Win, and Giftshop tiles were not filled properly.  
- **Resolution:** Square box outline borders now render correctly for these widgets.

---

### 13. More menu – Pull to refresh (502 and offline error)  
**Task ID:** 35941373  

- **Issue:** Pull to refresh on More with internet triggered a 502 PMGWID; with no internet, only a loading state was shown and no error message was displayed.  
- **Resolution:** 502 on refresh resolved; when offline, pull to refresh now shows the appropriate “Network/Communication Failure…” error message.

---

### 14. List view – Offline behaviour (e.g. Giftshop, Dining)  
**Task ID:** 35941380  

- **Issue:** After visiting list view pages with internet, turning off internet and opening the same list (e.g. Giftshop, Dining) showed only a shimmer with no content or error.  
- **Resolution:** Previously visited list view pages now show cached content when offline; unvisited pages show the network error message when opened without internet.

---

### 15. HTML content – First open without internet  
**Task ID:** 35941442  

- **Issue:** Opening an HTML promotion page for the first time with no internet showed a blank/white screen with “null” text instead of a clear error.  
- **Resolution:** A proper “Network/Communication Failure…” (or equivalent) error message is now shown when opening an HTML page without internet for the first time.

---

### 16. Game popup – “You’ve Won” / “Chance to Play” text  
**Task ID:** 35941644  

- **Issue:** After the 160 command call, the attendance game popup had “You’ve Won” and “Chance to Play” in grey and font size too small compared to mockup.  
- **Resolution:** Text colour and font size updated to match the mockup.

---

## Notes

- **Mockup / product:** Some items (e.g. Edit Profile labels, Sharelink, Play to Win title “Games” vs “Play to Win”, game name/description) are marked as “Mockup need to update” or “need to update mockup” and are not counted as app defects in this release.  
- **Not in this release:** Deeplink/What’s On list view when app in background (#21), cold start deeplinks (#27), Points Transfer popup (#17), Communication Preferences (#18), and a few others remain in progress or deferred.  
- **Server-side:** Push notification list behaviour (Issue 3 of #14) is tracked as a server-side fix.

---

## Reference

- Source: `wtlc/docs/WTLC_V1.0.0 B2_ISSUES_30 Jan 2026.xlsx/V1.0.0B3.html`  
- Issues originally reported in iOS V1.0.0 B2 and retested in iOS V1.0.0 B3.
