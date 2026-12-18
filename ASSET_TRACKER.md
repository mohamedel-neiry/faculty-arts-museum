# ASSET_TRACKER

> Status: **initial state — no media supplied, nothing imported into Firebase yet.** Until the dashboard exists this file is the tracker of record. Once Phase 5 is complete, the dashboard computes the same columns live from Firestore and this file is updated from it after every delivery.
> Related: [MASTER_PROJECT_SPECIFICATION.md](MASTER_PROJECT_SPECIFICATION.md) §9 · [PROJECT_ARCHITECTURE.md](PROJECT_ARCHITECTURE.md) §5

## 1. How deliveries are handled

Assets arrive artifact by artifact (photographs, Arabic audio, English audio, English text, logo/identity). For every delivery:

1. **Identify the artifact** by its permanent ID (`ART-NNNN`). If a file is named by museum number or Arabic name, it is matched to the ID using this table and the match is confirmed with you when there is any doubt.
2. **Update only that artifact's row** (and the totals). Other rows and existing media are not touched.
3. **Never replace existing media without your confirmation.** A replacement keeps the previous file until you approve its removal.
4. Add a line to the change log (§5).

**Status codes:** `—` not received · `rcv` received, not yet reviewed · `ok` reviewed/approved and attached · `n/a` deliberately not applicable (reason in Notes).

**Information status:** `extracted` = verbatim Arabic from the PDF, unreviewed (current state of all 21) · `imported` = loaded into Firestore and verified against the seed · `reviewed` = you have checked the record and its flagged items.

**QR status:** `—` not generated · `gen` generated for the permanent URL · `printed` printed/installed. QR codes are generated only after the permanent public domain is fixed (specification decision D4), because a printed code cannot be changed.

**Publication:** `not imported` · `draft` · `published` · `unpublished`.

**File naming (preferred, not required):** by permanent ID — `ART-0001_image-01.jpg`, `ART-0001_image-02.jpg`, `ART-0001_audio-ar.mp3`, `ART-0001_audio-en.mp3`. Audio is MP3 (specification §7). Image formats: JPEG, PNG or WebP.

## 2. Per-artifact tracker

| ID | Working id | PDF page | Name (Arabic, as in the PDF) | Information | Images received | Primary image | Audio AR | Audio EN | English text | QR | Publication | Open flagged items | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| ART-0001 | a01 | 2 | ⁧كاعبر (شيخ البلد)⁩ | extracted | 0 | — | — | — | — | — | not imported | 0 (+1 info) |  |
| ART-0002 | a02 | 3 | ⁧مومياء لقطة محنطه⁩ | extracted | 0 | — | — | — | — | — | not imported | 3 (+1 info) |  |
| ART-0003 | a03 | 4 | ⁧المعبود سيرابيس⁩ | extracted | 0 | — | — | — | — | — | not imported | 2 (+2 info) |  |
| ART-0004 | a04 | 5 | ⁧تمثال خشبي مذهب للملك توت عنخ امون⁩ | extracted | 0 | — | — | — | — | — | not imported | 3 |  |
| ART-0005 | a05 | 6 | ⁧رأس تمثال للملك أخناتون⁩ | extracted | 0 | — | — | — | — | — | not imported | 2 (+2 info) |  |
| ART-0006 | a06 | 7 | ⁧الكاتب المصري⁩ | extracted | 0 | — | — | — | — | — | not imported | 1 (+1 info) |  |
| ART-0007 | a07 | 8 | ⁧تمثال للإله أوزيريس⁩ | extracted | 0 | — | — | — | — | — | not imported | 3 |  |
| ART-0008 | a08 | 9 | ⁧تمثال الإلهة ايزيس⁩ | extracted | 0 | — | — | — | — | — | not imported | 0 (+1 info) |  |
| ART-0009 | a09 | 10 | ⁧تحتمس الثالث⁩ | extracted | 0 | — | — | — | — | — | not imported | 3 |  |
| ART-0010 | a10 | 11 | ⁧تمثال رو⁩ | extracted | 0 | — | — | — | — | — | not imported | 2 (+1 info) |  |
| ART-0011 | a11 | 12 | ⁧لوحة حجر رشيد⁩ | extracted | 0 | — | — | — | — | — | not imported | 0 (+3 info) |  |
| ART-0012 | a12 | 13 | ⁧رأس للمعبودة حتحور⁩ | extracted | 0 | — | — | — | — | — | not imported | 2 (+1 info) |  |
| ART-0013 | a13 | 14 | ⁧تمثال للإله حورس يحمي الملك⁩ | extracted | 0 | — | — | — | — | — | not imported | 2 (+2 info) |  |
| ART-0014 | a14 | 15 | ⁧تمثال الكاهن رع نفر⁩ | extracted | 0 | — | — | — | — | — | not imported | 1 (+1 info) |  |
| ART-0015 | a15 | 16 | ⁧تمثال الإلهة سرقت⁩ | extracted | 0 | — | — | — | — | — | not imported | 1 (+1 info) |  |
| ART-0016 | a16 | 17 | ⁧تمثال الالهة تاورت⁩ | extracted | 0 | — | — | — | — | — | not imported | 3 |  |
| ART-0017 | a17 | 18 | ⁧برديه ماحربري (كتاب الموتى )⁩ | extracted | 0 | — | — | — | — | — | not imported | 3 (+1 info) |  |
| ART-0018 | a18 | 19 | ⁧تمثال كتله نذري "للكاهن نب نفر"⁩ | extracted | 0 | — | — | — | — | — | not imported | 3 (+1 info) |  |
| ART-0019 | a19 | 20 | ⁧رأس الملكة نفرتيتي⁩ | extracted | 0 | — | — | — | — | — | not imported | 3 (+1 info) |  |
| ART-0020 | a20 | 21 | ⁧لوحة حورس السحرية⁩ | extracted | 0 | — | — | — | — | — | not imported | 2 (+2 info) | source has no description and no find-place; do not invent |
| ART-0021 | a21 | 22 | ⁧تمثال للمعبودة باستت⁩ | extracted | 0 | — | — | — | — | — | not imported | 0 (+3 info) |  |

## 3. Totals

| Item | Needed | Received | Approved / attached |
| --- | --- | --- | --- |
| Artifacts with ≥ 1 photograph | 21 | 0 | 0 |
| Primary photographs chosen | 21 | — | 0 |
| Arabic audio | 21 | 0 | 0 |
| English audio | 21 | 0 | 0 |
| English text (fields) | 208 (210 minus 2 empty source fields) | 0 | 0 |
| QR codes | 21 | — | 0 |
| Published artifacts | — | — | 0 |
| Logo / identity files | 1+ | 0 | 0 |
| Museum / hero photographs | as supplied | 0 | 0 |
| About-page text (mission, faculty information) | 1 | 0 | 0 |

## 4. Flagged content items awaiting the owner

Documented in [CONTENT_ANALYSIS.md](CONTENT_ANALYSIS.md) §7 and imported into the dashboard issue register. None may be resolved by guessing.

| ID | Item | Needs |
| --- | --- | --- |
| ART-0005 (p.6) | period_dynasty: Says الدولة القديمة together with the 18th dynasty. Everywhere else in this document the 18th dynasty is paired with الدولة الحديثة (8 other records). | owner confirmation |
| ART-0009 (p.10) | museum_number: The museum is متحف الأقصر but the number carries a CG prefix; everywhere else in this document CG numbers appear only on Egyptian Museum (Tahrir) records (CG36, CG38238, CG38884, CG39184), while the other Luxor entry uses j.838. Verify which collection the number belongs to. | owner confirmation |
| ART-0015 (p.16) | date: Both ends of the range are the same year ("1323_1323"); pages 5 and 13 give 1323-1332 for objects from the same tomb. Left as written. | owner confirmation |
| ART-0003 (p.4) | date: The date "180-130" has no era marker (no قبل الميلاد / ق.م); the era is not stated. | owner confirmation |
| ART-0007 (p.8) | date: The date "526-570" has no era marker (the same range on p9 is followed by ق.م). | owner confirmation |
| ART-0020 (p.21) | provenance: Find-place cell is empty on the page. | owner confirmation |
| ART-0018 (p.19) | dimensions: Only "55سم" with no label: it is not stated whether this is height, width or depth. | owner confirmation |
| ART-0013 (p.14) | period_dynasty: Gives the 30th dynasty and a king, but no period name (الدولة/العصر). | owner confirmation |

## 5. Change log

| Date | Change |
| --- | --- |
| 2026-12-12 | Tracker created from `data/artifacts.draft.json`; all asset counters at zero. |
| 2026-12-12 | Columns aligned with the full specification: information status, images received, primary image, QR status, publication status; logo / hero / About text added to totals. No asset received yet. |
