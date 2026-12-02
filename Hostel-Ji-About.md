![Hostel Ji logo](Hostel-Ji-logo.png)

# Hostel Ji

**Hostel Management and Booking System**

Manages hostel rooms, residents, bookings, fees, mess and visitors - for student hostels and short-stay hostel booking.

Hostel Ji runs on **Android phones** and **Windows PCs**, keeps working **without internet**, and shares your organisation's data safely between everyone who uses it.

---

## Who is it for?

Everyone in your organisation gets a role, and sees only what that role needs.

| Role | What they can do |
|---|---|
| **Organisation Admin** | Everything: rooms, residents, fees, mess, out-passes, complaints, users and reports. |
| **Warden** | Rooms, admissions, check-in / out, out-pass approval, discipline, complaints, reports. |
| **Accountant** | Rent, mess charges, receipts, deposits and dues. |
| **Mess Manager** | Mess bills and meal days. |
| **Security** | Gate: visitor log, out and in times. |
| **Resident / Guardian** | Own room, fees, out-pass requests and complaints. |

---

## What you can manage

Hostel Ji has 8 main areas:

- **Rooms and beds**
- **Residents and bookings**
- **Rent and deposits**
- **Mess bills**
- **Out-passes and leave**
- **Visitor log**
- **Complaints and maintenance**
- **Discipline**

### Rooms and beds

**You record:** Block, Floor, Room number, Type, Beds, Monthly rent per bed, Status.
- **Type:** Single / Double / Triple / Dormitory
- **Status:** Available / Full / Maintenance
- **Colour-coded rows:** light red when overdue or expired, orange when due soon, green when fine.
- **Shows what belongs to it:** residents, complaints, on the same screen.

### Residents and bookings

**You record:** Name, Resident mobile (logs in with this), Guardian, Guardian mobile, ID proof, Room, Check-in date, Check-out date, Deposit, Status.
- **Status:** Booked / Resident / Checked out / Cancelled
- **Linked to:** room, so you pick them from a list instead of retyping.
- **Colour-coded rows:** light red when overdue or expired, orange when due soon, green when fine.
- **Shows what belongs to it:** rent and fees, out-passes, discipline, mess bills, on the same screen.
- **One-tap actions:** “Check in”, “Check out”. Available to: Organisation Admin, Warden.

### Rent and deposits

**You record:** Resident, Type, For month, Amount, Due date, Paid on, Payment mode, Status, Notes.
- **Type:** Monthly rent / Deposit / Admission fee / Other
- **Payment mode:** Cash / UPI / Bank transfer / Card / Other
- **Status:** Due / Paid / Waived
- **Linked to:** resident, so you pick them from a list instead of retyping.
- **Numbered automatically:** HST-yyyy-nnn.
- **Colour-coded rows:** light red when overdue or expired, orange when due soon, green when fine.
- **One-tap action:** “Collect”. Available to: Organisation Admin, Warden, Accountant.
- **One-tap action:** “Waive”. Available to: Organisation Admin, Warden.

### Mess bills

**You record:** Resident, Month, Meal days, Rate per day, Extras, Bill amount, Status, Paid on.
- **Status:** Due / Paid / Waived
- **Linked to:** resident, so you pick them from a list instead of retyping.
- **Colour-coded rows:** light red when overdue or expired, orange when due soon, green when fine.
- **One-tap action:** “Collect”. Available to: Organisation Admin, Warden, Accountant.

### Out-passes and leave

**You record:** Resident, Reason / destination, Going out on, Out time, Expected back (date), Returned at, Returned on, Status.
- **Status:** Requested / Approved / Out / Returned / Rejected
- **Linked to:** resident, so you pick them from a list instead of retyping.
- **Colour-coded rows:** light red when overdue or expired, orange when due soon, green when fine.
- **One-tap actions:** “Approve”, “Reject”. Available to: Organisation Admin, Warden.
- **One-tap actions:** “Went out”, “Returned”. Available to: Organisation Admin, Warden, Security.

### Visitor log

**You record:** Visitor name, Visiting, Relation, In (filled for you), Out (filled when checked out), ID checked.
- **Linked to:** resident, so you pick them from a list instead of retyping.
- **Colour-coded rows:** light red when overdue or expired, orange when due soon, green when fine.
- **One-tap action:** “Check out”. Available to: Organisation Admin, Warden, Security.

### Complaints and maintenance

**You record:** Complaint, Room, Resident, Details, Raised on, Assigned to, Status, Resolved on.
- **Status:** Open / Assigned / Resolved / Closed
- **Linked to:** room, resident, so you pick them from a list instead of retyping.
- **Colour-coded rows:** light red when overdue or expired, orange when due soon, green when fine.
- **One-tap actions:** “Assign”, “Resolve”. Available to: Organisation Admin, Warden.

### Discipline

**You record:** Resident, Date, Type, Incident, Action taken.
- **Type:** Rule violation / Damage / Noise / Other
- **Linked to:** resident, so you pick them from a list instead of retyping.
- **Colour-coded rows:** light red when overdue or expired, orange when due soon, green when fine.

### Highlights

Beyond simple record keeping, Hostel Ji includes:

- Rooms and beds with automatic occupancy (no free bed / room under maintenance refused).
- Residents and bookings with check-in / out.
- Rent and deposits with receipts and dues.
- Mess bills (days x rate + extras).
- Out-passes with warden approval and late-return alert.
- Visitor log.
- Complaints.
- Discipline.

---

## Alerts that tell you what needs attention

Rows are colour-coded, and an alerts screen lists everything that needs attention. It is worked out on your own device, so it works offline too.

- 🔴 **Light red**: Overdue / not returned. Rent unpaid or resident late for return.
- 🟠 **Orange**: Due soon. Rent due or booking ending within the alert period.
- 🟢 **Green**: Paid / in order. Rent paid and returned on time.

---

## Dashboard, search and reports

- **Dashboard:** the figures that matter at a glance, items that need attention, and shortcuts to every area.
- **Search:** one search box across everything you are allowed to see.
- **8 ready-made reports:**

  - Occupancy
  - Check-ins and check-outs
  - Rent and fee dues
  - Rent collected
  - Mess summary
  - Out-passes
  - Complaints status
  - Discipline

  Choose a report and a period, view it on screen, or download it as **Excel, PDF or CSV**.

---

## Who can see and change what

*Edit* means the role can add and change records; *View* means read-only.

| Module | Organisation Admin | Warden | Accountant | Mess Manager | Security | Resident / Guardian |
|---|---|---|---|---|---|---|
| Rooms and beds | Edit | Edit | View | View | View | View |
| Residents and bookings | Edit | Edit | View | View | View | View |
| Rent and deposits | Edit | Edit | Edit | View | – | View |
| Mess bills | Edit | Edit | Edit | Edit | – | View |
| Out-passes and leave | Edit | Edit | View | View | Edit | Edit |
| Visitor log | Edit | Edit | View | View | Edit | – |
| Complaints and maintenance | Edit | Edit | View | View | View | Edit |
| Discipline | Edit | Edit | – | – | – | – |

People can be assigned to specific hostels, and then see only the records of the hostels they belong to. This is checked on the device **and again** in the organisation's shared sheet, so hiding a screen is never the only protection.

---

## Works without internet

Every phone and PC keeps its own copy of your data. You can add and change records anywhere, with or without a connection. When the internet is available, the app shares changes with your organisation's **own Google Sheet**, which holds the shared copy. There is no other server and no subscription server to depend on.

If two people change the same record at the same time, the app shows both versions **side by side** and lets you choose which to keep. Nothing is overwritten silently.

---

## Signing in (no passwords to remember)

1. **The administrator sets up the organisation once.** Choose *I am the admin*, enter your mobile number, name and organisation name, and connect the organisation's own Google Sheet by pasting a small script (an in-app guide walks you through it, with a *Copy script* button). The organisation is created and an **invite code** is shown.
2. **Each team member asks for access.** Choose *I am a user*, enter your mobile number, name and the invite code, and tap *Request access*.
3. **The administrator approves** the request under *Users & roles* and gives the person one or more roles.
4. From then on the app **opens straight in**. Each approved device keeps its own secret key; the shared sheet stores only a fingerprint of it.

The administrator can approve or reject requests, change roles, disable a person who has left, sign everyone out of every device, and recover the organisation on a new phone or PC with the admin key.

---

## Backup, history and your data

- **Password-protected backups:** create an encrypted backup of everything on your device, store it wherever you like, and check that it can be restored.
- **Change history:** an audit log records who changed what, and when.
- **Your own logo and organisation name:** the administrator can set them in the app.
- **Your data is yours:** it lives on your devices and in your own Google Sheet.

---

## Where things stand today

The **Android app** and the **Windows app** are both built (27 Nov 2026) and have passed our automated checks of the screens, forms, reports and business rules, and of the permission rules in the shared sheet.

**What this means for you**

- The Android app is a ready-to-install file and the Windows app is a ready-to-run folder. Neither is in the Google Play Store or the Microsoft Store yet.
- We have not yet tried them on real devices in the field. If you would like to pilot it with your team, contact us.

**Not included yet**

- Meal attendance per day
- Photo of ID
- Deposit refund workflow

---

## Frequently asked questions

**Do we need internet to use Hostel Ji?**  
No. Everything works offline. Internet is only needed to share changes between devices.

**Where is our data stored?**  
On each device, and in a Google Sheet that belongs to your organisation. We do not keep your data on our servers.

**Can several people use it at once?**  
Yes. Each person is approved by the administrator and given a role. Changes are shared when devices connect.

**What if someone leaves the organisation?**  
The administrator disables the account, and can sign that person out of every device.

**We have more than one hostel. Can each see its own records?**  
Yes. Assign people to a hostel and they see only that hostel's records.

**Can I take my data out?**  
Yes. Every report can be downloaded as Excel, PDF or CSV, and encrypted backups can be created at any time.

**Is there an iPhone version?**  
Not yet. Today there are Android and Windows apps.
