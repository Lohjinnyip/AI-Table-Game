# Semakan ejaan Jawi / Jawi proofreading sheet

Permainan Meja AI (AI Table Game) · untuk kanak-kanak 5 hingga 12 tahun · Terengganu

## Panduan untuk penyemak

Assalamualaikum dan terima kasih, tuan/puan.

Lembaran ini mengandungi semua ayat dan perkataan Jawi dalam sebuah permainan di meja sentuh bulat. Kanak-kanak akan membacanya, jadi ejaannya mesti betul. Ejaan mengikut DBP (Pedoman Umum Ejaan Jawi).

Cara menyemak:

1. Setiap baris ada tulisan **Rumi** dan tulisan **Jawi**. Baca tulisan Jawi.
2. Jika ejaan Jawi betul, tandakan **✓** dalam ruang "Betul?".
3. Jika ada yang salah, tulis ejaan yang betul dalam ruang "Pembetulan". Mohon tulis seluruh perkataan itu (atau seluruh ayat).
4. Mohon **jangan ubah** dua perkara ini:
   - Perkataan dalam kurungan seperti **{a}**, **{bug}** atau **{veg}**. Permainan akan menggantikannya dengan nama benda dalam Jawi. Biarkan seperti asal.
   - Perkataan **AI** dalam huruf Latin. Ini memang sengaja.
5. Mulakan dengan bahagian **"Perlu diperiksa dahulu"**. Di situ ada perkataan yang kami kurang pasti.
6. Tanda soal ialah ؟ dan koma ialah ،. Titik (.) dan tanda seru (!) kekal. Kata ganda ditulis dengan ٢ (contoh کورا٢) atau dengan sempang (contoh برتوروت-توروت).
7. Jika ayat Rumi itu sendiri kurang sesuai untuk kanak-kanak, tuan/puan boleh tulis cadangan juga. Ini tidak wajib.

Tanda **\*** pada nombor bermakna baris itu ada dalam senarai "Perlu diperiksa dahulu".

### Guide (English, for the person handing this over)

This sheet lists every Jawi line and word that children see in the game, so a Jawi reader (for example a teacher or ustaz/ustazah in Terengganu) can check it before children use the table. Spelling is meant to follow DBP (Pedoman Umum Ejaan Jawi).

- The reader ticks ✓ if a line is right, or writes the corrected Jawi in "Pembetulan".
- Words in curly brackets such as {a} or {bug} are filled in by the game and must stay as they are. "AI" stays in Latin letters on purpose.
- Start with "Perlu diperiksa dahulu / Check these first": the words already marked "check" in the file, plus what our own first pass flagged, each with a reason and how sure we are (yakin = sure, mungkin = unsure).
- Sections 1 to 5 hold all 655 rows of `game/lang/jawi.tsv`, grouped by where they appear, numbered 1 to 655. Section 6 holds the 63 Jawi words written straight into the three Jawi games' scripts (not in jawi.tsv).
- To bring corrections back: in `game/lang/jawi.tsv`, find the row by its Rumi text and change the Jawi (second column). Section 6 words are in `game/scripts/play_jawi_huruf.gd`, `play_jawi_padan.gd` and `play_jawi_susun.gd`. A word used in several lines (e.g. "hajat") should be changed in every line.
- Printing: open this file in a Markdown viewer (for example VS Code preview) and print, or export to PDF. The tables have only five columns so they fit a portrait page.

First-pass result: no empty Jawi cells, no missing or changed {placeholders}, no Latin letters other than "AI", no stray or double spaces, every ? is ؟ and every , is ، , and each Malay word is spelled the same way everywhere it appears (504 different words). The flags below are the only things found.

## Perlu diperiksa dahulu / Check these first

### A. Sudah ditanda "check" dalam fail (8 baris) / Already marked "check" in the file (8 rows)

| No. | Rumi | Jawi | Sebab / Reason | Betul? (✓) | Pembetulan |
|---:|---|---|---|:---:|---|
| 278 | Satu soalan bezakan {a} dan {b}. | ساتو سوءالن بيذاکن {a} دان {b}. | Daripada beza بيذا + -kan. Pendapat kami: بيذاکن betul (yakin).<br>*From beza بيذا + -kan. Our view: correct (sure).* | | |
| 452 | Hmm. Saya belum nampak itu. | هم. ساي بلوم نمڤق ايت. | "Hmm" ialah bunyi, bukan perkataan. هم boleh dibaca "ham"; patut kekal هم, atau همم? Pendapat kami: boleh kekal (mungkin).<br>*"Hmm" is a sound. هم could be read "ham"; keep it or write همم? Our view: probably fine.* | | |
| 454 | Hmm. Boleh kamu tunjuk yang itu? | هم. بوليه کامو تونجوق يڠ ايت؟ | "Hmm" ialah bunyi, bukan perkataan. هم boleh dibaca "ham"; patut kekal هم, atau همم? Pendapat kami: boleh kekal (mungkin).<br>*"Hmm" is a sound. هم could be read "ham"; keep it or write همم? Our view: probably fine.* | | |
| 519 | Boleh kamu letak tanda di gerai saya? | بوليه کامو لتق تندا د ݢراي ساي؟ | letak = لتق (e pepet, tidak ditulis). Pendapat kami: betul (yakin).<br>*letak = لتق (schwa not written). Our view: correct (sure).* | | |
| 520 | Jom namakan barang! | جوم ناماکن بارڠ! | nama نام + -kan: alif kembali sebelum akhiran, seperti باچ → باچاکن. Pendapat kami: ناماکن betul (yakin).<br>*nama + -kan restores the alif (like باچاکن). Our view: correct (sure).* | | |
| 576 | baju-T | باجو-تي | Huruf T ditulis تي. Pendapat kami: munasabah; tuan/puan boleh pilih gaya lain (mungkin).<br>*The letter T written تي. Our view: reasonable (unsure).* | | |
| 603 | bujur | بوجور | Laman PRPM menunjukkan بوجو; ejaan biasa بوجور. Pendapat kami: بوجور betul (yakin).<br>*PRPM showed بوجو; usual spelling is بوجور. Our view: correct (sure).* | | |
| 609 | sotong kurita | سوتوڠ کوريتا | Tidak dijumpai dalam PRPM; dieja ikut hukum. Pendapat kami: کوريتا munasabah (mungkin).<br>*Not in PRPM; spelled by the rules. Our view: probably right.* | | |

### B. Dapatan semakan pertama: ejaan (9 baris) / First pass: spelling (9 rows)

| No. | Rumi | Jawi | Sebab / Reason | Betul? (✓) | Pembetulan |
|---:|---|---|---|:---:|---|
| 257 | Eh! Ganjaran pergi mana? | ايه! ݢنجرن ڤرݢي مان؟ | Dibetulkan daripada إيه (alif hamzah di bawah) kepada ايه. Sila sahkan. (yakin)<br>*Changed from إيه to ايه, the usual Malay Jawi; please confirm. (sure)* | | |
| 461 | Boleh saya buat hajat ini? | بوليه ساي بوات حاجة اين؟ | "hajat" dieja حاجة (ta marbutah). Ada juga ejaan حاجت. Sila sahkan ejaan DBP. (mungkin, keutamaan rendah)<br>*"hajat" spelled with ة; حاجت is also seen. Please confirm the DBP form. (unsure, low priority)* | | |
| 463 | Hajat {paint}! Macam mana? | حاجة {paint}! ماچم مان؟ | "hajat" dieja حاجة (ta marbutah). Ada juga ejaan حاجت. Sila sahkan ejaan DBP. (mungkin, keutamaan rendah)<br>*"hajat" spelled with ة; حاجت is also seen. Please confirm the DBP form. (unsure, low priority)* | | |
| 472 | Boleh saya buat keenam-enam hajat? | بوليه ساي بوات کأنم-انم حاجة؟ | "hajat" dieja حاجة (ta marbutah). Ada juga ejaan حاجت. Sila sahkan ejaan DBP. (mungkin, keutamaan rendah)<br>*"hajat" spelled with ة; حاجت is also seen. Please confirm the DBP form. (unsure, low priority)* | | |
| 473 | Enam hajat! Boleh kita buat semua? | انم حاجة! بوليه کيت بوات سموا؟ | "hajat" dieja حاجة (ta marbutah). Ada juga ejaan حاجت. Sila sahkan ejaan DBP. (mungkin, keutamaan rendah)<br>*"hajat" spelled with ة; حاجت is also seen. Please confirm the DBP form. (unsure, low priority)* | | |
| 474 | Banyak hajat. Saya mula di mana? | باڽق حاجة. ساي مولا د مان؟ | "hajat" dieja حاجة (ta marbutah). Ada juga ejaan حاجت. Sila sahkan ejaan DBP. (mungkin, keutamaan rendah)<br>*"hajat" spelled with ة; حاجت is also seen. Please confirm the DBP form. (unsure, low priority)* | | |
| 633 | daun mapel | داءون ماڤيل | "mapel" ditulis ماڤيل (ي = e taling). Jika e di sini e pepet, ejaan ماڤل. (mungkin)<br>*ي marks a clear "é"; if this e is a schwa, ماڤل. (unsure)* | | |
| 640 | bunga loceng biru | بوڠا لوچيڠ بيرو | "loceng" ditulis لوچيڠ (ي = e taling). Jika e di sini e pepet, ejaan لوچڠ. (mungkin)<br>*ي marks a clear "é"; if this e is a schwa, لوچڠ. (unsure)* | | |
| 655 | reben | ريبين | "reben" ditulis ريبين (dua-dua e sebagai e taling). Jika e kedua e pepet, ejaan ريبن. (mungkin)<br>*Both e written as clear "é"; if the second is a schwa, ريبن. (unsure)* | | |

### C. Sudah dibetulkan oleh pembangun / Already fixed by the developer

Tiada apa perlu dibuat untuk baris ini; ia disenaraikan supaya tuan/puan tahu. *Nothing to do for these; listed so the reader knows.*

- No. 154, 156, 160, 161, 164, 235, 444: aksara tersembunyi selepas جوݢ telah dibuang. *A hidden character after جوݢ was removed.*
- No. 347, 475: ayat yang bermula dengan "AI" kini dipaparkan dari kanan ke kiri, "AI" di awal ayat. *Lines starting with "AI" now read right to left, with "AI" at the start.*
- No. 257: "Eh" kini dieja ايه (dahulu إيه). Sila sahkan di bahagian B. *"Eh" is now ايه (was إيه); please confirm it in section B.*

### D. Soalan gaya / A style question

Kata ganda ditulis dengan dua cara dalam permainan ini: dengan ٢ (contoh کورا٢, سام٢; No. 41, 139, 197, 404, 498, 584, 586, 593, 594, 610, 614, 623, 645) dan dengan sempang (contoh برتوروت-توروت, کأمڤت-امڤت; No. 105, 108, 283, 296, 422, 472). Adakah ini sesuai untuk kanak-kanak, atau patut satu cara sahaja? Jawapan: ______________________

*Reduplicated words use ٢ in some rows and a written-out hyphen form in others (mostly words with ke-/-nya). This follows PRPM, but the reader may prefer one style for young readers.*

## Semua baris / All rows

### 1. Skrin mula, tetapan dan pengenalan robot / Start screen, settings and the robot's first line

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 1 | Cara bermain | چارا برماءين | | |
| 2 | Berapa ramai pemain? | براڤ راماي ڤماءين؟ | | |
| 3 | Bahasa Melayu | بهاس ملايو | | |
| 4 | Saya AI. Saya belajar daripada contoh. | ساي AI. ساي بلاجر درڤد چونتوه. | | |
| 5 | AI | AI | | |
| 6 | Jawi | جاوي | | |

### 2. Nama permainan (menu) / Game names on the menu

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 7 | Dua tukang masak | دوا توکڠ ماسق | | |
| 8 | Kedai buah | کداي بواه | | |
| 9 | Cari serangga | چاري سرڠݢ | | |
| 10 | Robot tukang kebun | روبوت توکڠ کبون | | |
| 11 | Pakaikan anak patung | ڤاکايکن انق ڤاتوڠ | | |
| 12 | Naik kereta api | ناءيق کريتا اڤي | | |
| 13 | Anak anjing robot | انق انجيڠ روبوت | | |
| 14 | Kolam batu | کولم باتو | | |
| 15 | Jalan sibuk | جالن سيبوق | | |
| 16 | Pertunjukan haiwan | ڤرتونجوقن حيوان | | |
| 17 | Padang bunga | ڤادڠ بوڠا | | |
| 18 | Meja lukisan | ميجا لوکيسن | | |
| 19 | Cipta makhluk | چيڤتا مخلوق | | |
| 20 | Berkelah | برکيله | | |
| 21 | Bilik mainan | بيليق ماءينن | | |
| 22 | Huruf Jawi | حروف جاوي | | |
| 23 | Pasar Payang | ڤاسر ڤايڠ | | |
| 24 | Pantai Batu Buruk | ڤنتاي باتو بوروق | | |

## 3. Ayat robot dalam permainan AI / Robot lines in the AI games

### 3.1 Permainan 1: Dua tukang masak / Game 1: Two cooks

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 25 | Boleh tunjuk saya jenis ini? | بوليه تونجوق ساي جنيس اين؟ | | |
| 26 | Macam mana kamu buat yang ini? | ماچم مان کامو بوات يڠ اين؟ | | |
| 27 | Boleh saya belajar gaya ini? | بوليه ساي بلاجر ݢاي اين؟ | | |
| 28 | Sekarang saya tahu. Saya tiru gaya kamu. | سکارڠ ساي تاهو. ساي تيرو ݢاي کامو. | | |
| 29 | Contoh kamu ajar saya gaya ini. | چونتوه کامو اجر ساي ݢاي اين. | | |
| 30 | Sekarang saya tahu. Benda baru pun sesuai. | سکارڠ ساي تاهو. بندا بارو ڤون سسواي. | | |
| 31 | Boleh tukang masak peraturan siapkan satu? | بوليه توکڠ ماسق ڤراتورن سياڤکن ساتو؟ | | |
| 32 | Kenapa tukang masak peraturan berhenti? | کناڤ توکڠ ماسق ڤراتورن برهنتي؟ | | |
| 33 | Apa ada pada kadnya? | اڤ اد ڤد کدڽ؟ | | |
| 34 | Sekarang saya tahu. Orang tulis peraturan. | سکارڠ ساي تاهو. اورڠ توليس ڤراتورن. | | |
| 35 | Sekarang saya tahu. Ia cuma tahu kadnya. | سکارڠ ساي تاهو. اي چوما تاهو کدڽ. | | |
| 36 | Sekarang saya tahu. Kamu betulkan kadnya. | سکارڠ ساي تاهو. کامو بتولکن کدڽ. | | |
| 37 | Ada pelanggan! Mereka nak apa? | اد ڤلڠݢن! مريک نق اڤ؟ | | |
| 38 | Boleh kita buat pesanan mereka? | بوليه کيت بوات ڤسنن مريک؟ | | |
| 39 | Siapa boleh buat pesanan ini? | سياڤا بوليه بوات ڤسنن اين؟ | | |
| 40 | Sekarang saya tahu. Kita semak dulu. | سکارڠ ساي تاهو. کيت سيمق دولو. | | |
| 41 | Sekarang saya tahu. Saya tengok pesanan betul-betul. | سکارڠ ساي تاهو. ساي تيڠوق ڤسنن بتول٢. | | |
| 42 | Sekarang saya tahu. Peraturan dan belajar membantu. | سکارڠ ساي تاهو. ڤراتورن دان بلاجر ممبنتو. | | |
| 43 | Macam mana nak buat sandwic? | ماچم مان نق بوات سندويچ؟ | | |
| 44 | Boleh tunjuk saya satu sandwic? | بوليه تونجوق ساي ساتو سندويچ؟ | | |
| 45 | Apa ada dalam sandwic? | اڤ اد دالم سندويچ؟ | | |
| 46 | Saya guna {new}. Saya belajar daripada kamu. | ساي ݢونا {new}. ساي بلاجر درڤد کامو. | | |
| 47 | Sandwic kamu ajar saya. Saya guna {new}. | سندويچ کامو اجر ساي. ساي ݢونا {new}. | | |
| 48 | {new} pun sesuai, macam kamu punya. | {new} ڤون سسواي، ماچم کامو ڤوڽا. | | |
| 49 | Boleh tukang masak peraturan buat yang baru? | بوليه توکڠ ماسق ڤراتورن بوات يڠ بارو؟ | | |
| 50 | Kalau ada yang habis? | کالاو اد يڠ هابيس؟ | | |
| 51 | Tukang masak mana boleh buat yang baru? | توکڠ ماسق مان بوليه بوات يڠ بارو؟ | | |
| 52 | Contoh bantu saya buat yang baru. | چونتوه بنتو ساي بوات يڠ بارو. | | |
| 53 | Saya guna {new}. Jenisnya sama. | ساي ݢونا {new}. جنيسڽ سام. | | |
| 54 | Contoh ajar saya. {new} pun boleh. | چونتوه اجر ساي. {new} ڤون بوليه. | | |
| 55 | Siapa betulkan kad tukang masak itu? | سياڤا بتولکن کد توکڠ ماسق ايت؟ | | |
| 56 | Tukang masak peraturan tersekat. Kenapa? | توکڠ ماسق ڤراتورن ترسکت. کناڤ؟ | | |
| 57 | Siapa boleh tolong tukang masak peraturan? | سياڤا بوليه تولوڠ توکڠ ماسق ڤراتورن؟ | | |
| 58 | Sekarang saya tahu. Orang yang tulis peraturan. | سکارڠ ساي تاهو. اورڠ يڠ توليس ڤراتورن. | | |
| 59 | Sekarang saya tahu. Kadnya tiada {new}. | سکارڠ ساي تاهو. کدڽ تياد {new}. | | |
| 60 | Kamu tulis {new} pada kadnya. | کامو توليس {new} ڤد کدڽ. | | |
| 61 | Ada pelanggan! Saya patut buat apa? | اد ڤلڠݢن! ساي ڤاتوت بوات اڤ؟ | | |
| 62 | Kafe sudah buka. Mereka nak apa? | کافي سوده بوک. مريک نق اڤ؟ | | |
| 63 | Boleh beritahu saya pesanannya? | بوليه بريتاهو ساي ڤسننڽ؟ | | |
| 64 | Minta dengan jelas bantu saya buat betul. | مينتا دڠن جلس بنتو ساي بوات بتول. | | |
| 65 | Kamu minta, saya buat, kamu semak. | کامو مينتا، ساي بوات، کامو سيمق. | | |
| 66 | Sekarang saya tahu. Orang semak apa AI buat. | سکارڠ ساي تاهو. اورڠ سيمق اڤ AI بوات. | | |
| 67 | Ada yang tiada, jadi saya teka. | اد يڠ تياد، جادي ساي تکا. | | |
| 68 | Oh, nampak sama. Saya betulkan. | اوه، نمڤق سام. ساي بتولکن. | | |

### 3.2 Permainan 2: Kedai buah / Game 2: Fruit shop

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 69 | Buah mana satu epal? | بواه مان ساتو ايڤل؟ | | |
| 70 | Boleh tunjuk saya epal? | بوليه تونجوق ساي ايڤل؟ | | |
| 71 | Ini epal, atau bukan? | اين ايڤل، اتاو بوکن؟ | | |
| 72 | Sekarang saya kenal epal daripada contoh kamu. | سکارڠ ساي کنل ايڤل درڤد چونتوه کامو. | | |
| 73 | Oh, semua ini epal. | اوه، سموا اين ايڤل. | | |
| 74 | Saya belajar epal daripada pemberian kamu. | ساي بلاجر ايڤل درڤد ڤمبرين کامو. | | |
| 75 | Boleh tunjuk saya {fruit}? | بوليه تونجوق ساي {fruit}؟ | | |
| 76 | Yang mana satu {fruit}? | يڠ مان ساتو {fruit}؟ | | |
| 77 | Saya nak belajar kenal {fruit}. | ساي نق بلاجر کنل {fruit}. | | |
| 78 | Sekarang saya kenal {fruit} daripada contoh kamu. | سکارڠ ساي کنل {fruit} درڤد چونتوه کامو. | | |
| 79 | Oh, semua ini {fruit}. | اوه، سموا اين {fruit}. | | |
| 80 | Saya belajar {fruit} daripada pemberian kamu. | ساي بلاجر {fruit} درڤد ڤمبرين کامو. | | |
| 81 | Robot mana akan belajar lebih? | روبوت مان اکن بلاجر لبيه؟ | | |
| 82 | Satu robot tidur. Siapa belajar lebih? | ساتو روبوت تيدور. سياڤا بلاجر لبيه؟ | | |
| 83 | Berapa epal patut saya tengok? | براڤ ايڤل ڤاتوت ساي تيڠوق؟ | | |
| 84 | Lebih banyak contoh, lebih banyak saya belajar. | لبيه باڽق چونتوه، لبيه باڽق ساي بلاجر. | | |
| 85 | Lebih banyak contoh bantu robot. | لبيه باڽق چونتوه بنتو روبوت. | | |
| 86 | Sekarang saya tahu. Lebih banyak lebih baik. | سکارڠ ساي تاهو. لبيه باڽق لبيه باءيق. | | |
| 87 | Apa patut saya jual? | اڤ ڤاتوت ساي جوال؟ | | |
| 88 | Kedai saya patut jual apa hari ini? | کداي ساي ڤاتوت جوال اڤ هاري اين؟ | | |
| 89 | Peraturan mana patut saya belajar? | ڤراتورن مان ڤاتوت ساي بلاجر؟ | | |
| 90 | Sekarang saya kenal {rule}. | سکارڠ ساي کنل {rule}. | | |
| 91 | Kamu pilih {rule}, jadi saya belajar. | کامو ڤيليه {rule}، جادي ساي بلاجر. | | |
| 92 | Saya belajar apa kamu pilih. Hari ini, {rule}. | ساي بلاجر اڤ کامو ڤيليه. هاري اين، {rule}. | | |
| 93 | Macam mana nak pandu di jalan ini? | ماچم مان نق ڤندو د جالن اين؟ | | |
| 94 | Boleh tunjuk saya cara memandu? | بوليه تونجوق ساي چارا ممندو؟ | | |
| 95 | Kereta buah saya patut ke mana? | کريتا بواه ساي ڤاتوت ک مان؟ | | |
| 96 | Sekarang saya tahu. Saya tengok kamu pandu. | سکارڠ ساي تاهو. ساي تيڠوق کامو ڤندو. | | |
| 97 | Saya pandu macam kamu tunjuk. | ساي ڤندو ماچم کامو تونجوق. | | |
| 98 | Saya tiru cara kamu pandu, sedikit demi sedikit. | ساي تيرو چارا کامو ڤندو، سديکيت دمي سديکيت. | | |
| 99 | Gerakan apa untuk {weather}? | ݢرقن اڤ اونتوق {weather}؟ | | |
| 100 | Macam mana nak buat {weather}? | ماچم مان نق بوات {weather}؟ | | |
| 101 | Boleh tunjuk cara buat {weather}? | بوليه تونجوق چارا بوات {weather}؟ | | |
| 102 | Sekarang saya tahu gerakan untuk {weather}. | سکارڠ ساي تاهو ݢرقن اونتوق {weather}. | | |
| 103 | Gerakan kamu buat {weather} sekarang. | ݢرقن کامو بوات {weather} سکارڠ. | | |
| 104 | Saya ingat gerakan yang kamu tunjuk. | ساي ايڠت ݢرقن يڠ کامو تونجوق. | | |
| 105 | Boleh saya belajar keempat-empat cuaca? | بوليه ساي بلاجر کأمڤت-امڤت چواچ؟ | | |
| 106 | Empat cuaca. Boleh saya buat semua? | امڤت چواچ. بوليه ساي بوات سموا؟ | | |
| 107 | Hujan, matahari, pelangi, salji. Gerakan mana? | هوجن، ماتاهاري، ڤلاڠي، ثلجي. ݢرقن مان؟ | | |
| 108 | Sekarang saya tahu keempat-empatnya. Contoh membantu. | سکارڠ ساي تاهو کأمڤت-امڤتڽ. چونتوه ممبنتو. | | |
| 109 | Lebih banyak gerakan ajar saya lebih banyak cuaca. | لبيه باڽق ݢرقن اجر ساي لبيه باڽق چواچ. | | |
| 110 | Saya belajar setiap gerakan kamu. | ساي بلاجر ستياڤ ݢرقن کامو. | | |
| 111 | Nampak macam yang ini! | نمڤق ماچم يڠ اين! | | |

### 3.3 Permainan 3: Cari serangga / Game 3: Bug hunt

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 112 | warna | ورنا | | |
| 113 | saiz | ساءيز | | |
| 114 | bintik | بينتيق | | |
| 115 | jalur | جالور | | |
| 116 | sayap | سايڤ | | |
| 117 | kaki | کاکي | | |
| 118 | cengkerang | چڠکرڠ | | |
| 119 | Petunjuk mana cari {bug}? | ڤتونجوق مان چاري {bug}؟ | | |
| 120 | Boleh {clue} cari {bug}? | بوليه {clue} چاري {bug}؟ | | |
| 121 | Macam mana nak cam {bug}? | ماچم مان نق چم {bug}؟ | | |
| 122 | Sekarang saya tahu petunjuk {bug}. | سکارڠ ساي تاهو ڤتونجوق {bug}. | | |
| 123 | Sekarang saya tahu, {clue} tipu saya. | سکارڠ ساي تاهو، {clue} تيڤو ساي. | | |
| 124 | Sekarang saya tengok petunjuk lebih baik. | سکارڠ ساي تيڠوق ڤتونجوق لبيه باءيق. | | |
| 125 | Macam mana nak cari {bug}? | ماچم مان نق چاري {bug}؟ | | |
| 126 | Yang mana satu {bug}? | يڠ مان ساتو {bug}؟ | | |
| 127 | Macam mana nak kenal {bug}? | ماچم مان نق کنل {bug}؟ | | |
| 128 | Sekarang saya tahu. Petunjuk cari {bug}. | سکارڠ ساي تاهو. ڤتونجوق چاري {bug}. | | |
| 129 | Oh, petunjuk itu tunjuk {bug}. | اوه، ڤتونجوق ايت تونجوق {bug}. | | |
| 130 | Warna petunjuk yang bagus? | ورنا ڤتونجوق يڠ باݢوس؟ | | |
| 131 | Adakah {colour} bermakna {bug}? | اداکه {colour} برمعنا {bug}؟ | | |
| 132 | Petunjuk mana tunjuk {bug}? | ڤتونجوق مان تونجوق {bug}؟ | | |
| 133 | Sekarang saya cari petunjuk yang lebih baik. | سکارڠ ساي چاري ڤتونجوق يڠ لبيه باءيق. | | |
| 134 | {colour} bukan petunjuknya. Sekarang saya faham. | {colour} بوکن ڤتونجوقڽ. سکارڠ ساي فهم. | | |
| 135 | Sekarang saya tengok lebih daripada warna. | سکارڠ ساي تيڠوق لبيه درڤد ورنا. | | |
| 136 | Cukupkah satu petunjuk? | چوکوڤکه ساتو ڤتونجوق؟ | | |
| 137 | Macam mana nak cari {bug} sekarang? | ماچم مان نق چاري {bug} سکارڠ؟ | | |
| 138 | Sekarang saya tahu. Dua petunjuk bekerjasama. | سکارڠ ساي تاهو. دوا ڤتونجوق بکرجاسام. | | |
| 139 | Dua petunjuk sama-sama cari {bug}. | دوا ڤتونجوق سام٢ چاري {bug}. | | |
| 140 | Oh, {bug} perlukan dua petunjuk. | اوه، {bug} ڤرلوکن دوا ڤتونجوق. | | |
| 141 | Dua petunjuk mana yang penting? | دوا ڤتونجوق مان يڠ ڤنتيڠ؟ | | |
| 142 | Dua petunjuk mana cari {bug}? | دوا ڤتونجوق مان چاري {bug}؟ | | |
| 143 | Boleh kita cari petunjuk {bug}? | بوليه کيت چاري ڤتونجوق {bug}؟ | | |
| 144 | Sekarang saya tahu petunjuk mana yang penting. | سکارڠ ساي تاهو ڤتونجوق مان يڠ ڤنتيڠ. | | |
| 145 | Sekarang saya tahu dua petunjuk {bug}. | سکارڠ ساي تاهو دوا ڤتونجوق {bug}. | | |
| 146 | Petunjuk bagus bantu saya cari {bug}. | ڤتونجوق باݢوس بنتو ساي چاري {bug}. | | |

### 3.4 Permainan 4: Robot tukang kebun / Game 4: Robot gardener

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 147 | kecil | کچيل | | |
| 148 | besar | بسر | | |
| 149 | panjang | ڤنجڠ | | |
| 150 | bulat | بولت | | |
| 151 | Kenapa {veg} itu kering? | کناڤ {veg} ايت کريڠ؟ | | |
| 152 | Sudahkah saya nampak semua {veg}? | سودهکه ساي نمڤق سموا {veg}؟ | | |
| 153 | {veg} mana yang saya terlepas? | {veg} مان يڠ ساي ترلڤس؟ | | |
| 154 \* | Sekarang saya kenal {veg} {look} juga. | سکارڠ ساي کنل {veg} {look} جوݢ. | | |
| 155 | Saya cuma tahu apa yang saya nampak. | ساي چوما تاهو اڤ يڠ ساي نمڤق. | | |
| 156 \* | Yang {look} pun {veg} juga. | يڠ {look} ڤون {veg} جوݢ. | | |
| 157 | Kenapa ada pokok yang kering? | کناڤ اد ڤوکوق يڠ کريڠ؟ | | |
| 158 | Sudahkah saya siram semua {veg}? | سودهکه ساي سيرم سموا {veg}؟ | | |
| 159 | Saya tak pernah nampak {veg} {colour}. | ساي تق ڤرنه نمڤق {veg} {colour}. | | |
| 160 \* | Sekarang saya kenal {veg} {colour} juga. | سکارڠ ساي کنل {veg} {colour} جوݢ. | | |
| 161 \* | Yang {colour} pun {veg} juga. | يڠ {colour} ڤون {veg} جوݢ. | | |
| 162 | Warna apa yang saya belum nampak? | ورنا اڤ يڠ ساي بلوم نمڤق؟ | | |
| 163 | Ada lagi warna {veg}? | اد لاݢي ورنا {veg}؟ | | |
| 164 \* | Sekarang saya kenal warna itu juga. | سکارڠ ساي کنل ورنا ايت جوݢ. | | |
| 165 | Sekarang {veg} {colour} pun dapat air. | سکارڠ {veg} {colour} ڤون داڤت اءير. | | |
| 166 | Ada banyak warna {veg}. | اد باڽق ورنا {veg}. | | |
| 167 | Apa yang saya terlepas? | اڤ يڠ ساي ترلڤس؟ | | |
| 168 | {veg} mana yang saya tak pernah nampak? | {veg} مان يڠ ساي تق ڤرنه نمڤق؟ | | |
| 169 | Kenapa saya tertinggal sesetengah {veg}? | کناڤ ساي ترتيڠݢل سستڠه {veg}؟ | | |
| 170 | Saya belajar daripada apa yang saya nampak. | ساي بلاجر درڤد اڤ يڠ ساي نمڤق. | | |
| 171 | Sekarang saya dah nampak {veg} {colour}. | سکارڠ ساي ده نمڤق {veg} {colour}. | | |
| 172 | Contoh baru ajar saya lebih banyak {veg}. | چونتوه بارو اجر ساي لبيه باڽق {veg}. | | |
| 173 | Jenis apa yang saya terlepas? | جنيس اڤ يڠ ساي ترلڤس؟ | | |
| 174 | Ada berapa warna {veg}? | اد براڤ ورنا {veg}؟ | | |
| 175 | Boleh saya siram semua {veg} sekarang? | بوليه ساي سيرم سموا {veg} سکارڠ؟ | | |
| 176 | Lebih banyak jenis bantu saya jadi betul. | لبيه باڽق جنيس بنتو ساي جادي بتول. | | |
| 177 | Sekarang saya tahu semua warna {veg}. | سکارڠ ساي تاهو سموا ورنا {veg}. | | |
| 178 | Banyak warna bantu saya jadi betul. | باڽق ورنا بنتو ساي جادي بتول. | | |

### 3.5 Permainan 5: Pakaikan anak patung / Game 5: Dress the doll

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 179 | Saya sedia untuk {day}? | ساي سديا اونتوق {day}؟ | | |
| 180 | Anak patung saya selesa di sana? | انق ڤاتوڠ ساي سليسا د سان؟ | | |
| 181 | Boleh kamu uji apa saya belajar? | بوليه کامو اوجي اڤ ساي بلاجر؟ | | |
| 182 | Sekarang saya tahu baju untuk {day}. | سکارڠ ساي تاهو باجو اونتوق {day}. | | |
| 183 | Sekarang saya tahu. Ujian tunjuk silap saya. | سکارڠ ساي تاهو. اوجين تونجوق سيلڤ ساي. | | |
| 184 | Sekarang saya tahu. Contoh baik betulkan saya. | سکارڠ ساي تاهو. چونتوه باءيق بتولکن ساي. | | |
| 185 | Betulkah saya pakaikan mereka? | بتولکه ساي ڤاکايکن مريک؟ | | |
| 186 | Anak patung saya sedia untuk hari ini? | انق ڤاتوڠ ساي سديا اونتوق هاري اين؟ | | |
| 187 | Jom uji anak patung saya? | جوم اوجي انق ڤاتوڠ ساي؟ | | |
| 188 | Ujian tunjuk apa yang {day} perlukan. | اوجين تونجوق اڤ يڠ {day} ڤرلوکن. | | |
| 189 | Saya uji, kamu betulkan baju {day}. | ساي اوجي، کامو بتولکن باجو {day}. | | |
| 190 | Ada bahagian yang hilang? | اد بهاݢين يڠ هيلڠ؟ | | |
| 191 | Anak patung mana nampak tak selesa? | انق ڤاتوڠ مان نمڤق تق سليسا؟ | | |
| 192 | Apa yang setiap anak patung perlukan? | اڤ يڠ ستياڤ انق ڤاتوڠ ڤرلوکن؟ | | |
| 193 | Sekarang saya tahu: {piece} untuk {day}. | سکارڠ ساي تاهو: {piece} اونتوق {day}. | | |
| 194 | Ujian bantu saya jumpa {piece}. | اوجين بنتو ساي جومڤا {piece}. | | |
| 195 | Sekarang saya bawa {piece} untuk {day}. | سکارڠ ساي باوا {piece} اونتوق {day}. | | |
| 196 | Macam mana saya boleh jadi lebih baik? | ماچم مان ساي بوليه جادي لبيه باءيق؟ | | |
| 197 | Ada apa-apa yang tertinggal kali ini? | اد اڤ٢ يڠ ترتيڠݢل کالي اين؟ | | |
| 198 | Boleh kita uji lagi dan lagi? | بوليه کيت اوجي لاݢي دان لاݢي؟ | | |
| 199 | Sekarang saya tahu: uji, betulkan, uji lagi. | سکارڠ ساي تاهو: اوجي، بتولکن، اوجي لاݢي. | | |
| 200 | Sekarang saya tahu {piece} dan {piece2}. | سکارڠ ساي تاهو {piece} دان {piece2}. | | |
| 201 | Setiap ujian bantu saya baiki lagi. | ستياڤ اوجين بنتو ساي باءيقي لاݢي. | | |
| 202 | Saya sedia untuk semua cuaca? | ساي سديا اونتوق سموا چواچ؟ | | |
| 203 | Panas, hujan dan salji. Saya sedia? | ڤانس، هوجن دان ثلجي. ساي سديا؟ | | |
| 204 | Kalau cuaca berubah? | کالاو چواچ براوبه؟ | | |
| 205 | Sekarang saya sedia. Ujian membantu saya. | سکارڠ ساي سديا. اوجين ممبنتو ساي. | | |
| 206 | Sekarang semua anak patung berpakaian betul. | سکارڠ سموا انق ڤاتوڠ برڤاکاين بتول. | | |
| 207 | Saya uji dan belajar setiap cuaca. | ساي اوجي دان بلاجر ستياڤ چواچ. | | |

### 3.6 Permainan 6: Naik kereta api / Game 6: Train ride

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 208 | Boleh kamu mulakan corak untuk saya? | بوليه کامو مولاکن چورق اونتوق ساي؟ | | |
| 209 | Boleh saya habiskan kereta api corak kamu? | بوليه ساي هابيسکن کريتا اڤي چورق کامو؟ | | |
| 210 | Apa seterusnya di kereta api? | اڤ ستروسڽ د کريتا اڤي؟ | | |
| 211 | Sekarang saya tahu. Saya teka dari corak. | سکارڠ ساي تاهو. ساي تکا دري چورق. | | |
| 212 | Sekarang saya tahu cara habiskannya. | سکارڠ ساي تاهو چارا هابيسکنڽ. | | |
| 213 | Sekarang saya tahu apa seterusnya. | سکارڠ ساي تاهو اڤ ستروسڽ. | | |
| 214 | Apa yang seterusnya? | اڤ يڠ ستروسڽ؟ | | |
| 215 | {s1}, {s2}... apa seterusnya? | {s1}، {s2}... اڤ ستروسڽ؟ | | |
| 216 | Ada corak di sini? | اد چورق د سيني؟ | | |
| 217 | Sekarang saya tahu. Ia satu corak. | سکارڠ ساي تاهو. اي ساتو چورق. | | |
| 218 | Saya nampak corak {s1} dan {s2}. | ساي نمڤق چورق {s1} دان {s2}. | | |
| 219 | Corak berulang. Sekarang saya nampak. | چورق براولڠ. سکارڠ ساي نمڤق. | | |
| 220 | Boleh saya teka gerabak seterusnya? | بوليه ساي تکا ݢرابق ستروسڽ؟ | | |
| 221 | Gerabak mana seterusnya? | ݢرابق مان ستروسڽ؟ | | |
| 222 | Boleh buat corak untuk saya? | بوليه بوات چورق اونتوق ساي؟ | | |
| 223 | Corak bantu saya teka yang seterusnya. | چورق بنتو ساي تکا يڠ ستروسڽ. | | |
| 224 | Saya teka daripada corak kamu. | ساي تکا درڤد چورق کامو. | | |
| 225 | Corak kamu ajar saya apa seterusnya. | چورق کامو اجر ساي اڤ ستروسڽ. | | |
| 226 | Boleh saya habiskan corak kamu? | بوليه ساي هابيسکن چورق کامو؟ | | |
| 227 | Boleh saya habiskan kereta api kamu? | بوليه ساي هابيسکن کريتا اڤي کامو؟ | | |
| 228 | Apa datang selepas yang kamu buat? | اڤ داتڠ سلڤس يڠ کامو بوات؟ | | |
| 229 | Saya teka daripada apa yang saya nampak. | ساي تکا درڤد اڤ يڠ ساي نمڤق. | | |
| 230 | Saya habiskan dengan corak kamu. | ساي هابيسکن دڠن چورق کامو. | | |
| 231 | Sekarang saya tahu. Corak bantu saya teka. | سکارڠ ساي تاهو. چورق بنتو ساي تکا. | | |
| 232 | Boleh saya teka corak panjang? | بوليه ساي تکا چورق ڤنجڠ؟ | | |
| 233 | Kereta api panjang! Apa seterusnya? | کريتا اڤي ڤنجڠ! اڤ ستروسڽ؟ | | |
| 234 | Lebih banyak bentuk. Boleh saya ikut? | لبيه باڽق بنتوق. بوليه ساي ايکوت؟ | | |
| 235 \* | Sekarang saya tahu corak panjang juga. | سکارڠ ساي تاهو چورق ڤنجڠ جوݢ. | | |
| 236 | Corak panjang pun berulang. Saya faham. | چورق ڤنجڠ ڤون براولڠ. ساي فهم. | | |
| 237 | Saya jumpa corak kereta api panjang. | ساي جومڤا چورق کريتا اڤي ڤنجڠ. | | |

### 3.7 Permainan 7: Anak anjing robot / Game 7: Robot puppy

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 238 | Boleh anak anjing sampai ke ganjaran itu? | بوليه انق انجيڠ سمڤاي ک ݢنجرن ايت؟ | | |
| 239 | Ganjaran itu patut pergi ke mana? | ݢنجرن ايت ڤاتوت ڤرݢي ک مان؟ | | |
| 240 | Boleh anak anjing belajar jalan ke sana? | بوليه انق انجيڠ بلاجر جالن ک سان؟ | | |
| 241 | Sekarang saya tahu. Ganjaran ajar jalannya. | سکارڠ ساي تاهو. ݢنجرن اجر جالنڽ. | | |
| 242 | Ia cuba, dapat ganjaran, jadi cepat. | اي چوبا، داڤت ݢنجرن، جادي چڤت. | | |
| 243 | Sekarang saya tahu. Setiap cubaan ajar lagi. | سکارڠ ساي تاهو. ستياڤ چوباءن اجر لاݢي. | | |
| 244 | Macam mana anak anjing cari ganjaran? | ماچم مان انق انجيڠ چاري ݢنجرن؟ | | |
| 245 | Di mana ganjaran, anak anjing? | د مان ݢنجرن، انق انجيڠ؟ | | |
| 246 | Boleh anak anjing belajar jalannya? | بوليه انق انجيڠ بلاجر جالنڽ؟ | | |
| 247 | Cuba dan cuba lagi bantu ia belajar. | چوبا دان چوبا لاݢي بنتو اي بلاجر. | | |
| 248 | Ganjaran tunjuk jalan yang betul. | ݢنجرن تونجوق جالن يڠ بتول. | | |
| 249 | Setiap cubaan ajar ia sedikit lagi. | ستياڤ چوباءن اجر اي سديکيت لاݢي. | | |
| 250 | Boleh anak anjing elak lopak? | بوليه انق انجيڠ ايلق لوڤق؟ | | |
| 251 | Lopak! Jalan mana sekarang, anak anjing? | لوڤق! جالن مان سکارڠ، انق انجيڠ؟ | | |
| 252 | Macam mana anak anjing tak basah? | ماچم مان انق انجيڠ تق باسه؟ | | |
| 253 | Ia ingat apa yang berjaya. | اي ايڠت اڤ يڠ برجاي. | | |
| 254 | Ia belajar jalan kering dengan mencuba. | اي بلاجر جالن کريڠ دڠن منچوبا. | | |
| 255 | Ia mencuba, dan ia ingat. | اي منچوبا، دان اي ايڠت. | | |
| 256 | Ganjaran dah pindah! Sekarang? | ݢنجرن ده ڤينده! سکارڠ؟ | | |
| 257 \* | Eh! Ganjaran pergi mana? | ايه! ݢنجرن ڤرݢي مان؟ | | |
| 258 | Boleh anak anjing cari tempat baru? | بوليه انق انجيڠ چاري تمڤت بارو؟ | | |
| 259 | Ia belajar lagi dengan mencuba. | اي بلاجر لاݢي دڠن منچوبا. | | |
| 260 | Ia cuba lagi dan jumpa. | اي چوبا لاݢي دان جومڤا. | | |
| 261 | Tempat baru, cubaan baru. Ia belajar. | تمڤت بارو، چوباءن بارو. اي بلاجر. | | |
| 262 | Boleh ia cari jalan yang jauh? | بوليه اي چاري جالن يڠ جاءوه؟ | | |
| 263 | Jalan jauh! Boleh anak anjing buat? | جالن جاءوه! بوليه انق انجيڠ بوات؟ | | |
| 264 | Banyak lopak. Jalan mana? | باڽق لوڤق. جالن مان؟ | | |
| 265 | Sekarang saya tahu. AI belajar dengan mencuba. | سکارڠ ساي تاهو. AI بلاجر دڠن منچوبا. | | |
| 266 | Banyak cubaan jumpa jalan jauh. | باڽق چوباءن جومڤا جالن جاءوه. | | |
| 267 | Cubaan dan ganjaran ajar ia jalannya. | چوباءن دان ݢنجرن اجر اي جالنڽ. | | |

### 3.8 Permainan 8: Kolam batu / Game 8: Rock pool

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 268 | Soalan mana yang asingkan mereka? | سوءالن مان يڠ اسيڠکن مريک؟ | | |
| 269 | {a} tinggal di mana? | {a} تيڠݢل د مان؟ | | |
| 270 | Boleh kamu tunjuk siapa tinggal di mana? | بوليه کامو تونجوق سياڤا تيڠݢل د مان؟ | | |
| 271 | Sekarang saya tahu. Ya atau tidak asingkan mereka. | سکارڠ ساي تاهو. يا اتاو تيدق اسيڠکن مريک. | | |
| 272 | Sekarang saya tahu soalan yang asingkan mereka. | سکارڠ ساي تاهو سوءالن يڠ اسيڠکن مريک. | | |
| 273 | Sekarang saya tahu. Contoh kamu tunjuk saya. | سکارڠ ساي تاهو. چونتوه کامو تونجوق ساي. | | |
| 274 | Macam mana nak asingkan haiwan ini? | ماچم مان نق اسيڠکن حيوان اين؟ | | |
| 275 | {a} atau {b}? Macam mana nak tahu? | {a} اتاو {b}؟ ماچم مان نق تاهو؟ | | |
| 276 | Kolam mana untuk {a}? | کولم مان اونتوق {a}؟ | | |
| 277 | Sekarang saya tahu. Satu soalan ya atau tidak. | سکارڠ ساي تاهو. ساتو سوءالن يا اتاو تيدق. | | |
| 278 \* | Satu soalan bezakan {a} dan {b}. | ساتو سوءالن بيذاکن {a} دان {b}. | | |
| 279 | Soalan ya atau tidak asingkan mereka. | سوءالن يا اتاو تيدق اسيڠکن مريک. | | |
| 280 | Tiga haiwan. Soalan mana? | تيݢ حيوان. سوءالن مان؟ | | |
| 281 | {a}, {b}, {c}. Macam mana nak asingkan? | {a}، {b}، {c}. ماچم مان نق اسيڠکن؟ | | |
| 282 | Boleh soalan asingkan tiga haiwan? | بوليه سوءالن اسيڠکن تيݢ حيوان؟ | | |
| 283 | Soalan berturut-turut asingkan banyak. | سوءالن برتوروت-توروت اسيڠکن باڽق. | | |
| 284 | Dua soalan asingkan ketiga-tiganya. | دوا سوءالن اسيڠکن کتيݢ-تيݢڽ. | | |
| 285 | Satu soalan, kemudian satu lagi. Saya faham. | ساتو سوءالن، کمودين ساتو لاݢي. ساي فهم. | | |
| 286 | Boleh saya pilih soalannya? | بوليه ساي ڤيليه سوءالنڽ؟ | | |
| 287 | Soalan mana patut saya tanya dulu? | سوءالن مان ڤاتوت ساي تاڽ دولو؟ | | |
| 288 | Boleh saya belajar soalan daripada kamu? | بوليه ساي بلاجر سوءالن درڤد کامو؟ | | |
| 289 | Saya pilih daripada contoh kamu. | ساي ڤيليه درڤد چونتوه کامو. | | |
| 290 | Kolam kamu tunjuk soalan mana nak tanya. | کولم کامو تونجوق سوءالن مان نق تاڽ. | | |
| 291 | Contoh kamu ajar saya soalan yang bagus. | چونتوه کامو اجر ساي سوءالن يڠ باݢوس. | | |
| 292 | Boleh soalan asingkan empat haiwan? | بوليه سوءالن اسيڠکن امڤت حيوان؟ | | |
| 293 | Empat haiwan! Soalan mana sekarang? | امڤت حيوان! سوءالن مان سکارڠ؟ | | |
| 294 | Macam mana saya pilih ke mana mereka pergi? | ماچم مان ساي ڤيليه ک مان مريک ڤرݢي؟ | | |
| 295 | Sekarang saya tahu. Soalan bantu AI memutuskan. | سکارڠ ساي تاهو. سوءالن بنتو AI مموتوسکن. | | |
| 296 | Beberapa soalan asingkan keempat-empatnya. | ببراڤ سوءالن اسيڠکن کأمڤت-امڤتڽ. | | |
| 297 | Saya tanya soalan, satu demi satu. | ساي تاڽ سوءالن، ساتو دمي ساتو. | | |

### 3.9 Permainan 9: Jalan sibuk / Game 9: Busy road

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 298 | bas | بس | | |
| 299 | basikal | باسيکل | | |
| 300 | traktor | ترکتور | | |
| 301 | kereta api | کريتا اڤي | | |
| 302 | kapal terbang | کاڤل تربڠ | | |
| 303 | perahu | ڤراهو | | |
| 304 | skuter | سکوتر | | |
| 305 | kereta bomba | کريتا بومبا | | |
| 306 | van | ۏن | | |
| 307 | helikopter | هيليکوڤتر | | |
| 308 | belon udara panas | بلون اودارا ڤانس | | |
| 309 | kapal selam | کاڤل سلم | | |
| 310 | jalan raya | جالن راي | | |
| 311 | langit | لاڠيت | | |
| 312 | laut | لاءوت | | |
| 313 | {vehicle} pergi ke mana? | {vehicle} ڤرݢي ک مان؟ | | |
| 314 | Pembantu mana kenal {vehicle}? | ڤمبنتو مان کنل {vehicle}؟ | | |
| 315 | Boleh pembantu saya kenal {vehicle}? | بوليه ڤمبنتو ساي کنل {vehicle}؟ | | |
| 316 | Sekarang saya tahu: {vehicle} pergi ke {home}. | سکارڠ ساي تاهو: {vehicle} ڤرݢي ک {home}. | | |
| 317 | Sekarang saya tahu. Pembantu kecil mengundi bersama. | سکارڠ ساي تاهو. ڤمبنتو کچيل مڠوندي برسام. | | |
| 318 | Bila saya salah, wayar saya berubah. | بيلا ساي ساله، واير ساي براوبه. | | |
| 319 | Macam mana pembantu saya kenal yang terbang? | ماچم مان ڤمبنتو ساي کنل يڠ تربڠ؟ | | |
| 320 | Yang mana boleh terbang, pembantu? | يڠ مان بوليه تربڠ، ڤمبنتو؟ | | |
| 321 | Macam mana wayar membantu? | ماچم مان واير ممبنتو؟ | | |
| 322 | Setiap wayar ialah satu undian kecil. | ستياڤ واير اياله ساتو اوندين کچيل. | | |
| 323 | Wayar bantu ia kenal yang terbang. | واير بنتو اي کنل يڠ تربڠ. | | |
| 324 | Wayar tebal lebih dikira. Saya faham. | واير تبل لبيه دکيرا. ساي فهم. | | |
| 325 | Boleh tiga pembantu bekerjasama? | بوليه تيݢ ڤمبنتو بکرجاسام؟ | | |
| 326 | Jalan, langit atau laut. Siapa tahu? | جالن، لاڠيت اتاو لاءوت. سياڤا تاهو؟ | | |
| 327 | Setiap satu pergi ke mana? | ستياڤ ساتو ڤرݢي ک مان؟ | | |
| 328 | Pembantu kecil mengundi bersama. | ڤمبنتو کچيل مڠوندي برسام. | | |
| 329 | Setiap pembantu mengundi. Bersama mereka tahu. | ستياڤ ڤمبنتو مڠوندي. برسام مريک تاهو. | | |
| 330 | Tiga undian kecil jadi satu jawapan. | تيݢ اوندين کچيل جادي ساتو جواڤن. | | |
| 331 | Betulkah wayar saya? | بتولکه واير ساي؟ | | |
| 332 | Boleh kamu betulkan wayar saya? | بوليه کامو بتولکن واير ساي؟ | | |
| 333 | Wayar mana patut ditukar? | واير مان ڤاتوت دتوکر؟ | | |
| 334 | Pembetulan kamu jadikan wayar saya lebih baik. | ڤمبتولن کامو جاديکن واير ساي لبيه باءيق. | | |
| 335 | Sekarang wayar saya betul. | سکارڠ واير ساي بتول. | | |
| 336 | Perubahan kecil buat undian lebih baik. | ڤروبهن کچيل بوات اوندين لبيه باءيق. | | |
| 337 | Boleh pembantu dapat kesemua sepuluh? | بوليه ڤمبنتو داڤت کسموا سڤولوه؟ | | |
| 338 | Banyaknya! Boleh pembantu saya asingkan? | باڽقڽ! بوليه ڤمبنتو ساي اسيڠکن؟ | | |
| 339 | Siapa pergi ke jalan? | سياڤا ڤرݢي ک جالن؟ | | |
| 340 | Banyak undian kecil jadi satu jawapan. | باڽق اوندين کچيل جادي ساتو جواڤن. | | |
| 341 | Semua undian kecil bekerjasama. | سموا اوندين کچيل بکرجاسام. | | |
| 342 | Banyak pembantu, satu jawapan bagus. | باڽق ڤمبنتو، ساتو جواڤن باݢوس. | | |

### 3.10 Permainan 10: Pertunjukan haiwan / Game 10: Pet show

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 343 | Betulkah tanda haiwan saya? | بتولکه تندا حيوان ساي؟ | | |
| 344 | Boleh kamu periksa tanda saya? | بوليه کامو ڤريقسا تندا ساي؟ | | |
| 345 | Tanda haiwan saya betul? | تندا حيوان ساي بتول؟ | | |
| 346 | Sekarang saya tahu. Semakan jumpa silap saya. | سکارڠ ساي تاهو. سيمقن جومڤا سيلڤ ساي. | | |
| 347 \* | AI boleh silap. Kamu sudah periksa. | AI بوليه سيلڤ. کامو سوده ڤريقسا. | | |
| 348 | Sekarang saya tahu. Manusia periksa kerja saya. | سکارڠ ساي تاهو. ماءنسي ڤريقسا کرجا ساي. | | |
| 349 | Saya tak kenal haiwan ini. Kamu kenal? | ساي تق کنل حيوان اين. کامو کنل؟ | | |
| 350 | Siapa haiwan baru ini? | سياڤا حيوان بارو اين؟ | | |
| 351 | Haiwan apa ini? | حيوان اڤ اين؟ | | |
| 352 | Sekarang saya tahu. Saya boleh tanya. | سکارڠ ساي تاهو. ساي بوليه تاڽ. | | |
| 353 | Tak apa cakap "Saya tak tahu". | تق اڤ چاکڤ "ساي تق تاهو". | | |
| 354 | Sekarang saya kenal. Kamu beritahu saya. | سکارڠ ساي کنل. کامو بريتاهو ساي. | | |
| 355 | Betulkah nama gambar saya? | بتولکه نام ݢمبر ساي؟ | | |
| 356 | Ada gambar saya yang salah? | اد ݢمبر ساي يڠ ساله؟ | | |
| 357 | Betulkah saya belajar ini? | بتولکه ساي بلاجر اين؟ | | |
| 358 | Sekarang saya tahu. Contoh yang betul penting. | سکارڠ ساي تاهو. چونتوه يڠ بتول ڤنتيڠ. | | |
| 359 | Contoh salah buat tanda salah. | چونتوه ساله بوات تندا ساله. | | |
| 360 | Sekarang saya tahu. Kamu betulkan contoh saya. | سکارڠ ساي تاهو. کامو بتولکن چونتوه ساي. | | |
| 361 | Betulkah tanda nama haiwan saya? | بتولکه تندا نام حيوان ساي؟ | | |
| 362 | Betulkah tanda nama saya? | بتولکه تندا نام ساي؟ | | |
| 363 | Semakan kamu bantu saya jadi betul. | سيمقن کامو بنتو ساي جادي بتول. | | |
| 364 | Kamu periksa, dan sekarang betul. | کامو ڤريقسا، دان سکارڠ بتول. | | |
| 365 | Semakan kamu betulkan tanda saya. | سيمقن کامو بتولکن تندا ساي. | | |
| 366 | Ada satu nama yang salah? | اد ساتو نام يڠ ساله؟ | | |
| 367 | Betulkah saya belajar {tag}? | بتولکه ساي بلاجر {tag}؟ | | |
| 368 | Semua gambar {tag} saya sama? | سموا ݢمبر {tag} ساي سام؟ | | |
| 369 | Oh, gambar itu {pet}. | اوه، ݢمبر ايت {pet}. | | |
| 370 | Sekarang gambar {pet} ada nama betul. | سکارڠ ݢمبر {pet} اد نام بتول. | | |
| 371 | Saya tak pasti. Kamu pasti? | ساي تق ڤستي. کامو ڤستي؟ | | |
| 372 | Bila tak pasti, saya boleh tanya. | بيلا تق ڤستي، ساي بوليه تاڽ. | | |
| 373 | Kamu beritahu. Sekarang saya kenal. | کامو بريتاهو. سکارڠ ساي کنل. | | |
| 374 | Siapa periksa jawapan saya? | سياڤا ڤريقسا جواڤن ساي؟ | | |
| 375 | Banyaknya haiwan! Boleh tolong saya? | باڽقڽ حيوان! بوليه تولوڠ ساي؟ | | |
| 376 | Nama mana patut saya periksa? | نام مان ڤاتوت ساي ڤريقسا؟ | | |
| 377 | Manusia periksa jawapan saya. | ماءنسي ڤريقسا جواڤن ساي. | | |
| 378 | Dengan bantuan kamu, semua nama betul. | دڠن بنتوان کامو، سموا نام بتول. | | |
| 379 | Manusia bantu AI jadi betul. | ماءنسي بنتو AI جادي بتول. | | |

### 3.11 Permainan 11: Padang bunga / Game 11: Flower meadow

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 380 | bentuk | بنتوق | | |
| 381 | bunga atau daun | بوڠا اتاو داءون | | |
| 382 | Pokok mana pergi bersama? | ڤوکوق مان ڤرݢي برسام؟ | | |
| 383 | Ikut {way}? Pokok mana sekumpulan? | ايکوت {way}؟ ڤوکوق مان سکومڤولن؟ | | |
| 384 | Berapa kumpulan? Ikut cara mana? | براڤ کومڤولن؟ ايکوت چارا مان؟ | | |
| 385 | Sekarang saya tahu. Saya jumpa kumpulan sendiri. | سکارڠ ساي تاهو. ساي جومڤا کومڤولن سنديري. | | |
| 386 | Sekarang saya tahu. Saya kumpul ikut {way}. | سکارڠ ساي تاهو. ساي کومڤول ايکوت {way}. | | |
| 387 | Sekarang saya tahu. Banyak cara untuk kumpul. | سکارڠ ساي تاهو. باڽق چارا اونتوق کومڤول. | | |
| 388 | Pokok mana yang sama? | ڤوکوق مان يڠ سام؟ | | |
| 389 | Pokok mana sama dengan {plant}? | ڤوکوق مان سام دڠن {plant}؟ | | |
| 390 | Boleh kamu bulatkan yang sama? | بوليه کامو بولتکن يڠ سام؟ | | |
| 391 | Sekarang saya tahu. Yang sama jadi kumpulan. | سکارڠ ساي تاهو. يڠ سام جادي کومڤولن. | | |
| 392 | Semua {plant} dalam satu kumpulan. | سموا {plant} دالم ساتو کومڤولن. | | |
| 393 | Kamu jumpa kumpulan. Sekarang saya pun boleh. | کامو جومڤا کومڤولن. سکارڠ ساي ڤون بوليه. | | |
| 394 | Berapa kumpulan patut saya cari? | براڤ کومڤولن ڤاتوت ساي چاري؟ | | |
| 395 | Berapa gelung patut saya lukis? | براڤ ݢلوڠ ڤاتوت ساي لوکيس؟ | | |
| 396 | Boleh saya kumpulkan sendiri? | بوليه ساي کومڤولکن سنديري؟ | | |
| 397 | Saya jumpa kumpulan tanpa nama. | ساي جومڤا کومڤولن تنڤا نام. | | |
| 398 | Nombor yang betul buat kumpulan bagus. | نومبور يڠ بتول بوات کومڤولن باݢوس. | | |
| 399 | Saya kumpulkan tanpa nama. | ساي کومڤولکن تنڤا نام. | | |
| 400 | Warna atau bentuk? | ورنا اتاو بنتوق؟ | | |
| 401 | {c1} dan {c2}. Warna atau bentuk? | {c1} دان {c2}. ورنا اتاو بنتوق؟ | | |
| 402 | Boleh saya kumpulkan dua cara? | بوليه ساي کومڤولکن دوا چارا؟ | | |
| 403 | Petunjuk lain, kumpulan lain. | ڤتونجوق لاءين، کومڤولن لاءين. | | |
| 404 | Dua-dua cara boleh. Warna atau bentuk. | دوا٢ چارا بوليه. ورنا اتاو بنتوق. | | |
| 405 | Sekarang saya tahu dua cara kumpul. | سکارڠ ساي تاهو دوا چارا کومڤول. | | |
| 406 | Boleh saya cari kumpulan sendiri? | بوليه ساي چاري کومڤولن سنديري؟ | | |
| 407 | Lebih banyak pokok! Macam mana nak kumpul? | لبيه باڽق ڤوکوق! ماچم مان نق کومڤول؟ | | |
| 408 | Kumpulan bentuk atau warna? | کومڤولن بنتوق اتاو ورنا؟ | | |
| 409 | Sekarang saya tahu. AI boleh cari kumpulan. | سکارڠ ساي تاهو. AI بوليه چاري کومڤولن. | | |
| 410 | Saya jumpa kumpulan sendiri. | ساي جومڤا کومڤولن سنديري. | | |
| 411 | Pokok sama, dua jenis kumpulan. | ڤوکوق سام، دوا جنيس کومڤولن. | | |

### 3.12 Permainan 12: Meja lukisan / Game 12: Art table

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 412 | Saya cuma kenal apa yang saya lihat. | ساي چوما کنل اڤ يڠ ساي ليهت. | | |
| 413 | Boleh kamu tunjukkan saya {n1}? | بوليه کامو تونجوقکن ساي {n1}؟ | | |
| 414 | {n1} rupanya macam mana? | {n1} روڤاڽ ماچم مان؟ | | |
| 415 | Boleh kamu lukis {n1} untuk saya? | بوليه کامو لوکيس {n1} اونتوق ساي؟ | | |
| 416 | Sekarang saya kenal {n1}. | سکارڠ ساي کنل {n1}. | | |
| 417 | Lukisan kamu ajar saya {n1}. | لوکيسن کامو اجر ساي {n1}. | | |
| 418 | Boleh saya lihat {n1} dan {n2}? | بوليه ساي ليهت {n1} دان {n2}؟ | | |
| 419 | {n1} dan {n2} rupa macam mana? | {n1} دان {n2} روڤا ماچم مان؟ | | |
| 420 | Boleh kamu lukis {n1} dan {n2}? | بوليه کامو لوکيس {n1} دان {n2}؟ | | |
| 421 | Sekarang saya kenal {n1} dan {n2}. | سکارڠ ساي کنل {n1} دان {n2}. | | |
| 422 | Lukisan kamu ajar saya kedua-duanya. | لوکيسن کامو اجر ساي کدوا-دواڽ. | | |
| 423 | Gambar ini rupa macam apa? | ݢمبر اين روڤا ماچم اڤ؟ | | |
| 424 | Boleh kamu surih ini untuk saya? | بوليه کامو سوريه اين اونتوق ساي؟ | | |
| 425 | Macam mana nak lukis ini? | ماچم مان نق لوکيس اين؟ | | |
| 426 | Lukisan kamu bantu saya belajar. | لوکيسن کامو بنتو ساي بلاجر. | | |
| 427 | Garisan kamu ajar saya gambar ini. | ݢاريسن کامو اجر ساي ݢمبر اين. | | |
| 428 | Saya belajar daripada setiap garisan kamu. | ساي بلاجر درڤد ستياڤ ݢاريسن کامو. | | |
| 429 | Boleh saya teka lukisan kamu? | بوليه ساي تکا لوکيسن کامو؟ | | |
| 430 | Kamu lukis apa? | کامو لوکيس اڤ؟ | | |
| 431 | Betulkah apa yang saya fikir? | بتولکه اڤ يڠ ساي فيکير؟ | | |
| 432 | Saya teka daripada lukisan yang saya belajar. | ساي تکا درڤد لوکيسن يڠ ساي بلاجر. | | |
| 433 | Saya padankan dengan lukisan yang saya tahu. | ساي ڤادنکن دڠن لوکيسن يڠ ساي تاهو. | | |
| 434 | Lukisan kamu bantu saya teka. | لوکيسن کامو بنتو ساي تکا. | | |
| 435 | Apa lagi saya boleh belajar lukis? | اڤ لاݢي ساي بوليه بلاجر لوکيس؟ | | |
| 436 | Boleh saya belajar {d1} dan {d2}? | بوليه ساي بلاجر {d1} دان {d2}؟ | | |
| 437 | {d1} rupa macam mana? | {d1} روڤا ماچم مان؟ | | |
| 438 | Contoh baru ajar saya benda baru. | چونتوه بارو اجر ساي بندا بارو. | | |
| 439 | Sekarang saya kenal {d1} dan {d2}. | سکارڠ ساي کنل {d1} دان {d2}. | | |
| 440 | Lukisan baru ajar saya {d1}. | لوکيسن بارو اجر ساي {d1}. | | |
| 441 | Boleh saya belajar lukisan baru? | بوليه ساي بلاجر لوکيسن بارو؟ | | |
| 442 | Lebih banyak lukisan! Boleh saya terus belajar? | لبيه باڽق لوکيسن! بوليه ساي تروس بلاجر؟ | | |
| 443 | Sekarang saya tahu lukisan baru. | سکارڠ ساي تاهو لوکيسن بارو. | | |
| 444 \* | Sekarang saya boleh teka {d1} juga. | سکارڠ ساي بوليه تکا {d1} جوݢ. | | |
| 445 | Setiap lukisan ajar saya benda baru. | ستياڤ لوکيسن اجر ساي بندا بارو. | | |

### 3.13 Permainan 13: Cipta makhluk / Game 13: Make a critter

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 446 | Boleh kita buat yang baru ini? | بوليه کيت بوات يڠ بارو اين؟ | | |
| 447 | Boleh saya buat makhluk baru? | بوليه ساي بوات مخلوق بارو؟ | | |
| 448 | Apa saya boleh buat daripada makhluk kamu? | اڤ ساي بوليه بوات درڤد مخلوق کامو؟ | | |
| 449 | Sekarang saya tahu. Ia datang daripada makhluk kamu. | سکارڠ ساي تاهو. اي داتڠ درڤد مخلوق کامو. | | |
| 450 | Saya buat daripada apa yang saya nampak. | ساي بوات درڤد اڤ يڠ ساي نمڤق. | | |
| 451 | Saya cuma campur apa yang saya nampak. | ساي چوما چمڤور اڤ يڠ ساي نمڤق. | | |
| 452 \* | Hmm. Saya belum nampak itu. | هم. ساي بلوم نمڤق ايت. | | |
| 453 | Saya cuma boleh guna apa yang saya nampak. | ساي چوما بوليه ݢونا اڤ يڠ ساي نمڤق. | | |
| 454 \* | Hmm. Boleh kamu tunjuk yang itu? | هم. بوليه کامو تونجوق يڠ ايت؟ | | |
| 455 | Kalau saya campur dua makhluk? | کالاو ساي چمڤور دوا مخلوق؟ | | |
| 456 | Dua mana patut saya campur? | دوا مان ڤاتوت ساي چمڤور؟ | | |
| 457 | Apa akan menetas kalau saya campur? | اڤ اکن منتس کالاو ساي چمڤور؟ | | |
| 458 | Sekarang saya tahu. Campuran buat yang baru. | سکارڠ ساي تاهو. چمڤورن بوات يڠ بارو. | | |
| 459 | Makhluk baru, daripada makhluk kamu. | مخلوق بارو، درڤد مخلوق کامو. | | |
| 460 | Ia baru, tapi macam makhluk kamu. | اي بارو، تاڤي ماچم مخلوق کامو. | | |
| 461 \* | Boleh saya buat hajat ini? | بوليه ساي بوات حاجة اين؟ | | |
| 462 | Boleh saya buat makhluk {paint}? | بوليه ساي بوات مخلوق {paint}؟ | | |
| 463 \* | Hajat {paint}! Macam mana? | حاجة {paint}! ماچم مان؟ | | |
| 464 | Makhluk {paint} kamu bantu saya. | مخلوق {paint} کامو بنتو ساي. | | |
| 465 | Saya campur {paint} daripada makhluk kamu. | ساي چمڤور {paint} درڤد مخلوق کامو. | | |
| 466 | Topi pun boleh dicampur? | توڤي ڤون بوليه دچمڤور؟ | | |
| 467 | Boleh saya buat yang ada {hat}? | بوليه ساي بوات يڠ اد {hat}؟ | | |
| 468 | {hat} datang dari mana? | {hat} داتڠ دري مان؟ | | |
| 469 | Topi pun boleh campur, daripada contoh kamu. | توڤي ڤون بوليه چمڤور، درڤد چونتوه کامو. | | |
| 470 | {hat} itu datang daripada makhluk kamu. | {hat} ايت داتڠ درڤد مخلوق کامو. | | |
| 471 | Campuran beri yang baru {hat}. | چمڤورن بري يڠ بارو {hat}. | | |
| 472 \* | Boleh saya buat keenam-enam hajat? | بوليه ساي بوات کأنم-انم حاجة؟ | | |
| 473 \* | Enam hajat! Boleh kita buat semua? | انم حاجة! بوليه کيت بوات سموا؟ | | |
| 474 \* | Banyak hajat. Saya mula di mana? | باڽق حاجة. ساي مولا د مان؟ | | |
| 475 \* | AI buat benda baru daripada contoh. | AI بوات بندا بارو درڤد چونتوه. | | |
| 476 | Setiap yang baru datang daripada kamu punya. | ستياڤ يڠ بارو داتڠ درڤد کامو ڤوڽا. | | |
| 477 | Contoh kamu buat setiap yang baru. | چونتوه کامو بوات ستياڤ يڠ بارو. | | |

### 3.14 Permainan 14: Berkelah / Game 14: Picnic

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 478 | Kamu suka makanan apa? | کامو سوک ماکنن اڤ؟ | | |
| 479 | Boleh saya cadang benda yang kamu suka? | بوليه ساي چادڠ بندا يڠ کامو سوک؟ | | |
| 480 | Apa saya patut cadang lepas ini? | اڤ ساي ڤاتوت چادڠ لڤس اين؟ | | |
| 481 | Sekarang saya tahu apa kamu suka. | سکارڠ ساي تاهو اڤ کامو سوک. | | |
| 482 | Ya dan tidak kamu ajar saya. | يا دان تيدق کامو اجر ساي. | | |
| 483 | Kawan macam kamu bantu saya cadang. | کاون ماچم کامو بنتو ساي چادڠ. | | |
| 484 | Apa ada atas tikar kamu? | اڤ اد اتس تيکر کامو؟ | | |
| 485 | Boleh saya teka apa kamu suka? | بوليه ساي تکا اڤ کامو سوک؟ | | |
| 486 | Sekarang saya tahu makanan kesukaan kamu. | سکارڠ ساي تاهو ماکنن کسوکاءن کامو. | | |
| 487 | Saya cadang makanan macam kamu punya. | ساي چادڠ ماکنن ماچم کامو ڤوڽا. | | |
| 488 | Makanan kamu bantu saya cadang lagi. | ماکنن کامو بنتو ساي چادڠ لاݢي. | | |
| 489 | Siapa suka apa yang kamu suka? | سياڤا سوک اڤ يڠ کامو سوک؟ | | |
| 490 | Kawan mana macam kamu? | کاون مان ماچم کامو؟ | | |
| 491 | Apa kawan kamu akan pilih? | اڤ کاون کامو اکن ڤيليه؟ | | |
| 492 | Kawan yang serupa bantu saya cadang. | کاون يڠ سروڤا بنتو ساي چادڠ. | | |
| 493 | Kawan yang sepadan bantu saya cadang. | کاون يڠ سڤادن بنتو ساي چادڠ. | | |
| 494 | Kalau kamu tak suka? | کالاو کامو تق سوک؟ | | |
| 495 | Betulkah cadangan saya? | بتولکه چادڠن ساي؟ | | |
| 496 | Ini untuk kamu? | اين اونتوق کامو؟ | | |
| 497 | "Tak nak" pun mengajar saya. | "تق نق" ڤون مڠاجر ساي. | | |
| 498 | Ya dan tidak kamu sama-sama ajar saya. | يا دان تيدق کامو سام٢ اجر ساي. | | |
| 499 | Sekarang saya tahu apa nak langkau. | سکارڠ ساي تاهو اڤ نق لڠکاو. | | |
| 500 | Boleh saya belajar apa kamu suka? | بوليه ساي بلاجر اڤ کامو سوک؟ | | |
| 501 | Makanan baru! Apa kamu suka? | ماکنن بارو! اڤ کامو سوک؟ | | |
| 502 | Nak saya cadang sesuatu? | نق ساي چادڠ سسواتو؟ | | |
| 503 | Ya dan tidak kamu mengajar saya. | يا دان تيدق کامو مڠاجر ساي. | | |
| 504 | Sekarang cadangan saya lebih sesuai. | سکارڠ چادڠن ساي لبيه سسواي. | | |
| 505 | Saya belajar lagi dengan setiap jawapan. | ساي بلاجر لاݢي دڠن ستياڤ جواڤن. | | |

### 3.15 Permainan 15: Bilik mainan / Game 15: Toy room

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 506 | Boleh saya teka daripada sikit saja? | بوليه ساي تکا درڤد سيکيت ساج؟ | | |
| 507 | Boleh kamu ajar saya sedikit? | بوليه کامو اجر ساي سديکيت؟ | | |
| 508 | Yang mana sama? | يڠ مان سام؟ | | |
| 509 | Sekarang saya boleh teka yang lain. | سکارڠ ساي بوليه تکا يڠ لاءين. | | |
| 510 | Sedikit contoh, dan saya teka lagi. | سديکيت چونتوه، دان ساي تکا لاݢي. | | |
| 511 | Kamu ajar sedikit. Saya teka yang lain. | کامو اجر سديکيت. ساي تکا يڠ لاءين. | | |

## 4. Permainan Jawi / The Jawi games

### 4.1 Huruf Jawi (padankan huruf) / Jawi letters

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 512 | Huruf mana yang sama? | حروف مان يڠ سام؟ | | |
| 513 | Boleh kamu cari dua yang sama? | بوليه کامو چاري دوا يڠ سام؟ | | |
| 514 | Jom padankan huruf! | جوم ڤادنکن حروف! | | |
| 515 | Sekarang saya kenal huruf ini! | سکارڠ ساي کنل حروف اين! | | |
| 516 | Bentuk sama, huruf sama. | بنتوق سام، حروف سام. | | |
| 517 | Sekarang saya tahu. Kamu tunjukkan. | سکارڠ ساي تاهو. کامو تونجوقکن. | | |

### 4.2 Pasar Payang (padankan perkataan) / Pasar Payang (word tags)

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 518 | Perkataan mana untuk yang mana? | ڤرکاتاءن مان اونتوق يڠ مان؟ | | |
| 519 \* | Boleh kamu letak tanda di gerai saya? | بوليه کامو لتق تندا د ݢراي ساي؟ | | |
| 520 \* | Jom namakan barang! | جوم ناماکن بارڠ! | | |
| 521 | Sekarang saya boleh baca perkataan ini! | سکارڠ ساي بوليه باچ ڤرکاتاءن اين! | | |
| 522 | Setiap barang ada perkataannya. | ستياڤ بارڠ اد ڤرکاتاءنڽ. | | |

### 4.3 Pantai Batu Buruk (bina perkataan) / Pantai Batu Buruk (build a word)

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 523 | Boleh kita bina perkataan? | بوليه کيت بينا ڤرکاتاءن؟ | | |
| 524 | Bahagian mana jadi perkataan ini? | بهاݢين مان جادي ڤرکاتاءن اين؟ | | |
| 525 | Jom bina perkataan di tepi laut! | جوم بينا ڤرکاتاءن د تڤي لاءوت! | | |
| 526 | Sekarang saya tahu. Bahagian bercantum jadi perkataan. | سکارڠ ساي تاهو. بهاݢين برچنتوم جادي ڤرکاتاءن. | | |
| 527 | Kanan ke kiri, perkataan pun lengkap! | کانن ک کيري، ڤرکاتاءن ڤون لڠکڤ! | | |

## 5. Nama benda (diisi ke dalam {…} dalam ayat robot) / Names of things (they fill the {…} in robot lines)

### 5.1 Warna / Colours

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 528 | merah | ميره | | |
| 529 | oren | اورين | | |
| 530 | kuning | کونيڠ | | |
| 531 | hijau | هيجاو | | |
| 532 | biru | بيرو | | |
| 533 | ungu | اوڠو | | |
| 534 | merah jambu | ميره جمبو | | |
| 535 | putih | ڤوتيه | | |
| 536 | kelabu | کلابو | | |
| 537 | coklat | چوکلت | | |

### 5.2 Makanan (sandwic) / Food (sandwich)

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 538 | roti | روتي | | |
| 539 | daun salad | داءون سالد | | |
| 540 | timun | تيمون | | |
| 541 | tomato | توماتو | | |
| 542 | lada benggala | لادا بڠݢالا | | |
| 543 | keju | کيجو | | |
| 544 | telur | تلور | | |
| 545 | ayam | ايم | | |
| 546 | ikan | ايکن | | |
| 547 | jem | جيم | | |
| 548 | madu | مادو | | |

### 5.3 Buah / Fruit

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 549 | pisang | ڤيسڠ | | |
| 550 | epal | ايڤل | | |
| 551 | anggur | اڠݢور | | |
| 552 | pir | ڤير | | |
| 553 | strawberi | ستروبيري | | |
| 554 | buah merah | بواه ميره | | |
| 555 | buah bulat | بواه بولت | | |
| 556 | buah berdaun | بواه برداءون | | |

### 5.4 Cuaca / Weather

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 557 | hujan | هوجن | | |
| 558 | cahaya matahari | چهاي ماتاهاري | | |
| 559 | pelangi | ڤلاڠي | | |
| 560 | salji | ثلجي | | |

### 5.5 Sayur / Vegetables

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 561 | lobak merah | لوبق ميره | | |
| 562 | jagung | جاݢوڠ | | |
| 563 | kacang pis | کاچڠ ڤيس | | |
| 564 | labu | لابو | | |
| 565 | cendawan | چنداون | | |
| 566 | brokoli | بروکولي | | |
| 567 | kentang | کنتڠ | | |
| 568 | terung | تروڠ | | |
| 569 | bawang | باوڠ | | |
| 570 | kubis | کوبيس | | |
| 571 | lobak | لوبق | | |

### 5.6 Hari dan pakaian / Days and clothes

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 572 | hari panas | هاري ڤانس | | |
| 573 | hari hujan | هاري هوجن | | |
| 574 | hari bersalji | هاري برثلجي | | |
| 575 | topi matahari | توڤي ماتاهاري | | |
| 576 \* | baju-T | باجو-تي | | |
| 577 | sandal | ساندل | | |
| 578 | topi hujan | توڤي هوجن | | |
| 579 | baju hujan | باجو هوجن | | |
| 580 | but hujan | بوت هوجن | | |
| 581 | topi bulu | توڤي بولو | | |
| 582 | kot tebal | کوت تبل | | |
| 583 | but salji | بوت ثلجي | | |

### 5.7 Serangga / Bugs

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 584 | kumbang kura-kura | کومبڠ کورا٢ | | |
| 585 | lebah | لبه | | |
| 586 | rama-rama | راما٢ | | |
| 587 | ulat | اولت | | |
| 588 | siput | سيڤوت | | |
| 589 | kumbang | کومبڠ | | |
| 590 | semut | سموت | | |
| 591 | pepatung | ڤڤاتوڠ | | |
| 592 | belalang | بلالڠ | | |
| 593 | kelip-kelip | کليڤ٢ | | |
| 594 | labah-labah | لابه٢ | | |
| 595 | serangga bola | سرڠݢ بولا | | |

### 5.8 Bentuk / Shapes

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 596 | bintang | بينتڠ | | |
| 597 | hati | هاتي | | |
| 598 | bulan | بولن | | |
| 599 | bulatan | بولتن | | |
| 600 | segi empat | سݢي امڤت | | |
| 601 | segi tiga | سݢي تيݢ | | |
| 602 | wajik | واجيق | | |
| 603 \* | bujur | بوجور | | |
| 604 | heksagon | هيکساݢون | | |
| 605 | tambah | تمبه | | |
| 606 | anak panah | انق ڤانه | | |
| 607 | titisan | تيتيسن | | |

### 5.9 Haiwan laut / Sea animals

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 608 | ketam | کتم | | |
| 609 \* | sotong kurita | سوتوڠ کوريتا | | |
| 610 | obor-obor | اوبور٢ | | |
| 611 | tapak sulaiman | تاڤق سليمان | | |
| 612 | ikan paus | ايکن ڤاءوس | | |
| 613 | kuda laut | کودا لاءوت | | |
| 614 | lumba-lumba | لومبا٢ | | |
| 615 | udang | اودڠ | | |
| 616 | ikan buntal | ايکن بونتل | | |
| 617 | ikan pari | ايکن ڤاري | | |

### 5.10 Haiwan peliharaan / Pets

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 618 | anjing | انجيڠ | | |
| 619 | kucing | کوچيڠ | | |
| 620 | arnab | ارنب | | |
| 621 | ikan emas | ايکن امس | | |
| 622 | burung | بوروڠ | | |
| 623 | kura-kura | کورا٢ | | |
| 624 | hamster | همستر | | |
| 625 | burung kakak tua | بوروڠ کاکق توا | | |
| 626 | tikus | تيکوس | | |
| 627 | cicak | چيچق | | |
| 628 | katak | کاتق | | |
| 629 | landak | لندق | | |

### 5.11 Bunga dan daun / Flowers and leaves

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 630 | bunga daisi | بوڠا دايسي | | |
| 631 | tulip | توليڤ | | |
| 632 | bunga matahari | بوڠا ماتاهاري | | |
| 633 \* | daun mapel | داءون ماڤيل | | |
| 634 | daun bulat | داءون بولت | | |
| 635 | daun panjang | داءون ڤنجڠ | | |
| 636 | bunga ros | بوڠا روس | | |
| 637 | kaktus | ککتوس | | |
| 638 | semanggi | سمڠݢي | | |
| 639 | paku pakis | ڤاکو ڤاکيس | | |
| 640 \* | bunga loceng biru | بوڠا لوچيڠ بيرو | | |
| 641 | daun oak | داءون اوک | | |

### 5.12 Benda dan topi / Things and hats

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 642 | rumah | رومه | | |
| 643 | pokok | ڤوکوق | | |
| 644 | payung | ڤايوڠ | | |
| 645 | layang-layang | لايڠ٢ | | |
| 646 | cawan | چاون | | |
| 647 | kunci | کونچي | | |
| 648 | matahari | ماتاهاري | | |
| 649 | topi | توڤي | | |
| 650 | stoking | ستوکيڠ | | |
| 651 | buku | بوکو | | |
| 652 | jam | جم | | |
| 653 | topi parti | توڤي ڤرتي | | |
| 654 | topi bunga | توڤي بوڠا | | |
| 655 \* | reben | ريبين | | |

## 6. Perkataan Jawi dalam skrip permainan Jawi / Jawi words inside the Jawi game scripts

Perkataan ini tidak ada dalam fail jawi.tsv, tetapi kanak-kanak melihatnya dalam permainan Jawi. *These are written straight into the game scripts, not in jawi.tsv.*

### 6.1 Huruf Jawi: huruf dan nama huruf / Jawi letters: letter and the name shown under it

| No. | Nama huruf (Rumi) | Huruf | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 656 | ba | ب | | |
| 657 | ta | ت | | |
| 658 | wau | و | | |
| 659 | sin | س | | |
| 660 | kaf | ک | | |
| 661 | pa | ڤ | | |
| 662 | jim | ج | | |
| 663 | dal | د | | |
| 664 | ra | ر | | |
| 665 | mim | م | | |
| 666 | nun | ن | | |
| 667 | lam | ل | | |
| 668 | ca | چ | | |
| 669 | nga | ڠ | | |
| 670 | ya | ي | | |
| 671 | nya | ڽ | | |
| 672 | ha | ه | | |
| 673 | fa | ف | | |

### 6.2 Pasar Payang: tanda nama barang / Pasar Payang: word tags

| No. | Rumi | Jawi | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 674 | pisang | ڤيسڠ | | |
| 675 | epal | ايڤل | | |
| 676 | oren | اورين | | |
| 677 | anggur | اڠݢور | | |
| 678 | nanas | نانس | | |
| 679 | mangga | مڠݢ | | |
| 680 | rambutan | رمبوتن | | |
| 681 | limau | ليماو | | |
| 682 | lobak | لوبق | | |
| 683 | jagung | جاݢوڠ | | |
| 684 | terung | تروڠ | | |
| 685 | bawang | باوڠ | | |
| 686 | kubis | کوبيس | | |
| 687 | labu | لابو | | |
| 688 | cendawan | چنداون | | |
| 689 | kentang | کنتڠ | | |
| 690 | roti | روتي | | |
| 691 | susu | سوسو | | |
| 692 | sate | ساتي | | |
| 693 | telur | تلور | | |
| 694 | nasi | ناسي | | |
| 695 | tembikai | تمبيکاي | | |
| 696 | tomato | توماتو | | |

### 6.3 Pantai Batu Buruk: perkataan dan bahagiannya / Pantai Batu Buruk: words and their parts

Bahagian disusun dari kanan ke kiri, seperti tulisan Jawi. *Parts are listed right to left.*

| No. | Rumi | Jawi (bahagian) | Betul? (✓) | Pembetulan |
|---:|---|---|:---:|---|
| 697 | penyu | ڤڽو (ڤ + ڽو) | | |
| 698 | ketam | کتم (ک + تم) | | |
| 699 | ikan | ايکن (اي + کن) | | |
| 700 | sotong | سوتوڠ (سو + توڠ) | | |
| 701 | siput | سيڤوت (سي + ڤوت) | | |
| 702 | kucing | کوچيڠ (کو + چيڠ) | | |
| 703 | arnab | ارنب (ار + نب) | | |
| 704 | burung | بوروڠ (بو + روڠ) | | |
| 705 | katak | کاتق (کا + تق) | | |
| 706 | kuda | کودا (کو + دا) | | |
| 707 | lembu | لمبو (لم + بو) | | |
| 708 | ayam | ايم (ا + يم) | | |
| 709 | kambing | کمبيڠ (کم + بيڠ) | | |
| 710 | bola | بولا (بو + لا) | | |
| 711 | buku | بوکو (بو + کو) | | |
| 712 | topi | توڤي (تو + ڤي) | | |
| 713 | cawan | چاون (چا + ون) | | |
| 714 | kunci | کونچي (کون + چي) | | |
| 715 | payung | ڤايوڠ (ڤا + يوڠ) | | |
| 716 | rumah | رومه (رو + مه) | | |
| 717 | bintang | بينتڠ (بين + تڠ) | | |
| 718 | bulan | بولن (بو + لن) | | |

---

Disemak oleh: ______________________  Tarikh: ______________

Terima kasih, tuan/puan. *Thank you.*
