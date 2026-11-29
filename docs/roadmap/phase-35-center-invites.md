# Phase 35 — Joining a centre through a link

> Until now somebody joined a centre only when a coordinator typed their email
> into the team directory. A centre receiving volunteers at the door needed
> something faster that kept the same control: a link, or a QR printed on a
> poster, through which people ask to join and a coordinator lets them in.
> The backend built it (araguaney-org/araguaney#407 and #408); this phase is
> the coordinator's half on the phone.

---

## Decisions

- **The volunteer's half stays on the web.** The QR carries the public address
  (`/unirse?t=…`). Whoever scans it usually does not have the application yet,
  the sign-up sits behind the web's anti-bot check, and the confirmation
  arrives by email to a web page. A native form would call the API without
  that check, so there is none.
- **No duration is asked.** The owner decided a link lasts until somebody
  deactivates it. The backend accepts that only for links that require
  approval; a link that lets people in unseen lasts thirty days, and the sheet
  says so next to the switch.
- **Approval is on by default.** A link that turns into accounts with nobody
  looking is a decision somebody has to make on purpose.
- **The token is shown once.** The server keeps only a hash, so the screen
  after creating a link is where it is shared or printed, and it says so.
  Reactivating a deactivated link brings the same token back: whatever was
  printed works again.
- **Whoever joins through a link is a volunteer.** No role above that is
  reachable this way.
- **Access can be turned off and back on.** Coordination can deactivate and
  reactivate the volunteers of its centre; a national administration also the
  coordinators. Never oneself. Deactivating closes every open session. What a
  higher rank turned off, a lower one cannot turn on, and since a list does not
  say who did, the refusal is where it is explained.

## Tasks

| # | Task | Description | Complexity | Status |
|---|------|-------------|------------|--------|
| 1 | The contract | Snapshot refreshed twice from the deployed API, client regenerated. | 🟢 Low | ✅ Done |
| 2 | Making a link | Name and use limit, both optional; approval switch; no duration. | 🟠 Medium | ✅ Done |
| 3 | Showing it once | QR on white, the address, share through the system sheet, copy. | 🟠 Medium | ✅ Done |
| 4 | The list of links | State, uses, approval, expiry when there is one; deactivate and reactivate. | 🟠 Medium | ✅ Done |
| 5 | Who asks to join | Confirmed requests first, approve or reject, the team refreshed after approving. | 🟠 Medium | ✅ Done |
| 6 | Access of a member | Deactivate and reactivate from the team directory, within the server's rank rules. | 🟠 Medium | ✅ Done |
| 7 | Words for the refusals | Nine new codes worded in Spanish, English and Portuguese. | 🟢 Low | ✅ Done |
| 8 | Verify on a device | A printed QR scanned by a phone without the application, the request approved from another. | 🟠 Medium | ⬜ Pending |
