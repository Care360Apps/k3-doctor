# Care360 Plus — clinician-first design candidate, 24 Dec 2026

Separate review branch based on Plus main `5f8e2a8ccaa8d1b2f1e268dc3b4a7a2f4cfb77aa`. **Not** production acceptance. The assessment is grounded in the actual Flutter widget tree, existing guarded callbacks, brand art and checked-in component tests, not a rendered-device session.

## Critical assessment

The app already has an appropriate clinical petrol/teal palette and functional navigation components. Existing dashboard recovery and server-confirmation protections must remain untouched. The most important visual deficiency is the sequence of tasks.

| Observed source evidence | Clinical workflow impact | Design treatment in candidate |
|---|---|---|
| `login_home.dart` put training, professional-services and practice cards ahead of account verification, retry and appointment data. | A clinician has to parse unrelated feature promotion before status and actionable consultation work. | Keep profile/approval/recovery first; quick clinical workspace and appointment lists next; role-gated practice and training/services after the clinical queue. Existing predicates, routes, status values and callbacks preserved. |
| Verified empty state was a picture occupying 60% of viewport, not clear text; pending empty and failure can look similarly blank. | Wasted space and uncertainty about whether appointment read completed. | Compact, readable **verified-only** empty state, explicit loading copy and spinner, existing retry callback in a narrow-screen-safe stacked surface. Empty remains guarded by both verified API results and neither in flight; no synthetic counts. |
| Fixed 5.8%-screen search field, low opacity hint and a single non-flexible screen title. | Narrow displays and text scaling can clip search/title and remove the affordance. | Flexible title with preserved accessible text, minimum height instead of proportional search size, readable hint, directional text alignment and labeled drawer action. |
| Hero used small, hardcoded English copy and all tool tiles used the same bulky gradient. | Brand/date task overhead; primary controls not locale-sensitive. | Clinician-first compact hero with bundled art only if sufficient width/scale, translated neutral labels, responsive natural-height action tile with one callback each, visible focus/pressed cue and restrained surface borders. |

## Visual language

Align Patient and Plus to calm deep petrol `#123E4D`, restrained teal `#08766E`, mint icon surfaces and white clinical cards. Calculated normal-text contrast on white: ink 11.53:1, muted `#405E66` 6.97:1, accent 5.49:1. These calculated pairs are not a certification of every screen. Prefer clear operational hierarchy to decorative cards or excessive glass effects.

## Remaining design acceptance, separate from signing

- Test exact app with clinician synthetic accounts on supported Android device(s): narrow screen, text scale 1x/1.6x/2x, screen reader/focus, Arabic RTL, keyboard/search, reconnect, rotation/background/resume, loading versus failure versus verified empty/retained last known appointments, doctor/provider role separation, accepted/cancelled bookings and permission prompts.
- Appointment detail/cards, status badges, schedule, prescriptions/reports and settings/drawer still contain legacy density, percentage-sized text and fixed-height content. These should migrate to the shared component language across future reviewed changes, not redesign clinical content or invent clinical functionality. Keep sensitive content and payment/consultation operations unchanged.
- Hausa, Igbo, Yoruba, French and Arabic neutral new UI copy is draft translation requiring native visual and language QA, not clinical/legal signoff. Other existing untranslated labels remain separate.
- Current branch adds UI/widget and source-order regressions and preserves authenticated role, subscription, retry and verified-result guards. No dependency, package ID, signing material/workflow, new permissions, endpoint, backend or publishing changes. CI and connected device evidence required. Separate from urgent signed AAB source.

