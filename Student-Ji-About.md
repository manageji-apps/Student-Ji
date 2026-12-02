![Student Ji logo](Student-Ji-logo.png)

# Student Ji

**Student Information System (SIS)**

Keeps one complete, reliable record for every student from admission to leaving.

Student Ji runs on **Android phones** and **Windows PCs**, keeps working **without internet**, and shares your organisation's data safely between everyone who uses it.

---

## Who is it for?

Everyone in your organisation gets a role, and sees only what that role needs.

| Role | What they can do |
|---|---|
| **Organisation Admin** | Everything: students, records, certificates, users and reports. |
| **Registrar** | Creates and corrects student records, academic records and certificate requests. |
| **Teacher** | Views students, enters remarks, marks, attendance summaries and incidents. |
| **Principal** | Reports, approvals, issues certificates. |
| **Student / Parent** | Own profile, results, attendance summary and certificates. |

---

## What you can manage

Student Ji has 5 main areas:

- **Students**
- **Academic records**
- **Attendance summary**
- **Discipline and health**
- **Certificates**

### Students

**You record:** Student name, Student ID, Photo link, Date of birth, Gender, Class / programme, Academic year, Admission date, Parent / guardian, Parent mobile (parent logs in with this), Student mobile, Address, Blood group, Medical notes, Emergency contact, Documents received and 3 more.
- **Gender:** Male / Female / Other
- **All documents verified:** Yes / No
- **Guardian consent recorded:** Yes / No
- **Status:** Active / Promoted / Transferred / Left
- **Colour-coded rows:** light red when overdue or expired, orange when due soon, green when fine.
- **Shows what belongs to it:** academic record, attendance summary, incidents, certificates, on the same screen.

### Academic records

**You record:** Student, Academic year, Class / programme, Subjects, Marks obtained, Maximum marks, Percentage, Grade, Promotion, Teacher remarks.
- **Promotion:** Pending / Promoted / Detained
- **Linked to:** student, so you pick them from a list instead of retyping.
- **Colour-coded rows:** light red when overdue or expired, orange when due soon, green when fine.
- **One-tap action:** “Promote”. Available to: Organisation Admin, Registrar, Principal.

### Attendance summary

**You record:** Student, Month / term, Working days, Days present, Days absent, Attendance %.
- **Linked to:** student, so you pick them from a list instead of retyping.
- **Colour-coded rows:** light red when overdue or expired, orange when due soon, green when fine.

### Discipline and health

**You record:** Student, Date, Type, Severity, What happened, Action taken.
- **Type:** Discipline / Health / Achievement / Other
- **Severity:** Low / Medium / High
- **Linked to:** student, so you pick them from a list instead of retyping.
- **Colour-coded rows:** light red when overdue or expired, orange when due soon, green when fine.

### Certificates

**You record:** Student, Type, Requested on, Purpose, Status, Issue number, Issued on.
- **Type:** Bonafide certificate / Transfer certificate / Character certificate
- **Status:** Requested / Verified / Issued / Rejected
- **Linked to:** student, so you pick them from a list instead of retyping.
- **Numbered automatically:** CRT-yyyy-nnn.
- **Colour-coded rows:** light red when overdue or expired, orange when due soon, green when fine.
- **One-tap actions:** “Verify”, “Reject”. Available to: Registrar.
- **One-tap action:** “Issue”. Available to: Principal.

### Highlights

Beyond simple record keeping, Student Ji includes:

- Student profile (guardians, medical, documents, consent).
- Academic record with percentage and promotion.
- Attendance summary with low-attendance alert.
- Discipline / health notes (staff only).
- Certificates with issue numbers.

---

## Alerts that tell you what needs attention

Rows are colour-coded, and an alerts screen lists everything that needs attention. It is worked out on your own device, so it works offline too.

- 🔴 **Light red**: Record incomplete / overdue. Mandatory details or documents missing past the deadline.
- 🟠 **Orange**: Update due. Documents expiring or review due within the alert period.
- 🟢 **Green**: Complete. All details verified.

---

## Dashboard, search and reports

- **Dashboard:** the figures that matter at a glance, items that need attention, and shortcuts to every area.
- **Search:** one search box across everything you are allowed to see.
- **7 ready-made reports:**

  - Student list
  - Incomplete records
  - Academic records
  - Attendance summary
  - Low attendance
  - Discipline and health notes
  - Certificates issued

  Choose a report and a period, view it on screen, or download it as **Excel, PDF or CSV**.

---

## Who can see and change what

*Edit* means the role can add and change records; *View* means read-only.

| Module | Organisation Admin | Registrar | Teacher | Principal | Student / Parent |
|---|---|---|---|---|---|
| Students | Edit | Edit | View | View | View |
| Academic records | Edit | Edit | Edit | View | View |
| Attendance summary | Edit | Edit | Edit | View | View |
| Discipline and health | Edit | Edit | Edit | Edit | – |
| Certificates | Edit | – | – | View | Edit |

People can be assigned to specific campuses, and then see only the records of the campuses they belong to. This is checked on the device **and again** in the organisation's shared sheet, so hiding a screen is never the only protection.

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

- Photo upload
- Parent messaging
- Bulk year-end promotion

---

## Frequently asked questions

**Do we need internet to use Student Ji?**  
No. Everything works offline. Internet is only needed to share changes between devices.

**Where is our data stored?**  
On each device, and in a Google Sheet that belongs to your organisation. We do not keep your data on our servers.

**Can several people use it at once?**  
Yes. Each person is approved by the administrator and given a role. Changes are shared when devices connect.

**What if someone leaves the organisation?**  
The administrator disables the account, and can sign that person out of every device.

**We have more than one campus. Can each see its own records?**  
Yes. Assign people to a campus and they see only that campus's records.

**Can I take my data out?**  
Yes. Every report can be downloaded as Excel, PDF or CSV, and encrypted backups can be created at any time.

**Is there an iPhone version?**  
Not yet. Today there are Android and Windows apps.
