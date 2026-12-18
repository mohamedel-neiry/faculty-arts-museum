# CONTENT_ANALYSIS — museum data PDF

> **Status (2026-12-12): analysis reviewed; project decisions recorded in §9. The application (Flutter Web + Firebase) has not been started.**
> Source: `داتة متحف الكليه.pdf` (unchanged — SHA-256 `ad159361e57e41a8411585ffcc451b16330750b0677250830913b78f98d6b1f3`).
> Companion files: [`data/artifacts.draft.json`](data/artifacts.draft.json) (the preliminary data) and [`data/artifact.schema.json`](data/artifact.schema.json) (the data model).

**Reading guide.** Arabic is shown exactly as in the PDF, wrapped in invisible right-to-left markers so numbers appear in the same visual order as on the page. Anything marked *proposed* is my own classification, not content from the PDF. English glosses are limited to my own explanations; I have not translated any artifact content.

## 1. Summary

- **What the PDF is:** 22 pages, one table per page. Page 1 is a blank template (labels only). Pages 2–22 hold **21 artifacts, one per page**, each filled in using the same 10 labelled fields.
- **It is a real text PDF, not a scan.** The text layer exists, so I extracted it, then rendered all 22 pages to images and compared them visually (the text layer is incomplete — see §2). No page has a photo, logo, colour, header, footer or page number. **The PDF contains no images of the artifacts.**
- **All content is Arabic.** There are no English names or descriptions in the document.
- **Coverage:** 8 museums in 8 cities. 14 artifacts are held in Egypt (Cairo, Giza, Alexandria, Luxor, Aswan) and 7 abroad (London, New York, Berlin). The PDF states a country only for New York and Berlin.
- **Completeness:** 208 of 210 cells are filled. The only empty cells are the find-place and description of page 21 (⁧لوحة حورس السحرية⁩).
- **Accuracy of my copy:** every cell was checked against the rendered page. The only content differences found were **6 damma diacritics** that the PDF's text layer drops; I restored them (§2). Everything else is verbatim, including the author's typos.
- **Needs your attention (§7):** 1 internal contradiction, 4 suspected typos, 5 missing values, 10 ambiguous items, 19 formatting inconsistencies. None of them has been "fixed" in the data.
- **Decisions:** the project decisions of the owner are recorded in §9.1; the questions still open are in §9.2.

## 2. How the PDF was read

| Step | What was done |
| --- | --- |
| Extraction | `pdftotext` (xpdf 4.06) per page. The PDF stores Arabic in visual order, so I wrote a script to convert each page to proper logical order (including parentheses and number groups). |
| Visual rendering | All 22 pages rendered to PNG (3750 px wide) with the Windows PDF engine, because no Poppler image tools were installed. |
| Segmentation | The text of each page was split into the 10 fields; a script confirmed that every value appears exactly in the page text and that **no word was left unassigned**. |
| Independent visual proofreading | 7 reviewer passes (3 pages each) compared every cell with zoomed crops of the page image: letters, hamza forms, ة/ه, ى/ي, diacritics, punctuation, digit systems, cell boundaries, empty cells, label deviations. |
| My own re-checks | The 6 diacritic cases (below), the left-to-right/right-to-left order of the numbers in the date cells on pages 2 and 11, and a browser render of all stored date/number strings to confirm they display the way the PDF does. |
| Data checks | JSON Schema validation (with a negative control), a mechanical parse of every number/date/dimension compared against values I entered independently, and a check that every quoted Arabic snippet in the issue list exists in its field. |

**What was changed from the raw extraction (and nothing else):**

1. **Six damma marks restored.** They are printed on the page but missing from the PDF text layer. I confirmed each by eye:

| PDF page | Field | Word as printed |
| --- | --- | --- |
| 2 | description | ⁧يُقدم⁩ |
| 7 | description | ⁧يُمثل⁩ |
| 9 | description | ⁧تُمسك⁩ |
| 11 | description | ⁧نُقش⁩ |
| 12 | description | ⁧شُكر⁩ |
| 13 | description | ⁧كُحلت⁩ |

2. **Spacing normalised.** About a dozen cells show gaps wider than one space (justified/tabbed spacing in the Word source). They were collapsed to single spaces. No letters or punctuation were affected.

**Not changed:** spelling variants, typos, mixed Arabic/Latin punctuation, mixed digit systems, unbalanced quotes. They are preserved in the `ar` layer and flagged in §7.

**Limits of this verification.** The visual proofreading was done by AI reviewers, one pass per page, plus my own spot checks; it was not a human proofread. Diacritics are the weakest point, because the text layer cannot be trusted for them and a missed mark would go unnoticed. A quick look by someone who knows the source text is recommended before the Arabic is published.

## 3. Structure of the document

Every artifact page is the same two-column table: labels on the right, values on the left. The 10 fields, in the order of the template:

| # | Label in the PDF (Arabic) | Key used in the data |
| --- | --- | --- |
| 1 | ⁧اسم القطعة⁩ | `name` |
| 2 | ⁧المدينة الحالية⁩ | `current_city` |
| 3 | ⁧المتحف الذي يحوي القطعة⁩ | `museum` |
| 4 | ⁧تاريخ القطعة⁩ | `date` |
| 5 | ⁧الرقم المتحفي للقطعة⁩ | `museum_number` |
| 6 | ⁧مواد وتقنيات صنع القطعة⁩ | `materials_techniques` |
| 7 | ⁧ابعاد القطعة⁩ | `dimensions` |
| 8 | ⁧الفترة ، الاسرة الحاكمة⁩ | `period_dynasty` |
| 9 | ⁧مكان صنع القطعة او العثور عليها⁩ | `provenance` |
| 10 | ⁧وصف القطعة⁩ | `description` |

**Template deviations** (labels only, content unaffected):

- Page 5 (a04): the materials row comes *before* the museum-number row, and the label reads ⁧الرقم المتحفي⁩ (without ⁧للقطعة⁩).
- Pages 6 and 21 (a05, a20): ⁧المتحف الذي يحتوي القطعة⁩ instead of ⁧المتحف الذي يحوي القطعة⁩.
- Page 4 (a03): the find-place label is spelled with a hamza, ⁧أو⁩.
- Page 14 (a13): the period label is printed ⁧الأسرة⁩ with a hamza.
- The rest are layout-only differences (indentation, one-space differences, font size on page 20).

**What the document does *not* contain:** English/other-language text, images, categories or sections, an introduction or museum-level text, inscription transcriptions, sources/bibliography, coordinates, or any ordering instruction. Each artifact has exactly one value per field.

## 4. Artifact inventory

Ids `a01`–`a21` are my proposed sequence in PDF order (a01 = page 2).

| Id | Page | Name | Museum | City | Museum no. | Date | Period / dynasty |
| --- | --- | --- | --- | --- | --- | --- | --- |
| a01 | 2 | ⁧كاعبر (شيخ البلد)⁩ | ⁧المتحف المصري بالتحرير⁩ | ⁧القاهره⁩ | JE30346 | ⁧2435 – 2429 قبل الميلاد⁩ | ⁧الدولة القديمة، الأسرة الخامسة⁩ |
| a02 | 3 | ⁧مومياء لقطة محنطه⁩ | ⁧المتحف البريطاني⁩ | ⁧لندن⁩ | EA 37348 | ⁧القرن الأول الميلادي " العصر الروماني "⁩ | ⁧العصر الروماني، (أغسطس قيصر)⁩ |
| a03 | 4 | ⁧المعبود سيرابيس⁩ | ⁧المتحف اليوناني الروماني بالإسكندرية⁩ | ⁧مدينه الاسكندرية⁩ | GRM 3912 | ⁧180-130⁩ | ⁧العصر البطلمى⁩ |
| a04 | 5 | ⁧تمثال خشبي مذهب للملك توت عنخ امون⁩ | ⁧المتحف المصري الكبير⁩ | ⁧الجيزة⁩ | JE60710 | ⁧1323-1332 قبل الميلاد⁩ | ⁧الدولة الحديثة "الأسرة الثامنة عشر"⁩ |
| a05 | 6 | ⁧رأس تمثال للملك أخناتون⁩ | ⁧متحف الاقصر⁩ | ⁧الأقصر⁩ | j.838 | ⁧1336-1353 قبل الميلاد⁩ | ⁧الدولة القديمة "الاسرة الثامنة عشر"⁩ |
| a06 | 7 | ⁧الكاتب المصري⁩ | ⁧المتحف المصري بالتحرير⁩ | ⁧القاهرة⁩ | CG36 | ⁧2323-2465 قبل الميلاد⁩ | ⁧عصر الدولة القديمة "الاسرة الخامسة"⁩ |
| a07 | 8 | ⁧تمثال للإله أوزيريس⁩ | ⁧المتحف المصري بالتحرير⁩ | ⁧القاهرة⁩ | CG38238 | ⁧526-570⁩ | ⁧العصر المتأخر "الاسرة السادسة و العشرين "⁩ |
| a08 | 9 | ⁧تمثال الإلهة ايزيس⁩ | ⁧المتحف المصري بالتحرير⁩ | ⁧القاهرة⁩ | CG38884 | ⁧526-570 ق.م⁩ | ⁧العصر المتأخر "الأسرة السادسة والعشرين "⁩ |
| a09 | 10 | ⁧تحتمس الثالث⁩ | ⁧متحف الأقصر⁩ | ⁧الأقصر⁩ | CG42054 | ⁧1425-1479 ق.م⁩ | ⁧عصر الدولة الحديثة " الاسرة الثامنة عشر"⁩ |
| a10 | 11 | ⁧تمثال رو⁩ | ⁧المتروبوليتان للفنون⁩ | ⁧نيويورك ، أمريكا⁩ | 17.190.1960 | ⁧1400- 1427 ق.م⁩ | ⁧عصر الدولة الحديثة "الاسرة الثامنة عشر"⁩ |
| a11 | 12 | ⁧لوحة حجر رشيد⁩ | ⁧المتحف البريطاني⁩ | ⁧لندن⁩ | EA24 | ⁧196 قبل الميلاد⁩ | ⁧العصر البطلمى عهد" بطليموس الخامس"⁩ |
| a12 | 13 | ⁧رأس للمعبودة حتحور⁩ | ⁧المتحف المصري الكبير⁩ | ⁧الجيزة⁩ | 106 | ⁧1323-1332 قبل الميلاد⁩ | ⁧الدولة الحديثة "الأسرة الثامنة عشر"⁩ |
| a13 | 14 | ⁧تمثال للإله حورس يحمي الملك⁩ | ⁧متحف المتروبوليتان⁩ | ⁧نيويورك⁩ | 34.2.1 | ⁧343-360 قبل الميلاد⁩ | ⁧الاسرة الثلاثون في عهد نختنبو الثاني⁩ |
| a14 | 15 | ⁧تمثال الكاهن رع نفر⁩ | ⁧المتحف المصري بالتحرير⁩ | ⁧القاهرة⁩ | JE 10063 | ⁧2500_2465 قبل ميلادي⁩ | ⁧الدولة القديمة "اواخر الأسرة الرابعة وبداية الاسرة الخامسة "⁩ |
| a15 | 16 | ⁧تمثال الإلهة سرقت⁩ | ⁧المتحف المصري الكبير⁩ | ⁧الجيزة⁩ | JE 60686 | ⁧1323_1323ق.م⁩ | ⁧الدولة الحديثة "الأسرة الثامنة عشر"⁩ |
| a16 | 17 | ⁧تمثال الالهة تاورت⁩ | ⁧المتحف المصري بالتحرير⁩ | ⁧القاهرة⁩ | CG 39184 | ⁧525-664 قبل ميلادي⁩ | ⁧العصر المتأخر "الاسر السادسة و العشرين"⁩ |
| a17 | 18 | ⁧برديه ماحربري (كتاب الموتى )⁩ | ⁧متحف المصري بالتحرير⁩ | ⁧القاهرة⁩ | JE2400 | ⁧1400-1427 قبل الميلاد⁩ | ⁧الدولة الحديثة "الأسرة الثامنة عشر"⁩ |
| a18 | 19 | ⁧تمثال كتله نذري "للكاهن نب نفر"⁩ | ⁧متحف التماسيح⁩ | ⁧اسوان⁩ | J136 | ⁧1353-1391 قبل الميلاد⁩ | ⁧الدولة الحديثة "الاسرة الثامنة عشر "⁩ |
| a19 | 20 | ⁧رأس الملكة نفرتيتي⁩ | ⁧متحف برلين الجديد⁩ | ⁧برلين ، ألمانيا⁩ | ÄM 21300 | ⁧1345 قبل الميلاد⁩ | ⁧الدولة الحديثة "الأسرة الثامنة عشرة"⁩ |
| a20 | 21 | ⁧لوحة حورس السحرية⁩ | ⁧المتروبوليتان للفنون⁩ | ⁧نيويورك⁩ | 20.2.23 | ⁧323-280ق.م⁩ | ⁧العصر البطلمى⁩ |
| a21 | 22 | ⁧تمثال للمعبودة باستت⁩ | ⁧المتروبوليتان للفنون⁩ | ⁧نيويورك⁩ | 56.16.1 | ⁧بين 332 إلى 30 قبل الميلاد⁩ | ⁧العصر البطلمي⁩ |

## 5. Categories and other ways to group the artifacts

**The PDF has no categories.** The proposal below is mine, built only from words that appear in each artifact's name or description. Per the decision of the owner it is an initial, editable classification (§9.1). Each artifact has one primary category; a few could reasonably sit in two (for example a god protecting a king).

| Proposed category | Id | Rule (from the text) | Count | Members |
| --- | --- | --- | --- | --- |
| ⁧تماثيل ورؤوس ملكية⁩ | cat01 | The name or description identifies a king or queen (للملك / الملكة / "تمثال ملكي"). | 4 | a04 ⁧تمثال خشبي مذهب للملك توت عنخ امون⁩<br>a05 ⁧رأس تمثال للملك أخناتون⁩<br>a09 ⁧تحتمس الثالث⁩<br>a19 ⁧رأس الملكة نفرتيتي⁩ |
| ⁧المعبودات والآلهة⁩ | cat02 | The name contains المعبود / المعبودة / الإله / الإلهة / الالهة. | 8 | a03 ⁧المعبود سيرابيس⁩<br>a07 ⁧تمثال للإله أوزيريس⁩<br>a08 ⁧تمثال الإلهة ايزيس⁩<br>a12 ⁧رأس للمعبودة حتحور⁩<br>a13 ⁧تمثال للإله حورس يحمي الملك⁩ †<br>a15 ⁧تمثال الإلهة سرقت⁩<br>a16 ⁧تمثال الالهة تاورت⁩<br>a21 ⁧تمثال للمعبودة باستت⁩ |
| ⁧تماثيل الأفراد (كهنة وكتبة وموظفون)⁩ | cat03 | The name or description identifies a priest, scribe or official (الكاهن / الكاتب / شيخ البلد). | 5 | a01 ⁧كاعبر (شيخ البلد)⁩ †<br>a06 ⁧الكاتب المصري⁩<br>a10 ⁧تمثال رو⁩<br>a14 ⁧تمثال الكاهن رع نفر⁩<br>a18 ⁧تمثال كتله نذري "للكاهن نب نفر"⁩ |
| ⁧آثار جنائزية⁩ | cat04 | The description itself says جنائزي / جنائزية (funerary). | 2 | a02 ⁧مومياء لقطة محنطه⁩<br>a17 ⁧برديه ماحربري (كتاب الموتى )⁩ |
| ⁧لوحات ونقوش⁩ | cat05 | The name begins with لوحة (stela / tablet). | 2 | a11 ⁧لوحة حجر رشيد⁩<br>a20 ⁧لوحة حورس السحرية⁩ |

† = classification rests on weaker evidence (a01, a13): for the first, the only cue is the title ⁧شيخ البلد⁩ in the name; for the second, the name says "god" but the king is the subject as well.

### 5.1 By period (exactly as the period cell is worded)

| Period words in the PDF | Count | Artifacts (dynasty) |
| --- | --- | --- |
| ⁧الدولة القديمة⁩ | 4 | a01 (5), a05 (18) ⚠, a06 (5), a14 (4+5) |
| ⁧الدولة الحديثة⁩ | 8 | a04 (18), a09 (18), a10 (18), a12 (18), a15 (18), a17 (18), a18 (18), a19 (18) |
| ⁧العصر المتأخر⁩ | 3 | a07 (26), a08 (26), a16 (26) |
| ⁧العصر البطلمي⁩ | 4 | a03, a11, a20, a21 |
| ⁧العصر الروماني⁩ | 1 | a02 |
| ⁧(no period named)⁩ | 1 | a13 (30) |

⚠ a05 (p.6) is worded "Old Kingdom" but names the 18th dynasty, which is called "New Kingdom" in 8 other entries — see §7.

### 5.2 By museum and city

| Museum (most frequent spelling) | City as written | Count | Artifacts | Other spellings in the PDF |
| --- | --- | --- | --- | --- |
| ⁧المتحف المصري بالتحرير⁩ | ⁧القاهرة / القاهره⁩ | 7 | a01, a06, a07, a08, a14, a16, a17 | ⁧متحف المصري بالتحرير⁩ |
| ⁧المتحف البريطاني⁩ | ⁧لندن⁩ | 2 | a02, a11 | — |
| ⁧المتحف اليوناني الروماني بالإسكندرية⁩ | ⁧مدينه الاسكندرية⁩ | 1 | a03 | — |
| ⁧المتحف المصري الكبير⁩ | ⁧الجيزة⁩ | 3 | a04, a12, a15 | — |
| ⁧متحف الاقصر⁩ | ⁧الأقصر⁩ | 2 | a05, a09 | ⁧متحف الأقصر⁩ |
| ⁧المتروبوليتان للفنون⁩ | ⁧نيويورك / نيويورك ، أمريكا⁩ | 4 | a10, a13, a20, a21 | ⁧متحف المتروبوليتان⁩ |
| ⁧متحف التماسيح⁩ | ⁧اسوان⁩ | 1 | a18 | — |
| ⁧متحف برلين الجديد⁩ | ⁧برلين ، ألمانيا⁩ | 1 | a19 | — |

Merging spelling variants into one museum is my assumption (default A2 in MASTER_PROJECT_SPECIFICATION.md §20; every spelling stays preserved as written). Where two spellings tie, the first one in the PDF is shown.

### 5.3 By material (first word(s) of the materials cell)

| Material as written | Reviewer gloss (not from the PDF) | Count | Artifacts |
| --- | --- | --- | --- |
| ⁧خشب⁩ | wood | 4 | a01, a04, a12, a15 |
| ⁧الحجر الجيري⁩ | limestone | 5 | a06, a10, a13, a14, a19 |
| ⁧الشست⁩ | schist | 5 | a07, a08, a09, a16, a20 |
| ⁧الجرانيت⁩ | granite | 1 | a18 |
| ⁧الرخام⁩ | marble | 1 | a03 |
| ⁧حجر الرملي⁩ | sandstone | 1 | a05 |
| ⁧الديوريت⁩ | diorite | 1 | a11 |
| ⁧برونز⁩ | bronze | 1 | a21 |
| ⁧ورق البردي⁩ | papyrus | 1 | a17 |
| ⁧بقايا عظام وأنسجه - كتان - مواد تحنيط⁩ | remains of bones and tissues / linen / embalming materials | 1 | a02 |

### 5.4 By object type (proposed)

| Type | Count | Artifacts |
| --- | --- | --- |
| `statue` | 12 | a01, a04, a06, a07, a08, a09, a10, a13, a14, a15, a16, a21 |
| `bust` | 2 | a03, a19 |
| `head` | 2 | a05, a12 |
| `stela` | 2 | a11, a20 |
| `mummy` | 1 | a02 |
| `papyrus` | 1 | a17 |
| `block_statue` | 1 | a18 |

Type is read from the first words of the name or description (e.g. ⁧تمثال⁩, ⁧رأس⁩, ⁧لوحة⁩, ⁧مومياء⁩, ⁧برديه⁩). a18 is ⁧تمثال كتله⁩ (block statue); a03 and a19 are classed as busts (⁧نصفي⁩ / ⁧نصفية⁩); a19 is named ⁧رأس⁩ (head) but described as ⁧منحوتة نصفية⁩.

## 6. Patterns in the data (what a parser must cope with)

**Dates.** The date cell is free text in several shapes:

| Separator / shape | Artifacts |
| --- | --- |
| en dash with spaces ( – ) | a01 |
| century, no numbers | a02 |
| plain hyphen (-) | a03, a04, a05, a06, a07, a08, a09, a12, a13, a16, a17, a18, a20 |
| hyphen followed by a space (- ) | a10 |
| single year | a11, a19 |
| underscore (_) | a14, a15 |
| words (بين … إلى …) | a21 |

| Era marker | Artifacts |
| --- | --- |
| ⁧قبل الميلاد⁩ | 11: a01, a04, a05, a06, a11, a12, a13, a17, a18, a19, a21 |
| ⁧الميلادي⁩ | 1: a02 |
| (none written) | 2: a03, a07 |
| ⁧ق.م⁩ | 5: a08, a09, a10, a15, a20 |
| ⁧قبل ميلادي⁩ | 2: a14, a16 |

- **The order of the two years is not consistent.** 12 ranges are written smaller-first (a04, a05, a06, a07, a08, a09, a10, a12, a13, a16, a17, a18), 5 larger-first (a01, a03, a14, a20, a21), 1 repeats the same year (a15), 2 are single years (a11, a19), 1 is a century (a02). For BCE dates "smaller-first" runs against chronological order, so the data model stores the two numbers plus the era and **never assumes which one is the start**.
- **Right-to-left rendering matters.** On the page a date such as `2435 – 2429` appears with 2429 on the left and 2435 on the right; the stored string keeps the typed (logical) order. The JSON therefore also holds `range_min`/`range_max`.
- **Two entries have no era marker** (a03 p.4, a07 p.8). Nothing in the cell says BCE; I have not assumed it.
- **Digit systems are mixed.** 4 entries contain Arabic-Indic digits (a02, a11, a12, a19); a19 mixes both systems inside one year (⁧19١٢⁩). The `ar` layer keeps them as printed; the `derived` layer is Western digits.

**Museum numbers** are strings with and without letter prefixes (JE, CG, EA, GRM, ÄM, J / j.), with or without a space, or purely numeric with dots (17.190.1960, 106, 34.2.1, 20.2.23, 56.16.1). Formats differ between museums and one is a bare number, so they are not a reliable identifier; the project assigns its own permanent ID (see MASTER_PROJECT_SPECIFICATION.md §4).

**Dimensions** are free text, in centimetres (⁧سم⁩) in every cell. Height (⁧الارتفاع⁩) is labelled in 20 of 21; width (⁧العرض⁩) in 10; **depth is never given**. 2 heights are approximate (⁧حوالي⁩ / ⁧التقريبي⁩); a18 (p.19) has one unlabeled measurement.

**Spelling.** The author often writes ⁧ه⁩ for ⁧ة⁩ (e.g. ⁧القاهره⁩, ⁧محنطه⁩, ⁧مقبره⁩) and ⁧ي⁩ for ⁧ى⁩ in places, and names are transliterated inconsistently (§7). I have kept all of it.

## 7. Missing, unclear and contradictory information

64 items are recorded in the data (`issues` on each artifact). Severity counts: info 25, ambiguous 10, inconsistent 19, missing 5, suspected_typo 4, conflict 1. Items marked *info* are listed only in the JSON. **No item has been applied to the data** — every one is a question for you.

### 7.1 Contradictions inside the document

| Artifact | Field | Finding | Quoted from the PDF |
| --- | --- | --- | --- |
| a05 (p.6) | period_dynasty | Says الدولة القديمة together with the 18th dynasty. Everywhere else in this document the 18th dynasty is paired with الدولة الحديثة (8 other records). | ⁧الدولة القديمة "الاسرة الثامنة عشر"⁩ |

### 7.2 Suspected typos (left as written)

| Artifact | Field | Finding | Quoted from the PDF |
| --- | --- | --- | --- |
| a04 (p.5) | description | يتردى looks like a typo for يرتدي (the same sentence later uses يرتدي). Left as written. | ⁧يتردى⁩ |
| a05 (p.6) | materials_techniques | نخت looks like a typo for نحت (carving), the word used in the materials cell of other records. Left as written. | ⁧نخت⁩ |
| a09 (p.10) | description | الكربتين looks like a typo (probably الركبتين). Left as written. | ⁧الكربتين⁩ |
| a15 (p.16) | date | Both ends of the range are the same year ("1323_1323"); pages 5 and 13 give 1323-1332 for objects from the same tomb. Left as written. | ⁧1323_1323⁩ |

### 7.3 Missing values

| Artifact | Field | Finding | Quoted from the PDF |
| --- | --- | --- | --- |
| a03 (p.4) | date | The date "180-130" has no era marker (no قبل الميلاد / ق.م); the era is not stated. | ⁧180-130⁩ |
| a07 (p.8) | date | The date "526-570" has no era marker (the same range on p9 is followed by ق.م). | ⁧526-570⁩ |
| a13 (p.14) | period_dynasty | Gives the 30th dynasty and a king, but no period name (الدولة/العصر). | ⁧الاسرة الثلاثون في عهد نختنبو الثاني⁩ |
| a20 (p.21) | provenance | Find-place cell is empty on the page. |  |
| a20 (p.21) | description | Description cell is empty on the page; only 8 of 10 fields are filled. |  |

### 7.4 Ambiguous — needs a decision or the owner's knowledge

| Artifact | Field | Finding | Quoted from the PDF |
| --- | --- | --- | --- |
| a02 (p.3) | date | Date is given as a century, not a year range, so it cannot be stored as numeric start/end without a decision. | ⁧القرن الأول الميلادي⁩ |
| a02 (p.3) | dimensions | The unit سم appears only once, after the width; the height has no unit of its own (almost certainly the same unit). | ⁧١٢.٥٠سم⁩ |
| a03 (p.4) | description | The description starts "تمثل نصفي": could be a missing alef (تمثال نصفي) or the verb تمثل. Left as written. | ⁧تمثل نصفي⁩ |
| a09 (p.10) | museum_number | The museum is متحف الأقصر but the number carries a CG prefix; everywhere else in this document CG numbers appear only on Egyptian Museum (Tahrir) records (CG36, CG38238, CG38884, CG39184), while the other Luxor entry uses j.838. Verify which collection the number belongs to. | ⁧CG42054⁩ |
| a10 (p.11) | date | Stored as "1400- 1427 ق.م"; in the right-to-left layout the hyphen is displayed immediately left of 1400, so it appears as "1427 -1400" and can be misread as a negative number. | ⁧1400- 1427⁩ |
| a10 (p.11) | name | The name is "رو" in both the name cell and the description; no other spelling or title is given. | ⁧تمثال رو⁩ |
| a12 (p.13) | provenance | The find-place cell ends with a descriptive phrase (حاميه للمقصورة الكانوبية) that reads like description content; kept in the cell where the page prints it. | ⁧حاميه للمقصورة الكانوبية⁩ |
| a12 (p.13) | museum_number | A bare number ("106") with no prefix; the other Grand Egyptian Museum records here use JE numbers (JE60710, JE 60686). | ⁧106⁩ |
| a18 (p.19) | dimensions | Only "55سم" with no label: it is not stated whether this is height, width or depth. | ⁧55سم⁩ |
| a19 (p.20) | provenance | The year mixes Western and Arabic-Indic digits in one number (19 + ١٢); read as 1912, preserved as printed. | ⁧19١٢⁩ |

### 7.5 Formatting and spelling inconsistencies

| Artifact | Field | Finding | Quoted from the PDF |
| --- | --- | --- | --- |
| a02 (p.3) | name | Name spells لقطة (ة) while the description spells لقطه (ه). | ⁧لقطة⁩ |
| a04 (p.5) | (template) | On this page the materials row comes BEFORE the museum-number row (rows 5 and 6 swapped vs the template) and the label reads "الرقم المتحفي" (without للقطعة). |  |
| a04 (p.5) | provenance | An opening quote before مقبره has no closing quote; "kv62" is Latin script at the end of the cell. | ⁧"مقبره⁩ |
| a06 (p.7) | description | A Latin comma with spaces around it is used inside the Arabic sentence. | ⁧للكتبة ,⁩ |
| a07 (p.8) | provenance | The king/owner name is spelled بسماتيك in the find-place cell and بسامتيك in the description (also بسماتيك on p9). | ⁧بسماتيك⁩ |
| a07 (p.8) | description | See the other spelling in the find-place cell. | ⁧بسامتيك⁩ |
| a09 (p.10) | period_dynasty | A space after the opening quote. | ⁧" الاسرة⁩ |
| a13 (p.14) | museum | Written "متحف المتروبوليتان"; the other New York records write "المتروبوليتان للفنون". | ⁧متحف المتروبوليتان⁩ |
| a14 (p.15) | date | The range is joined with an underscore ("2500_2465"). | ⁧2500_2465⁩ |
| a16 (p.17) | date | Era marker is written "قبل ميلادي" (also on p15) rather than "قبل الميلاد". | ⁧قبل ميلادي⁩ |
| a16 (p.17) | period_dynasty | Uses the plural الاسر with a singular ordinal; other records use الأسرة/الاسرة. | ⁧الاسر السادسة و العشرين⁩ |
| a16 (p.17) | materials_techniques | Words are joined without a space (حجرالشست). | ⁧حجرالشست⁩ |
| a17 (p.18) | name | The owner is spelled ماحربري in the name cell and حرمابري in the description. | ⁧ماحربري⁩ |
| a17 (p.18) | description | See the other spelling in the name cell. | ⁧حرمابري⁩ |
| a17 (p.18) | museum | Written without the article ("متحف المصري بالتحرير"); other records write "المتحف المصري بالتحرير". | ⁧متحف المصري بالتحرير⁩ |
| a18 (p.19) | materials_techniques | الاسود (no hamza) here vs الأسود (hamza) in the description. | ⁧الجرانيت الاسود⁩ |
| a18 (p.19) | period_dynasty | A space before the closing quote. | ⁧عشر "⁩ |
| a19 (p.20) | period_dynasty | Writes الثامنة عشرة; other records write الثامنة عشر. | ⁧عشرة⁩ |
| a19 (p.20) | description | Latin commas with a space before and none after (" ,العين", " ,بينما"). | ⁧ ,العين⁩ |

### 7.6 Pattern-level gaps

- **Same tomb, different dates:** a04 (p.5) and a12 (p.13) give 1323-1332 for objects from the tomb of the same king; a15 (p.16) gives ⁧1323_1323⁩.
- **Same person, two spellings:** a17 (p.18) ⁧ماحربري⁩ vs ⁧حرمابري⁩; a07 (p.8) ⁧بسماتيك⁩ in the find-place cell vs ⁧بسامتيك⁩ in its description; a08 (p.9) writes ⁧بسماتيك⁩.
- **Museum number vs museum:** a09 (p.10) has a CG number but is placed in the Luxor museum; a12 (p.13) is the only Grand Egyptian Museum entry with a bare number.
- **Very uneven descriptions:** a13 (p.14) is one short sentence, a20 (p.21) has none, while others run to six lines. Nothing in the PDF tells me whether the descriptions are final text or drafts.

## 8. Preliminary artifact data model

Built from the 10 fields that actually exist in the PDF. Formal definition: [`data/artifact.schema.json`](data/artifact.schema.json). Data: [`data/artifacts.draft.json`](data/artifacts.draft.json) (validated against the schema).

**Design rule:** keep the source text untouched and add everything else in separate layers, so nothing I derive or propose can overwrite what the PDF says.

| Layer | Key | Contents | Source of truth? |
| --- | --- | --- | --- |
| 1 | `ar` | The 10 fields, verbatim Arabic (null where the cell is empty) | **Yes** |
| 2 | `derived` | Numbers, era, dimensions, museum-number prefix, dynasty numbers, ruler, discovery year — a mechanical parse of layer 1 | No (recomputable) |
| 3 | `proposed` + `refs` | Category, object type, museum/city grouping | No (needs your approval) |
| 4 | `issues` | Flags with severity, field, quoted text and a note | No (open questions) |

```
Artifact ──< Issue
Artifact >── Museum >── City
Artifact >── Category            (proposed)
```

Field mapping:

| PDF field | Key | Stored verbatim | Derived from it |
| --- | --- | --- | --- |
| ⁧اسم القطعة⁩ | `name` | string | — |
| ⁧المدينة الحالية⁩ | `current_city` | string | `refs.city_id` (variants kept on the city) |
| ⁧المتحف الذي يحوي القطعة⁩ | `museum` | string | `refs.museum_id` (variants kept on the museum) |
| ⁧تاريخ القطعة⁩ | `date` | string | `numbers_as_written`, `range_min/max`, `era`, `era_marker_ar`, `century` |
| ⁧الرقم المتحفي للقطعة⁩ | `museum_number` | string | `prefix`, `number` |
| ⁧مواد وتقنيات صنع القطعة⁩ | `materials_techniques` | string (materials and technique are mixed in one cell) | not split; the data stays as written |
| ⁧ابعاد القطعة⁩ | `dimensions` | string | `height_cm`, `width_cm`, `unlabeled_cm`, `approximate` |
| ⁧الفترة ، الاسرة الحاكمة⁩ | `period_dynasty` | string | `period_key_as_written`, `dynasties[]`, `ruler_ar` |
| ⁧مكان صنع القطعة او العثور عليها⁩ | `provenance` | string (find-place and sometimes the find year) | `discovery_year` |
| ⁧وصف القطعة⁩ | `description` | string (may be null) | — |

**Not in the model because the PDF has no data for it:** English (or any other) name/description, image(s), slug, inscription text, sources, display order. (Categories exist only as proposals, and a country appears only inside the New York and Berlin city cells.) They are not part of this seed. The application model (PROJECT_ARCHITECTURE.md §5) adds them as separate layers (English text, media, QR, categories) without changing the seed or its schema. I did not create placeholders or translations.

Example — the first record as stored (strings are in logical order; this block is code, so Arabic and numbers do not display exactly as on the page):

```json
{
  "id": "a01",
  "source": {
    "pdf_page": 2,
    "sequence": 1
  },
  "ar": {
    "name": "كاعبر (شيخ البلد)",
    "current_city": "القاهره",
    "museum": "المتحف المصري بالتحرير",
    "date": "2435 – 2429 قبل الميلاد",
    "museum_number": "JE30346",
    "materials_techniques": "خشب الجميز والأرز – العيون مطعمه بالكالسيت والبلور الصخري والنحاس",
    "dimensions": "الارتفاع 112سم",
    "period_dynasty": "الدولة القديمة، الأسرة الخامسة",
    "provenance": "مصطبة كاعبر شمال سقاره",
    "description": "يصور التمثال في الحجم الطبيعي وهو يُقدم ساقه اليسرى للأمام، يمسك بيده اليسرى عصا القيادة ، تتميز ملامح وجه بواقعيه شديده وعينين مطعمتين، حالته العامة جيدة رغم بعض الشقوق الطبيعية في الخشب"
  },
  "derived": {
    "museum_number": {
      "prefix": "JE",
      "number": "30346",
      "space_after_prefix": false
    },
    "date": {
      "numbers_as_written": [
        2435,
        2429
      ],
      "range_min": 2429,
      "range_max": 2435,
      "era": "BCE",
      "era_marker_ar": "قبل الميلاد",
      "era_stated": true,
      "century": null
    },
    "dimensions": {
      "height_cm": 112,
      "width_cm": null,
      "unlabeled_cm": null,
      "approximate": false,
      "unit_ar": "سم"
    },
    "period_key_as_written": "old_kingdom",
    "dynasties": [
      5
    ],
    "ruler_ar": null,
    "discovery_year": null
  },
  "refs": {
    "museum_id": "m01",
    "city_id": "c01"
  },
  "proposed": {
    "category_id": "cat03",
    "category_confidence": "medium",
    "object_type": "statue",
    "object_type_basis": {
      "field": "description",
      "quote": "يصور التمثال"
    }
  },
  "issues": [
    {
      "code": "ALT_NAME_IN_NAME",
      "severity": "info",
      "field": "name",
      "quote": "(شيخ البلد)",
      "note": "The name field carries an alternative/title in parentheses; decide whether to split into primary name + epithet."
    }
  ],
  "review_status": "unreviewed"
}
```

## 9. Decisions

### 9.1 Decisions recorded (from the project owner)

1. Original Arabic is preserved exactly; nothing is silently corrected. Corrections, translations and derived values are stored separately.
2. All flagged issues stay documented; no missing information (a20 or any other) is invented.
3. The proposed categories are an initial, editable classification managed later from the dashboard.
4. The site supports Arabic and English; English text is supplied by the owner, not generated.
5. Every artifact gets a permanent unique ID independent of its museum number (ART-0001 … ART-0021 in PDF order; a01 … a21 above are the working ids).
6. Images and Arabic/English audio arrive gradually per artifact.
7. All registered, authenticated users can add, edit, delete and publish; the public sees published artifacts only.
8. The full website is not to be built until the documentation is approved; work proceeds in approved phases.
9. Platform (full specification, 2026-12-12): **Flutter Web + Firebase** (Auth, Firestore, Storage) with go_router, Riverpod, dio and shared_preferences. The earlier Next.js/PostgreSQL proposal is withdrawn.
10. Original historical content is kept separate from translations, corrections, derived values, suggested categories and editorial notes; it is never silently modified. Decisions that change authoritative content need the owner's approval.
11. Audio is MP3, one Arabic and one English recording per artifact, each optional. Each artifact has a permanent QR code for its permanent URL; editing never changes it.
12. External (Wikimedia) content is never mixed with the verified collection.

### 9.2 Still open

Decisions are listed in MASTER_PROJECT_SPECIFICATION.md §19 (D1–D7), with defaults in §20 (A1–A13). Those touching the content:

- **D5 — what the faculty museum holds.** The PDF field ⁧المتحف الذي يحوي القطعة⁩ names museums such as the Egyptian Museum, the British Museum, the Metropolitan and Berlin. The PDF does not say how the faculty museum's pieces relate to those objects, so the site will make no claim until you explain it.
- **D6 — field structure.** The PDF combines materials with techniques, and period with dynasty, in single cells. Recommendation: keep the cells as written, and add optional separate editorial fields outside the source.
- **D7 — content questions only you can answer:** a05 (p.6) period vs dynasty; a09 (p.10) museum vs CG number; a15 (p.16) date; the missing era on a03 (p.4) and a07 (p.8); the missing find-place and description on a20 (p.21); the unlabeled 55 cm on a18 (p.19).

## Appendix A — Verbatim records

Exactly as stored in `ar` (whitespace collapsed; 6 dammas restored). Typos are the author's.

### a01 · PDF page 2 · ⁧كاعبر (شيخ البلد)⁩

| Field | Value |
| --- | --- |
| ⁧اسم القطعة⁩ | ⁧كاعبر (شيخ البلد)⁩ |
| ⁧المدينة الحالية⁩ | ⁧القاهره⁩ |
| ⁧المتحف الذي يحوي القطعة⁩ | ⁧المتحف المصري بالتحرير⁩ |
| ⁧تاريخ القطعة⁩ | ⁧2435 – 2429 قبل الميلاد⁩ |
| ⁧الرقم المتحفي للقطعة⁩ | ⁧JE30346⁩ |
| ⁧مواد وتقنيات صنع القطعة⁩ | ⁧خشب الجميز والأرز – العيون مطعمه بالكالسيت والبلور الصخري والنحاس⁩ |
| ⁧ابعاد القطعة⁩ | ⁧الارتفاع 112سم⁩ |
| ⁧الفترة ، الاسرة الحاكمة⁩ | ⁧الدولة القديمة، الأسرة الخامسة⁩ |
| ⁧مكان صنع القطعة او العثور عليها⁩ | ⁧مصطبة كاعبر شمال سقاره⁩ |
| ⁧وصف القطعة⁩ | ⁧يصور التمثال في الحجم الطبيعي وهو يُقدم ساقه اليسرى للأمام، يمسك بيده اليسرى عصا القيادة ، تتميز ملامح وجه بواقعيه شديده وعينين مطعمتين، حالته العامة جيدة رغم بعض الشقوق الطبيعية في الخشب⁩ |

### a02 · PDF page 3 · ⁧مومياء لقطة محنطه⁩

| Field | Value |
| --- | --- |
| ⁧اسم القطعة⁩ | ⁧مومياء لقطة محنطه⁩ |
| ⁧المدينة الحالية⁩ | ⁧لندن⁩ |
| ⁧المتحف الذي يحوي القطعة⁩ | ⁧المتحف البريطاني⁩ |
| ⁧تاريخ القطعة⁩ | ⁧القرن الأول الميلادي " العصر الروماني "⁩ |
| ⁧الرقم المتحفي للقطعة⁩ | ⁧EA 37348⁩ |
| ⁧مواد وتقنيات صنع القطعة⁩ | ⁧بقايا عظام وأنسجه -كتان-مواد تحنيط راتنجيه- طلاء وألوان⁩ |
| ⁧ابعاد القطعة⁩ | ⁧الارتفاع ٣١.٨٠_العرض ١٢.٥٠سم⁩ |
| ⁧الفترة ، الاسرة الحاكمة⁩ | ⁧العصر الروماني، (أغسطس قيصر)⁩ |
| ⁧مكان صنع القطعة او العثور عليها⁩ | ⁧ابيدوس⁩ |
| ⁧وصف القطعة⁩ | ⁧مومياء لقطه ملفوفه بضمادات كتانيه مرتبه في نمط هندسي مربع ومتداخل الجزء العلوي مصمم علي هيئه رأس قطه بارز، مع حاله حفظ ممتازة تظهر تفاصيل الفن الجنائزي في العصر الروماني⁩ |

### a03 · PDF page 4 · ⁧المعبود سيرابيس⁩

| Field | Value |
| --- | --- |
| ⁧اسم القطعة⁩ | ⁧المعبود سيرابيس⁩ |
| ⁧المدينة الحالية⁩ | ⁧مدينه الاسكندرية⁩ |
| ⁧المتحف الذي يحوي القطعة⁩ | ⁧المتحف اليوناني الروماني بالإسكندرية⁩ |
| ⁧تاريخ القطعة⁩ | ⁧180-130⁩ |
| ⁧الرقم المتحفي للقطعة⁩ | ⁧GRM 3912⁩ |
| ⁧مواد وتقنيات صنع القطعة⁩ | ⁧الرخام الأبيض_ نحت وصقل⁩ |
| ⁧ابعاد القطعة⁩ | ⁧الارتفاع التقريبي 85سم⁩ |
| ⁧الفترة ، الاسرة الحاكمة⁩ | ⁧العصر البطلمى⁩ |
| ⁧مكان صنع القطعة او العثور عليها⁩ | ⁧معبد السرابيوم بالإسكندرية⁩ |
| ⁧وصف القطعة⁩ | ⁧تمثل نصفي من الرخام للمعبود سيرابيس بملامح يونانية ولحيه كثيفه شعر مموج يرتدي عباءة كلاسيكية ويعلو رأسه تاج الموديوس الأسطواني المزين بأوراق الشجر التمثال مثبت على قاعدة مستديرة وبحالة جيدة⁩ |

### a04 · PDF page 5 · ⁧تمثال خشبي مذهب للملك توت عنخ امون⁩

| Field | Value |
| --- | --- |
| ⁧اسم القطعة⁩ | ⁧تمثال خشبي مذهب للملك توت عنخ امون⁩ |
| ⁧المدينة الحالية⁩ | ⁧الجيزة⁩ |
| ⁧المتحف الذي يحوي القطعة⁩ | ⁧المتحف المصري الكبير⁩ |
| ⁧تاريخ القطعة⁩ | ⁧1323-1332 قبل الميلاد⁩ |
| ⁧الرقم المتحفي للقطعة⁩ | ⁧JE60710⁩ |
| ⁧مواد وتقنيات صنع القطعة⁩ | ⁧خشب مغطي بطبقة من رقائق الذهب⁩ |
| ⁧ابعاد القطعة⁩ | ⁧الارتفاع 85.6سم⁩ |
| ⁧الفترة ، الاسرة الحاكمة⁩ | ⁧الدولة الحديثة "الأسرة الثامنة عشر"⁩ |
| ⁧مكان صنع القطعة او العثور عليها⁩ | ⁧وادي الملوك "مقبره الملك توت عنخ آمون kv62⁩ |
| ⁧وصف القطعة⁩ | ⁧تمثال خشبي يمثل الملك الشاب يخطو خطوه واسعه للأمام بقدمه اليسرى فوق قاعده مستطيله مطليه بالراتنج الأسود، يتردى التاج الأبيض المزين بحية الصل الملكي ، يرتدي قلادة الواسخ ونقبة الشنديت، يمسك في يده اليسرى عصا طويله ويده اليمنى المذبة⁩ |

### a05 · PDF page 6 · ⁧رأس تمثال للملك أخناتون⁩

| Field | Value |
| --- | --- |
| ⁧اسم القطعة⁩ | ⁧رأس تمثال للملك أخناتون⁩ |
| ⁧المدينة الحالية⁩ | ⁧الأقصر⁩ |
| ⁧المتحف الذي يحوي القطعة⁩ | ⁧متحف الاقصر⁩ |
| ⁧تاريخ القطعة⁩ | ⁧1336-1353 قبل الميلاد⁩ |
| ⁧الرقم المتحفي للقطعة⁩ | ⁧j.838⁩ |
| ⁧مواد وتقنيات صنع القطعة⁩ | ⁧حجر الرملي- نخت⁩ |
| ⁧ابعاد القطعة⁩ | ⁧الارتفاع 120سم⁩ |
| ⁧الفترة ، الاسرة الحاكمة⁩ | ⁧الدولة القديمة "الاسرة الثامنة عشر"⁩ |
| ⁧مكان صنع القطعة او العثور عليها⁩ | ⁧معبد أتون بالكرنك⁩ |
| ⁧وصف القطعة⁩ | ⁧رأس ينتمي لتمثال ضخم يصور الملك اخناتون بملامح عصر العمارنة الواقعية يرتدي التاج المزدوج وتظهر علي جبهته الصل الملكي، الرأس بحالة جيدة⁩ |

### a06 · PDF page 7 · ⁧الكاتب المصري⁩

| Field | Value |
| --- | --- |
| ⁧اسم القطعة⁩ | ⁧الكاتب المصري⁩ |
| ⁧المدينة الحالية⁩ | ⁧القاهرة⁩ |
| ⁧المتحف الذي يحوي القطعة⁩ | ⁧المتحف المصري بالتحرير⁩ |
| ⁧تاريخ القطعة⁩ | ⁧2323-2465 قبل الميلاد⁩ |
| ⁧الرقم المتحفي للقطعة⁩ | ⁧CG36⁩ |
| ⁧مواد وتقنيات صنع القطعة⁩ | ⁧الحجر الجيري – العيون مطعمة بالكريستال _ الجفن محدد بالنحاس الأخضر⁩ |
| ⁧ابعاد القطعة⁩ | ⁧الارتفاع 51سم. العرض 41سم⁩ |
| ⁧الفترة ، الاسرة الحاكمة⁩ | ⁧عصر الدولة القديمة "الاسرة الخامسة"⁩ |
| ⁧مكان صنع القطعة او العثور عليها⁩ | ⁧مقابر سقاره عام 1893م⁩ |
| ⁧وصف القطعة⁩ | ⁧يُمثل التمثال رجلاً مجهول الهوية في وضع الجلوس التقليدي للكتبة , يرتدي نقبه بيضاء قصيره، يمسك بيده لفافة مفتوحه جزئياً من البردي، يظهر بجسد واقعي ممتلئ قليلاً يعكس الرفاهية والمكانة المرموقة ويرتدي الشعر المستعار⁩ |

### a07 · PDF page 8 · ⁧تمثال للإله أوزيريس⁩

| Field | Value |
| --- | --- |
| ⁧اسم القطعة⁩ | ⁧تمثال للإله أوزيريس⁩ |
| ⁧المدينة الحالية⁩ | ⁧القاهرة⁩ |
| ⁧المتحف الذي يحوي القطعة⁩ | ⁧المتحف المصري بالتحرير⁩ |
| ⁧تاريخ القطعة⁩ | ⁧526-570⁩ |
| ⁧الرقم المتحفي للقطعة⁩ | ⁧CG38238⁩ |
| ⁧مواد وتقنيات صنع القطعة⁩ | ⁧حجر الشست الرمادي الداكن _نحت وصقل⁩ |
| ⁧ابعاد القطعة⁩ | ⁧الارتفاع 89.5 سم – العرض 28 سم⁩ |
| ⁧الفترة ، الاسرة الحاكمة⁩ | ⁧العصر المتأخر "الاسرة السادسة و العشرين "⁩ |
| ⁧مكان صنع القطعة او العثور عليها⁩ | ⁧مقبرة "بسماتيك" بمنطقة حور محب بسقارة⁩ |
| ⁧وصف القطعة⁩ | ⁧تمثال جالس لأوزيريس برداء المومياء يرتدي تاج الآتف واللحية المستعارة ، ممسكاً بالخطاف والمذبة تحمل قاعدته والعمود الخلفي نقوشاً هيروغليفية لبسامتيك⁩ |

### a08 · PDF page 9 · ⁧تمثال الإلهة ايزيس⁩

| Field | Value |
| --- | --- |
| ⁧اسم القطعة⁩ | ⁧تمثال الإلهة ايزيس⁩ |
| ⁧المدينة الحالية⁩ | ⁧القاهرة⁩ |
| ⁧المتحف الذي يحوي القطعة⁩ | ⁧المتحف المصري بالتحرير⁩ |
| ⁧تاريخ القطعة⁩ | ⁧526-570 ق.م⁩ |
| ⁧الرقم المتحفي للقطعة⁩ | ⁧CG38884⁩ |
| ⁧مواد وتقنيات صنع القطعة⁩ | ⁧حجر "الشست الأخضر" _نحت وصقل⁩ |
| ⁧ابعاد القطعة⁩ | ⁧الارتفاع 89سم – العرض 21سم⁩ |
| ⁧الفترة ، الاسرة الحاكمة⁩ | ⁧العصر المتأخر "الأسرة السادسة والعشرين "⁩ |
| ⁧مكان صنع القطعة او العثور عليها⁩ | ⁧مقبره "بسماتيك" بجوار معبد حور محب في سقاره⁩ |
| ⁧وصف القطعة⁩ | ⁧تمثال مكتمل للإلهة إيزيس جالسة علي العرش ترتدي التاج الحتحوري وقرص الشمس، تُمسك بالعنخ تنتهي القاعدة بنقوش هيروغليفية تحمل ألقاب صاحب المقبرة⁩ |

### a09 · PDF page 10 · ⁧تحتمس الثالث⁩

| Field | Value |
| --- | --- |
| ⁧اسم القطعة⁩ | ⁧تحتمس الثالث⁩ |
| ⁧المدينة الحالية⁩ | ⁧الأقصر⁩ |
| ⁧المتحف الذي يحوي القطعة⁩ | ⁧متحف الأقصر⁩ |
| ⁧تاريخ القطعة⁩ | ⁧1425-1479 ق.م⁩ |
| ⁧الرقم المتحفي للقطعة⁩ | ⁧CG42054⁩ |
| ⁧مواد وتقنيات صنع القطعة⁩ | ⁧حجر "الشست الأخضر"_ نحت مصقول بدقة⁩ |
| ⁧ابعاد القطعة⁩ | ⁧الارتفاع 90.5 سم⁩ |
| ⁧الفترة ، الاسرة الحاكمة⁩ | ⁧عصر الدولة الحديثة " الاسرة الثامنة عشر"⁩ |
| ⁧مكان صنع القطعة او العثور عليها⁩ | ⁧خبيئة الكرنك عام 1904⁩ |
| ⁧وصف القطعة⁩ | ⁧تمثال ملكي يصور الملك تحتمس الثالث في مظهر الشباب يرتدي النمس مزيناً بالكوبرا واللحية المستعارة يرتدي النقبة الملكية بحزام يحمل خرطوشه "من خبر رع" ويقدم القدم اليسرى واليدان بجانب الجسد التمثال مكسور من أسفل الكربتين⁩ |

### a10 · PDF page 11 · ⁧تمثال رو⁩

| Field | Value |
| --- | --- |
| ⁧اسم القطعة⁩ | ⁧تمثال رو⁩ |
| ⁧المدينة الحالية⁩ | ⁧نيويورك ، أمريكا⁩ |
| ⁧المتحف الذي يحوي القطعة⁩ | ⁧المتروبوليتان للفنون⁩ |
| ⁧تاريخ القطعة⁩ | ⁧1400- 1427 ق.م⁩ |
| ⁧الرقم المتحفي للقطعة⁩ | ⁧17.190.1960⁩ |
| ⁧مواد وتقنيات صنع القطعة⁩ | ⁧الحجر الجيري _نحت وتلوين⁩ |
| ⁧ابعاد القطعة⁩ | ⁧الارتفاع 31.5 سم - العرض 16.3 سم⁩ |
| ⁧الفترة ، الاسرة الحاكمة⁩ | ⁧عصر الدولة الحديثة "الاسرة الثامنة عشر"⁩ |
| ⁧مكان صنع القطعة او العثور عليها⁩ | ⁧مقبرته بطيبة الغربية (ذراع أبو النجا)⁩ |
| ⁧وصف القطعة⁩ | ⁧تمثال ملون "للكاتب رو" بحالة جيده يظهر فيها "رو" بشعر مستعار مصفف ويحمل لوحة نُقش عليها عينا حورس وسبعة أسطر هيروغليفية لترنيمه الشمس⁩ |

### a11 · PDF page 12 · ⁧لوحة حجر رشيد⁩

| Field | Value |
| --- | --- |
| ⁧اسم القطعة⁩ | ⁧لوحة حجر رشيد⁩ |
| ⁧المدينة الحالية⁩ | ⁧لندن⁩ |
| ⁧المتحف الذي يحوي القطعة⁩ | ⁧المتحف البريطاني⁩ |
| ⁧تاريخ القطعة⁩ | ⁧196 قبل الميلاد⁩ |
| ⁧الرقم المتحفي للقطعة⁩ | ⁧EA24⁩ |
| ⁧مواد وتقنيات صنع القطعة⁩ | ⁧حجر الديوريت_ نحت وصقل _حفر للنصوص⁩ |
| ⁧ابعاد القطعة⁩ | ⁧الارتفاع 112.30 سم – العرض 75.70 سم⁩ |
| ⁧الفترة ، الاسرة الحاكمة⁩ | ⁧العصر البطلمى عهد" بطليموس الخامس"⁩ |
| ⁧مكان صنع القطعة او العثور عليها⁩ | ⁧شمال الإسكندرية بالقرب من مدينة رشيد عام ١٧٩٩⁩ |
| ⁧وصف القطعة⁩ | ⁧جزء مكسور من لوحة رمادية داكنة، تحمل مرسوماً ملكياً صدر عام ١٩٦ق.م تحتوي اللوحه علي نصاً واحداً مكتوب بثلاث خطوط "هيروغليفى- ديموطيقى- يوناني" والمرسوم عبارة عن شُكر من الكهنة للملك⁩ |

### a12 · PDF page 13 · ⁧رأس للمعبودة حتحور⁩

| Field | Value |
| --- | --- |
| ⁧اسم القطعة⁩ | ⁧رأس للمعبودة حتحور⁩ |
| ⁧المدينة الحالية⁩ | ⁧الجيزة⁩ |
| ⁧المتحف الذي يحوي القطعة⁩ | ⁧المتحف المصري الكبير⁩ |
| ⁧تاريخ القطعة⁩ | ⁧1323-1332 قبل الميلاد⁩ |
| ⁧الرقم المتحفي للقطعة⁩ | ⁧106⁩ |
| ⁧مواد وتقنيات صنع القطعة⁩ | ⁧خشب منحوت ومذهب_عيون مطعمة بالزجاج واللازورد _قرون نحاسيه مغطاه براتنج أسود⁩ |
| ⁧ابعاد القطعة⁩ | ⁧الارتفاع 92سم - العرض 40سم⁩ |
| ⁧الفترة ، الاسرة الحاكمة⁩ | ⁧الدولة الحديثة "الأسرة الثامنة عشر"⁩ |
| ⁧مكان صنع القطعة او العثور عليها⁩ | ⁧عثر عليها عام ١٩٢٢ داخل غرفه بمقبرة الملك توت عنخ آمون حاميه للمقصورة الكانوبية⁩ |
| ⁧وصف القطعة⁩ | ⁧رأس بقره مذهب الوجه والأذنين بنصف عنق وقاعده مطلية باللون الأسود تمتاز بعيون واسعه كُحلت بخطوط سوداء بارزه، ويرتفع منها قرنان نحاسيان طويلان⁩ |

### a13 · PDF page 14 · ⁧تمثال للإله حورس يحمي الملك⁩

| Field | Value |
| --- | --- |
| ⁧اسم القطعة⁩ | ⁧تمثال للإله حورس يحمي الملك⁩ |
| ⁧المدينة الحالية⁩ | ⁧نيويورك⁩ |
| ⁧المتحف الذي يحوي القطعة⁩ | ⁧متحف المتروبوليتان⁩ |
| ⁧تاريخ القطعة⁩ | ⁧343-360 قبل الميلاد⁩ |
| ⁧الرقم المتحفي للقطعة⁩ | ⁧34.2.1⁩ |
| ⁧مواد وتقنيات صنع القطعة⁩ | ⁧الحجر الجيري⁩ |
| ⁧ابعاد القطعة⁩ | ⁧الارتفاع 72سم - العرض 20سم⁩ |
| ⁧الفترة ، الاسرة الحاكمة⁩ | ⁧الاسرة الثلاثون في عهد نختنبو الثاني⁩ |
| ⁧مكان صنع القطعة او العثور عليها⁩ | ⁧هليوبلس⁩ |
| ⁧وصف القطعة⁩ | ⁧يقف الاله حورس يحمي الملك يعلو راس الصقر التاج المزدوج⁩ |

### a14 · PDF page 15 · ⁧تمثال الكاهن رع نفر⁩

| Field | Value |
| --- | --- |
| ⁧اسم القطعة⁩ | ⁧تمثال الكاهن رع نفر⁩ |
| ⁧المدينة الحالية⁩ | ⁧القاهرة⁩ |
| ⁧المتحف الذي يحوي القطعة⁩ | ⁧المتحف المصري بالتحرير⁩ |
| ⁧تاريخ القطعة⁩ | ⁧2500_2465 قبل ميلادي⁩ |
| ⁧الرقم المتحفي للقطعة⁩ | ⁧JE 10063⁩ |
| ⁧مواد وتقنيات صنع القطعة⁩ | ⁧الحجر الجيري الملون _ نحت وتلوين⁩ |
| ⁧ابعاد القطعة⁩ | ⁧الارتفاع 178سم⁩ |
| ⁧الفترة ، الاسرة الحاكمة⁩ | ⁧الدولة القديمة "اواخر الأسرة الرابعة وبداية الاسرة الخامسة "⁩ |
| ⁧مكان صنع القطعة او العثور عليها⁩ | ⁧سرداب مصطبته في سقاره⁩ |
| ⁧وصف القطعة⁩ | ⁧تمثال الكاهن الأكبر "رع نفر" مقدم الساق اليسرى للأمام يرتدي شعراً مستعاراً ونقبه قصيره بحزام ملامحه جاده ويستند لعمود دعم خلفي⁩ |

### a15 · PDF page 16 · ⁧تمثال الإلهة سرقت⁩

| Field | Value |
| --- | --- |
| ⁧اسم القطعة⁩ | ⁧تمثال الإلهة سرقت⁩ |
| ⁧المدينة الحالية⁩ | ⁧الجيزة⁩ |
| ⁧المتحف الذي يحوي القطعة⁩ | ⁧المتحف المصري الكبير⁩ |
| ⁧تاريخ القطعة⁩ | ⁧1323_1323ق.م⁩ |
| ⁧الرقم المتحفي للقطعة⁩ | ⁧JE 60686⁩ |
| ⁧مواد وتقنيات صنع القطعة⁩ | ⁧خشب مذهب_ نحت وتطعيم⁩ |
| ⁧ابعاد القطعة⁩ | ⁧الارتفاع 90سم⁩ |
| ⁧الفترة ، الاسرة الحاكمة⁩ | ⁧الدولة الحديثة "الأسرة الثامنة عشر"⁩ |
| ⁧مكان صنع القطعة او العثور عليها⁩ | ⁧الأقصر، وادي الملوك، مقبرة الملك توت عنخ آمون⁩ |
| ⁧وصف القطعة⁩ | ⁧امرأة رشيقة مادّه ذراعيها للحماية، ترتدي ثوباً ويعلو رأسها عقرب ، الملامح دقيقة جداً⁩ |

### a16 · PDF page 17 · ⁧تمثال الالهة تاورت⁩

| Field | Value |
| --- | --- |
| ⁧اسم القطعة⁩ | ⁧تمثال الالهة تاورت⁩ |
| ⁧المدينة الحالية⁩ | ⁧القاهرة⁩ |
| ⁧المتحف الذي يحوي القطعة⁩ | ⁧المتحف المصري بالتحرير⁩ |
| ⁧تاريخ القطعة⁩ | ⁧525-664 قبل ميلادي⁩ |
| ⁧الرقم المتحفي للقطعة⁩ | ⁧CG 39184⁩ |
| ⁧مواد وتقنيات صنع القطعة⁩ | ⁧حجرالشست الاسود⁩ |
| ⁧ابعاد القطعة⁩ | ⁧الارتفاع 96 سم⁩ |
| ⁧الفترة ، الاسرة الحاكمة⁩ | ⁧العصر المتأخر "الاسر السادسة و العشرين"⁩ |
| ⁧مكان صنع القطعة او العثور عليها⁩ | ⁧الأقصر " معبد الكرنك "⁩ |
| ⁧وصف القطعة⁩ | ⁧يدمج بين كائنات قوية لحماية الأمومة رأس أنثى فرس نهر بملامح لبؤة، وجسد ممتلئ ذو صدر مترهل وبطن بارز يرمز للخصوبة، يستند بمخالبه الأمامية على رموز الـ "سا" تعني الحماية⁩ |

### a17 · PDF page 18 · ⁧برديه ماحربري (كتاب الموتى )⁩

| Field | Value |
| --- | --- |
| ⁧اسم القطعة⁩ | ⁧برديه ماحربري (كتاب الموتى )⁩ |
| ⁧المدينة الحالية⁩ | ⁧القاهرة⁩ |
| ⁧المتحف الذي يحوي القطعة⁩ | ⁧متحف المصري بالتحرير⁩ |
| ⁧تاريخ القطعة⁩ | ⁧1400-1427 قبل الميلاد⁩ |
| ⁧الرقم المتحفي للقطعة⁩ | ⁧JE2400⁩ |
| ⁧مواد وتقنيات صنع القطعة⁩ | ⁧ورق البردي، الوان ، حبر طبيعي⁩ |
| ⁧ابعاد القطعة⁩ | ⁧الارتفاع حوالي 29سم⁩ |
| ⁧الفترة ، الاسرة الحاكمة⁩ | ⁧الدولة الحديثة "الأسرة الثامنة عشر"⁩ |
| ⁧مكان صنع القطعة او العثور عليها⁩ | ⁧الأقصر، وادي الملوك⁩ |
| ⁧وصف القطعة⁩ | ⁧جزء من برديه جنائزية ملونة يظهر فيها النبيل "حرمابري" في وضع التعبد أمام سبع أبقار وثور مقدس موزعين داخل مربعات مع موائد قرابين تحيط بهم نصوص هيروغليفية رأسيه⁩ |

### a18 · PDF page 19 · ⁧تمثال كتله نذري "للكاهن نب نفر"⁩

| Field | Value |
| --- | --- |
| ⁧اسم القطعة⁩ | ⁧تمثال كتله نذري "للكاهن نب نفر"⁩ |
| ⁧المدينة الحالية⁩ | ⁧اسوان⁩ |
| ⁧المتحف الذي يحوي القطعة⁩ | ⁧متحف التماسيح⁩ |
| ⁧تاريخ القطعة⁩ | ⁧1353-1391 قبل الميلاد⁩ |
| ⁧الرقم المتحفي للقطعة⁩ | ⁧J136⁩ |
| ⁧مواد وتقنيات صنع القطعة⁩ | ⁧الجرانيت الاسود_ نحت بارز ونحت غائر⁩ |
| ⁧ابعاد القطعة⁩ | ⁧55سم⁩ |
| ⁧الفترة ، الاسرة الحاكمة⁩ | ⁧الدولة الحديثة "الاسرة الثامنة عشر "⁩ |
| ⁧مكان صنع القطعة او العثور عليها⁩ | ⁧عثر عليها في منطقه الدمامشة التابعه لمركز أرمنت بمحافظة الأقصر⁩ |
| ⁧وصف القطعة⁩ | ⁧كتله من الجرانيت الأسود يعلوها تمساحان متجاوران للمعبود سوبك ، يتوسط اللوح وجه المعبودة حتحور مع نصوص هيروغليفية للكاهن " نب نفر" وعائلته⁩ |

### a19 · PDF page 20 · ⁧رأس الملكة نفرتيتي⁩

| Field | Value |
| --- | --- |
| ⁧اسم القطعة⁩ | ⁧رأس الملكة نفرتيتي⁩ |
| ⁧المدينة الحالية⁩ | ⁧برلين ، ألمانيا⁩ |
| ⁧المتحف الذي يحوي القطعة⁩ | ⁧متحف برلين الجديد⁩ |
| ⁧تاريخ القطعة⁩ | ⁧1345 قبل الميلاد⁩ |
| ⁧الرقم المتحفي للقطعة⁩ | ⁧ÄM 21300⁩ |
| ⁧مواد وتقنيات صنع القطعة⁩ | ⁧الحجر الجيري _ جص⁩ |
| ⁧ابعاد القطعة⁩ | ⁧الارتفاع 48سم – العرض 24.5سم⁩ |
| ⁧الفترة ، الاسرة الحاكمة⁩ | ⁧الدولة الحديثة "الأسرة الثامنة عشرة"⁩ |
| ⁧مكان صنع القطعة او العثور عليها⁩ | ⁧ورشة النحات تحتمس بتل العمارنة عام 19١٢⁩ |
| ⁧وصف القطعة⁩ | ⁧منحوتة نصفية للملكة نفرتيتي، بملامح دقيقة ورقبة مشدودة ترتدي تاجاً أزرق طويلاً مسطح القمة ,العين اليمني مطّعمة بحدقة من الكوارتز الأسود الثابت بشمع العسل ,بينما تفتقر العين اليسرى إلى أي تطعيم وتظهر فارغة⁩ |

### a20 · PDF page 21 · ⁧لوحة حورس السحرية⁩

| Field | Value |
| --- | --- |
| ⁧اسم القطعة⁩ | ⁧لوحة حورس السحرية⁩ |
| ⁧المدينة الحالية⁩ | ⁧نيويورك⁩ |
| ⁧المتحف الذي يحوي القطعة⁩ | ⁧المتروبوليتان للفنون⁩ |
| ⁧تاريخ القطعة⁩ | ⁧323-280ق.م⁩ |
| ⁧الرقم المتحفي للقطعة⁩ | ⁧20.2.23⁩ |
| ⁧مواد وتقنيات صنع القطعة⁩ | ⁧حجر الشست الأخضر الداكن _ نحت بارز ونحت غائر⁩ |
| ⁧ابعاد القطعة⁩ | ⁧الارتفاع 83.5سم. العرض 33.5سم⁩ |
| ⁧الفترة ، الاسرة الحاكمة⁩ | ⁧العصر البطلمى⁩ |
| ⁧مكان صنع القطعة او العثور عليها⁩ | *(empty cell)* |
| ⁧وصف القطعة⁩ | *(empty cell)* |

### a21 · PDF page 22 · ⁧تمثال للمعبودة باستت⁩

| Field | Value |
| --- | --- |
| ⁧اسم القطعة⁩ | ⁧تمثال للمعبودة باستت⁩ |
| ⁧المدينة الحالية⁩ | ⁧نيويورك⁩ |
| ⁧المتحف الذي يحوي القطعة⁩ | ⁧المتروبوليتان للفنون⁩ |
| ⁧تاريخ القطعة⁩ | ⁧بين 332 إلى 30 قبل الميلاد⁩ |
| ⁧الرقم المتحفي للقطعة⁩ | ⁧56.16.1⁩ |
| ⁧مواد وتقنيات صنع القطعة⁩ | ⁧برونز⁩ |
| ⁧ابعاد القطعة⁩ | ⁧ارتفاع 27.4 سم⁩ |
| ⁧الفترة ، الاسرة الحاكمة⁩ | ⁧العصر البطلمي⁩ |
| ⁧مكان صنع القطعة او العثور عليها⁩ | ⁧غير معروف⁩ |
| ⁧وصف القطعة⁩ | ⁧قطة تجلس في وضعية رأسية مهيبة فوق قوائمها، وأبدع النحات في إظهار تفاصيل عضلاتها المرنة ومخالبها الكبيرة لتوضيح قوتها الفطرية وحيويتها⁩ |

## Appendix B — Verification log

- 22/22 pages rendered; 21/21 artifact pages compared field-by-field against zoomed images.
- 69 cells containing digits were checked for left-to-right order; all 69 are consistent with the stored order.
- Cell boundaries: all 21 pages confirmed; on a12 (p.13) the find-place cell ends with a descriptive phrase and on a08 (p.9) the find-place wraps onto a second line — both are as printed.
- Empty cells: only page 21 (find-place, description).
- Page 1: only the empty template.
- Original PDF: untouched; SHA-256 re-checked after all work (`ad159361e57e41a8411585ffcc451b16330750b0677250830913b78f98d6b1f3`).
