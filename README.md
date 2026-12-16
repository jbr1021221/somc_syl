# SOMC Planner

Offline MBBS lesson planner for **Sylhet MAG Osmani Medical College** (Academic Calendar & Lesson Planner 2026, Phases I–IV).
Shows, for any day or week, that day's/week's syllabus, class tests (Item / Card Final / Term exams), holidays and short topic descriptions.
Design: Stitch "SOMC Planner Design System" (teal + maroon, Poppins/Inter, light + dark).

## Run it

```bash
cd somc_planner
flutter create . --platforms=android,ios   # generates the android/ ios/ folders once
flutter pub get
flutter run
```

Requires Flutter 3.22+ (Dart 3.4+). No backend, no network: data and fonts are bundled.

## Screens
Select phase → **Today** (date strip, exam alert, schedule, this week's topics) · **Week** (week picker, day-by-day) ·
**Subjects** (progress, syllabus by quarter/week, Lecture / Tutorial / Dissection / Histology / Info tabs) ·
**Exams** (filters, countdown, past) · **Calendar** (month grid with class/exam/holiday dots) · Day detail · Search · Settings.

## Data
`assets/data/phase{1-4}.json` were extracted from the four planner PDFs with `tools/build_data.py`
(pdfplumber; paths inside the script point at the original upload folder, edit them to re-run).

Each class has `subject, kind, week, dow, time, title, desc, topics`. Weeks 53+ are the planner's "Next Year" weeks.

### Dates
The PDFs number weeks 1–52 and only give dates for holidays, so **Week 1 starts Sat 27 Dec 2025**
(calibrated so Thu 1 Jan 2026, the first Phase IV integrated class, is in Week 1).
Holiday dates from the PDF always override the week grid. Change Week 1 in *Settings → Calendar*.

### Day-level accuracy
* Topics map to a weekday only when the PDF's weekly slots and topics line up (1 topic per slot, or one topic repeated across slots).
  Other weeks show as "This week's topics". Chunked assignments are flagged as approximate in the detail sheet.
* Anatomy "Day 1–5" classes are placed Sat–Wed in order.
# somc_syl
