# Translation check: Malay, Chinese and Jawi

**Jawi (added 30 Dec 2026, for Terengganu).** Jawi is the Malay below, written in Jawi script. Every Jawi line is in
one file, `game/lang/jawi.tsv`: the Malay (Rumi), a tab, the Jawi, and a note. It opens in a spreadsheet. Each word
was spelled once and used everywhere: 390 words as PRPM (DBP) gives them, the rest (words with -kan, -nya, -kah and a
few common words PRPM didn't return) by the Pedoman Umum Ejaan Jawi. Please ask a Jawi reader (a teacher or ustaz in
Terengganu) to read the whole file. Decided (31 Dec 2026): "AI" stays in Latin letters inside the Jawi lines, and the
font is Noto Naskh Arabic (the school-book style). Words to look at first (marked "check" in the file):

| Rumi | Jawi in the game | Question |
|---|---|---|
| hmm | هم | A sound, not a word: fine as هم? |
| baju-T | باجو-تي | The T of the T-shirt. |
| bezakan | بيذاکن | From beza (بيذا). |
| sotong kurita | سوتوڠ کوريتا | Not found in PRPM. |
| bujur | بوجور | PRPM's page showed بوجو; the usual spelling is بوجور. |

Reduplicated words use ٢ as PRPM gives them (کورا٢, راما٢), and the hyphen where PRPM keeps it (برتوروت-توروت,
کأمڤت-امڤت). Question marks and commas are the Jawi ones (؟ ،).

This is all the text in the AI table game. It's a puzzle game on a round touch table in a museum, for children
aged 5 to 12, and it teaches how AI learns. The games are almost all pictures. Text appears in only four places:

- **Titles:** the name of each game, shown on the menu.
- **End messages:** one short sentence shown when a game is finished, saying what the robot learned.
- **"How to play":** a short label at each child's edge of the table while a hand shows how to play, at the start of
  every level (#34). It sits on a small label, so please keep it short.
- **The robot's lines in the play spaces (#35 to #181):** since 30 Dec 2026 each game opens as a play space where the
  robot wishes for something (a picture in its thought cloud). As a wish starts, it asks a short question in a speech
  bubble; when the wish comes true, it says what it learned. Each question has three wordings, and answer 1 always
  goes with question 1, answer 2 with question 2, and so on. The robot wonders and learns; it never gives the
  children orders. Please keep each line short (about 7 words in English).
  - A word in {curly brackets} is filled in by the game with a name in the same language (`{bug}` becomes "lebah" or
    "蜜蜂"). Please keep the brackets as they are. In English, `{fruit+s}` means the plural ("apples").
  - New names the play spaces add are listed after each game's lines ("name").

The Malay and Chinese were written by an AI, not by a native speaker. Please check that each line:

- sounds natural to a child of about 7 (short, friendly words, not school or office language),
- means the same as the English (close enough is fine; natural matters more than word-for-word), and
- uses one style all the way through. In Malay, "you" is always *kamu* (friendlier for children than *anda*).
  For Chinese we use simplified characters.

Write a better version in the last column, or leave it blank if the line is fine. Titles are on a small curved
label, so please keep them short.

## Malay (Bahasa Melayu)

Lines we are unsure about:
- #14, #17 and #20 now say *kamu* for "you" (#14 and #17 used *anda* before). Please check they still sound right.
- #4 "Contoh yang tiada" for "Missing examples": would "Contoh yang hilang" or something else be clearer?
- #16 "Robot yang belajar, belajar daripada contoh!" may sound awkward.
- #145 "Pokok mana pergi bersama?" is word-for-word "go together": would "Pokok mana sekumpulan?" (as in #147) be
  more natural?
- #134 "Saya boleh tanya." leaves out "when unsure". Is "Bila tak pasti, saya boleh tanya." better?
- #127, #129, #131, #142: is *tanda* clear for a pet's name tag, or should it be *tanda nama*?
- #73: `{look}` may be a colour, so a red carrot reads "lobak merah merah". Does that still read right?

| # | Where | English | Malay now | Better wording (leave blank if fine) |
|---|---|---|---|---|
| 1 | Game 1: title | Two cooks | Dua tukang masak | |
| 2 | Game 2: title | Fruit shop | Kedai buah | |
| 3 | Game 3: title | Bug hunt | Cari serangga | |
| 4 | Game 4: title | Robot gardener | Robot tukang kebun | |
| 5 | Game 5: title | Dress the doll | Pakaikan anak patung | |
| 6 | Game 6: title | Train ride | Naik kereta api | |
| 7 | Game 7: title | Robot puppy | Anak anjing robot | |
| 8 | Game 8: title | Rock pool | Kolam batu | |
| 9 | Game 9: title | Busy road | Jalan sibuk | |
| 10 | Game 10: title | Pet show | Pertunjukan haiwan | |
| 11 | Game 11: title | Flower meadow | Padang bunga | |
| 12 | Game 12: title | Art table | Meja lukisan | |
| 13 | Game 13: title | Make a critter | Cipta makhluk | |
| 14 | Game 14: title | Picnic | Berkelah | |
| 15 | Game 15: title | Toy room | Bilik mainan | |
| 16 | Game 1: end message | Rules only know what we wrote. A learning robot learns from examples! | Peraturan hanya tahu apa yang kita tulis. Robot yang belajar, belajar daripada contoh! | |
| 17 | Game 2, level 1: end message | The robot learned from your examples! | Robot belajar daripada contoh kamu! | |
| 18 | Game 2, level 2: end message | More examples help AI learn better. | Lebih banyak contoh membantu AI belajar lebih baik. | |
| 19 | Game 2, level 3: end message | AI learns what people choose to teach it. | AI belajar apa yang orang pilih untuk diajar. | |
| 20 | Game 2, level 5: end message | The robot knows the moves you showed it. | Robot tahu gerakan yang kamu tunjukkan. | |
| 21 | Game 3: end message | The robot found the clue that really matters! | Robot jumpa petunjuk yang betul-betul penting! | |
| 22 | Game 4: end message | The robot needed more kinds of examples! | Robot perlukan lebih banyak jenis contoh! | |
| 23 | Game 5: end message | We tested the robot, fixed it, and it got better! | Kita uji robot, baiki, dan ia jadi lebih baik! | |
| 24 | Game 6: end message | The robot guesses what comes next from what it has seen. | Robot meneka apa yang datang seterusnya daripada apa yang dilihatnya. | |
| 25 | Game 7: end message | The robot learns by trying, and a treat tells it when it did well. | Robot belajar dengan mencuba, dan ganjaran memberitahu bila ia berjaya. | |
| 26 | Game 8: end message | The robot asks yes-or-no questions to decide. | Robot bertanya soalan ya atau tidak untuk membuat keputusan. | |
| 27 | Game 9: end message | Many tiny helpers each vote, and together they decide. | Banyak pembantu kecil mengundi, dan bersama mereka membuat keputusan. | |
| 28 | Game 10: end message | Robots make mistakes. People check, and people are in charge. | Robot boleh tersilap. Manusia menyemak, dan manusia yang mengawal. | |
| 29 | Game 11: end message | Nobody told the robot the names. It found the groups by itself! | Tiada siapa beritahu robot nama-namanya. Ia jumpa kumpulan itu sendiri! | |
| 30 | Game 12: end message | The robot learned what things look like from our drawings! | Robot belajar rupa benda daripada lukisan kita! | |
| 31 | Game 13: end message | The robot made new critters, but only out of the critters we showed it! | Robot mencipta makhluk baru, tetapi hanya daripada makhluk yang kita tunjukkan! | |
| 32 | Game 14: end message | The robot suggests things from what we like, and what friends like us like! | Robot mencadangkan benda daripada apa yang kita suka, dan apa yang kawan seperti kita suka! | |
| 33 | Game 15: end message | We decided what the robot learned. It learned our groups from our examples! | Kita yang tentukan apa robot belajar. Ia belajar kumpulan kita daripada contoh kita! | |
| 34 | Every game: start of each level | How to play | Cara bermain | |
| 35 | Game 1 play space, sandwich wish: question 1 | Can you show me this kind? | Boleh tunjuk saya jenis ini? | |
| 36 | Game 1 play space, sandwich wish: answer 1 | Now I know. I copied your style. | Sekarang saya tahu. Saya tiru gaya kamu. | |
| 37 | Game 1 play space, sandwich wish: question 2 | How do you make this one? | Macam mana kamu buat yang ini? | |
| 38 | Game 1 play space, sandwich wish: answer 2 | Your examples taught me this style. | Contoh kamu ajar saya gaya ini. | |
| 39 | Game 1 play space, sandwich wish: question 3 | Can I learn this style? | Boleh saya belajar gaya ini? | |
| 40 | Game 1 play space, sandwich wish: answer 3 | Now I know. New things fit too. | Sekarang saya tahu. Benda baru pun sesuai. | |
| 41 | Game 1 play space, rule cook wish: question 1 | Can the rule cook finish one? | Boleh tukang masak peraturan siapkan satu? | |
| 42 | Game 1 play space, rule cook wish: answer 1 | Now I know. People write the rules. | Sekarang saya tahu. Orang tulis peraturan. | |
| 43 | Game 1 play space, rule cook wish: question 2 | Why did the rule cook stop? | Kenapa tukang masak peraturan berhenti? | |
| 44 | Game 1 play space, rule cook wish: answer 2 | Now I know. It only knows its card. | Sekarang saya tahu. Ia cuma tahu kadnya. | |
| 45 | Game 1 play space, rule cook wish: question 3 | What is on its card? | Apa ada pada kadnya? | |
| 46 | Game 1 play space, rule cook wish: answer 3 | Now I know. You fixed its card. | Sekarang saya tahu. Kamu betulkan kadnya. | |
| 47 | Game 1 play space, customer wish: question 1 | A customer! What do they want? | Ada pelanggan! Mereka nak apa? | |
| 48 | Game 1 play space, customer wish: answer 1 | Now I know. We check before serving. | Sekarang saya tahu. Kita semak dulu. | |
| 49 | Game 1 play space, customer wish: question 2 | Can we make their order? | Boleh kita buat pesanan mereka? | |
| 50 | Game 1 play space, customer wish: answer 2 | Now I know. I look closely at orders. | Sekarang saya tahu. Saya tengok pesanan betul-betul. | |
| 51 | Game 1 play space, customer wish: question 3 | Who can make this order? | Siapa boleh buat pesanan ini? | |
| 52 | Game 1 play space, customer wish: answer 3 | Now I know. Rules and learning both help. | Sekarang saya tahu. Peraturan dan belajar membantu. | |
| 53 | Game 2 play space: question 1 | Can you show me {fruit+s}? | Boleh tunjuk saya {fruit}? | |
| 54 | Game 2 play space: answer 1 | Now I know {fruit+s} from your examples. | Sekarang saya kenal {fruit} daripada contoh kamu. | |
| 55 | Game 2 play space: question 2 | Which ones are {fruit+s}? | Yang mana satu {fruit}? | |
| 56 | Game 2 play space: answer 2 | I see. These are all {fruit+s}. | Oh, semua ini {fruit}. | |
| 57 | Game 2 play space: question 3 | I want to learn {fruit+s}. | Saya nak belajar kenal {fruit}. | |
| 58 | Game 2 play space: answer 3 | I learned {fruit+s} from what you gave. | Saya belajar {fruit} daripada pemberian kamu. | |
| 59 | Game 3 play space: question 1 | Which clue finds the {bug}? | Petunjuk mana cari {bug}? | |
| 60 | Game 3 play space: answer 1 | Now I know the {bug}'s clue. | Sekarang saya tahu petunjuk {bug}. | |
| 61 | Game 3 play space: question 2 | Can {clue} find the {bug}? | Boleh {clue} cari {bug}? | |
| 62 | Game 3 play space: answer 2 | Now I know. The {clue} fooled me. | Sekarang saya tahu, {clue} tipu saya. | |
| 63 | Game 3 play space: question 3 | How do I spot the {bug}? | Macam mana nak cam {bug}? | |
| 64 | Game 3 play space: answer 3 | Now I look at better clues. | Sekarang saya tengok petunjuk lebih baik. | |
| 65 | Game 3 play space: name (a bug clue) | colour | warna | |
| 66 | Game 3 play space: name (a bug clue) | size | saiz | |
| 67 | Game 3 play space: name (a bug clue) | spots | bintik | |
| 68 | Game 3 play space: name (a bug clue) | stripes | jalur | |
| 69 | Game 3 play space: name (a bug clue) | wings | sayap | |
| 70 | Game 3 play space: name (a bug clue) | legs | kaki | |
| 71 | Game 3 play space: name (a bug clue) | shell | cengkerang | |
| 72 | Game 4 play space: question 1 | Why is that {veg} so dry? | Kenapa {veg} itu kering? | |
| 73 | Game 4 play space: answer 1 | Now I know {look} {veg+s} too. | Sekarang saya kenal {veg} {look} juga. | |
| 74 | Game 4 play space: question 2 | Have I seen every {veg}? | Sudahkah saya nampak semua {veg}? | |
| 75 | Game 4 play space: answer 2 | I only know what I've seen. | Saya cuma tahu apa yang saya nampak. | |
| 76 | Game 4 play space: question 3 | Which {veg+s} did I miss? | {veg} mana yang saya terlepas? | |
| 77 | Game 4 play space: answer 3 | {look} ones are {veg+s} too. | Yang {look} pun {veg} juga. | |
| 78 | Game 4 play space: name (a vegetable look) | tiny | kecil | |
| 79 | Game 4 play space: name (a vegetable look) | big | besar | |
| 80 | Game 4 play space: name (a vegetable look) | long | panjang | |
| 81 | Game 4 play space: name (a vegetable look) | round | bulat | |
| 82 | Game 5 play space: question 1 | Am I ready for {day}? | Saya sedia untuk {day}? | |
| 83 | Game 5 play space: answer 1 | Now I know clothes for {day}. | Sekarang saya tahu baju untuk {day}. | |
| 84 | Game 5 play space: question 2 | Will my dolls be cosy there? | Anak patung saya selesa di sana? | |
| 85 | Game 5 play space: answer 2 | Now I know. Tests show my mistakes. | Sekarang saya tahu. Ujian tunjuk silap saya. | |
| 86 | Game 5 play space: question 3 | Can you test what I learned? | Boleh kamu uji apa saya belajar? | |
| 87 | Game 5 play space: answer 3 | Now I know. Better examples fix me. | Sekarang saya tahu. Contoh baik betulkan saya. | |
| 88 | Game 6 play space: question 1 | Can you start a pattern for me? | Boleh kamu mulakan corak untuk saya? | |
| 89 | Game 6 play space: answer 1 | Now I know. I guess from patterns. | Sekarang saya tahu. Saya teka dari corak. | |
| 90 | Game 6 play space: question 2 | Shall I finish your pattern train? | Boleh saya habiskan kereta api corak kamu? | |
| 91 | Game 6 play space: answer 2 | Now I know how to finish it. | Sekarang saya tahu cara habiskannya. | |
| 92 | Game 6 play space: question 3 | What comes next on the train? | Apa seterusnya di kereta api? | |
| 93 | Game 6 play space: answer 3 | Now I know what comes next. | Sekarang saya tahu apa seterusnya. | |
| 94 | Game 7 play space: question 1 | Can the puppy reach that treat? | Boleh anak anjing sampai ke ganjaran itu? | |
| 95 | Game 7 play space: answer 1 | Now I know. Treats teach the way. | Sekarang saya tahu. Ganjaran ajar jalannya. | |
| 96 | Game 7 play space: question 2 | Where should the treat go? | Ganjaran itu patut pergi ke mana? | |
| 97 | Game 7 play space: answer 2 | It tried, got treats, got quicker. | Ia cuba, dapat ganjaran, jadi cepat. | |
| 98 | Game 7 play space: question 3 | Can the puppy learn the way there? | Boleh anak anjing belajar jalan ke sana? | |
| 99 | Game 7 play space: answer 3 | Now I know. Each try teaches more. | Sekarang saya tahu. Setiap cubaan ajar lagi. | |
| 100 | Game 8 play space: question 1 | Which question splits them? | Soalan mana yang asingkan mereka? | |
| 101 | Game 8 play space: answer 1 | Now I know. Yes or no sorts them. | Sekarang saya tahu. Ya atau tidak asingkan mereka. | |
| 102 | Game 8 play space: question 2 | Where does the {a} live? | {a} tinggal di mana? | |
| 103 | Game 8 play space: answer 2 | Now I know which question splits them. | Sekarang saya tahu soalan yang asingkan mereka. | |
| 104 | Game 8 play space: question 3 | Can you show me who lives where? | Boleh kamu tunjuk siapa tinggal di mana? | |
| 105 | Game 8 play space: answer 3 | Now I know. Your examples showed me. | Sekarang saya tahu. Contoh kamu tunjuk saya. | |
| 106 | Game 9 play space: question 1 | Where do {vehicle+s} go? | {vehicle} pergi ke mana? | |
| 107 | Game 9 play space: answer 1 | Now I know: {vehicle+s} go {home}. | Sekarang saya tahu: {vehicle} pergi ke {home}. | |
| 108 | Game 9 play space: question 2 | Which helper knows {vehicle+s}? | Pembantu mana kenal {vehicle}? | |
| 109 | Game 9 play space: answer 2 | Now I know. Tiny helpers vote together. | Sekarang saya tahu. Pembantu kecil mengundi bersama. | |
| 110 | Game 9 play space: question 3 | Can my helpers spot {vehicle+s}? | Boleh pembantu saya kenal {vehicle}? | |
| 111 | Game 9 play space: answer 3 | When I was wrong, my wires changed. | Bila saya salah, wayar saya berubah. | |
| 112 | Game 9 play space: name (a vehicle) | bus | bas | |
| 113 | Game 9 play space: name (a vehicle) | bike | basikal | |
| 114 | Game 9 play space: name (a vehicle) | tractor | traktor | |
| 115 | Game 9 play space: name (a vehicle) | train | kereta api | |
| 116 | Game 9 play space: name (a vehicle) | plane | kapal terbang | |
| 117 | Game 9 play space: name (a vehicle) | boat | perahu | |
| 118 | Game 9 play space: name (a vehicle) | scooter | skuter | |
| 119 | Game 9 play space: name (a vehicle) | fire engine | kereta bomba | |
| 120 | Game 9 play space: name (a vehicle) | van | van | |
| 121 | Game 9 play space: name (a vehicle) | helicopter | helikopter | |
| 122 | Game 9 play space: name (a vehicle) | hot-air balloon | belon udara panas | |
| 123 | Game 9 play space: name (a vehicle) | submarine | kapal selam | |
| 124 | Game 9 play space: name (where it goes) | on the road | jalan raya | |
| 125 | Game 9 play space: name (where it goes) | in the sky | langit | |
| 126 | Game 9 play space: name (where it goes) | to sea | laut | |
| 127 | Game 10 play space, checking wish: question 1 | Did I tag the pets right? | Betulkah tanda haiwan saya? | |
| 128 | Game 10 play space, checking wish: answer 1 | Now I know. Checks catch my mistakes. | Sekarang saya tahu. Semakan jumpa silap saya. | |
| 129 | Game 10 play space, checking wish: question 2 | Can you check my tags? | Boleh kamu periksa tanda saya? | |
| 130 | Game 10 play space, checking wish: answer 2 | AI can be wrong. You checked. | AI boleh silap. Kamu sudah periksa. | |
| 131 | Game 10 play space, checking wish: question 3 | Are my pet tags right? | Tanda haiwan saya betul? | |
| 132 | Game 10 play space, checking wish: answer 3 | Now I know. People check my work. | Sekarang saya tahu. Manusia periksa kerja saya. | |
| 133 | Game 10 play space, unknown pet wish: question 1 | I don't know these pets. Do you? | Saya tak kenal haiwan ini. Kamu kenal? | |
| 134 | Game 10 play space, unknown pet wish: answer 1 | Now I know. I can ask when unsure. | Sekarang saya tahu. Saya boleh tanya. | |
| 135 | Game 10 play space, unknown pet wish: question 2 | Who are these new pets? | Siapa haiwan baru ini? | |
| 136 | Game 10 play space, unknown pet wish: answer 2 | It's OK to say "I don't know". | Tak apa cakap "Saya tak tahu". | |
| 137 | Game 10 play space, unknown pet wish: question 3 | What is this pet? | Haiwan apa ini? | |
| 138 | Game 10 play space, unknown pet wish: answer 3 | Now I know them. You told me. | Sekarang saya kenal. Kamu beritahu saya. | |
| 139 | Game 10 play space, wrong photo wish: question 1 | Are my photos named right? | Betulkah nama gambar saya? | |
| 140 | Game 10 play space, wrong photo wish: answer 1 | Now I know. Good examples matter. | Sekarang saya tahu. Contoh yang betul penting. | |
| 141 | Game 10 play space, wrong photo wish: question 2 | Is one of my photos wrong? | Ada gambar saya yang salah? | |
| 142 | Game 10 play space, wrong photo wish: answer 2 | Wrong examples made wrong tags. | Contoh salah buat tanda salah. | |
| 143 | Game 10 play space, wrong photo wish: question 3 | Did I learn these right? | Betulkah saya belajar ini? | |
| 144 | Game 10 play space, wrong photo wish: answer 3 | Now I know. You fixed my examples. | Sekarang saya tahu. Kamu betulkan contoh saya. | |
| 145 | Game 11 play space: question 1 | Which plants go together? | Pokok mana pergi bersama? | |
| 146 | Game 11 play space: answer 1 | Now I know. I found groups myself. | Sekarang saya tahu. Saya jumpa kumpulan sendiri. | |
| 147 | Game 11 play space: question 2 | By {way}? Which plants go together? | Ikut {way}? Pokok mana sekumpulan? | |
| 148 | Game 11 play space: answer 2 | Now I know. I grouped by {way}. | Sekarang saya tahu. Saya kumpul ikut {way}. | |
| 149 | Game 11 play space: question 3 | How many groups? Which way? | Berapa kumpulan? Ikut cara mana? | |
| 150 | Game 11 play space: answer 3 | Now I know. Many ways to group. | Sekarang saya tahu. Banyak cara untuk kumpul. | |
| 151 | Game 11 play space: name (a way to group) | colour | warna | |
| 152 | Game 11 play space: name (a way to group) | shape | bentuk | |
| 153 | Game 11 play space: name (a way to group) | size | saiz | |
| 154 | Game 11 play space: name (a way to group) | flower or leaf | bunga atau daun | |
| 155 | Game 12 play space, one doodle: question 1 | Can you show me {d1}? | Boleh kamu tunjukkan saya {n1}? | |
| 156 | Game 12 play space, one doodle: answer 1 | Now I know {n1+s}. | Sekarang saya kenal {n1}. | |
| 157 | Game 12 play space, one doodle: question 2 | What does {d1} look like? | {n1} rupanya macam mana? | |
| 158 | Game 12 play space, one doodle: answer 2 | Your drawings taught me {n1+s}. | Lukisan kamu ajar saya {n1}. | |
| 159 | Game 12 play space, one doodle: question 3 | Will you draw {d1} for me? | Boleh kamu lukis {n1} untuk saya? | |
| 160 | Game 12 play space, one doodle: answer 3 | I only know what I've seen. | Saya cuma kenal apa yang saya lihat. | |
| 161 | Game 12 play space, two doodles: question 1 | Can I see {d1} and {d2}? | Boleh saya lihat {n1} dan {n2}? | |
| 162 | Game 12 play space, two doodles: answer 1 | Now I know {n1+s} and {n2+s}. | Sekarang saya kenal {n1} dan {n2}. | |
| 163 | Game 12 play space, two doodles: question 2 | What do {n1+s} and {n2+s} look like? | {n1} dan {n2} rupa macam mana? | |
| 164 | Game 12 play space, two doodles: answer 2 | Your drawings taught me both. | Lukisan kamu ajar saya kedua-duanya. | |
| 165 | Game 12 play space, two doodles: question 3 | Will you draw {d1} and {d2}? | Boleh kamu lukis {n1} dan {n2}? | |
| 166 | Game 12 play space, two doodles: answer 3 | I only know what I've seen. | Saya cuma kenal apa yang saya lihat. | |
| 167 | Game 13 play space: question 1 | Can we make this new one? | Boleh kita buat yang baru ini? | |
| 168 | Game 13 play space: answer 1 | Now I know. It came from yours. | Sekarang saya tahu. Ia datang daripada makhluk kamu. | |
| 169 | Game 13 play space: question 2 | Can I make a new critter? | Boleh saya buat makhluk baru? | |
| 170 | Game 13 play space: answer 2 | I made it from what I saw. | Saya buat daripada apa yang saya nampak. | |
| 171 | Game 13 play space: question 3 | What can I make from yours? | Apa saya boleh buat daripada makhluk kamu? | |
| 172 | Game 13 play space: answer 3 | I only mix what I've seen. | Saya cuma campur apa yang saya nampak. | |
| 173 | Game 13 play space: oops 1 | Hmm. I haven't seen that yet. | Hmm. Saya belum nampak itu. | |
| 174 | Game 13 play space: oops 2 | I can only use what I've seen. | Saya cuma boleh guna apa yang saya nampak. | |
| 175 | Game 13 play space: oops 3 | Hmm. Can you show me that one? | Hmm. Boleh kamu tunjuk yang itu? | |
| 176 | Game 14 play space: question 1 | What food do you like? | Kamu suka makanan apa? | |
| 177 | Game 14 play space: answer 1 | Now I know what you like. | Sekarang saya tahu apa kamu suka. | |
| 178 | Game 14 play space: question 2 | Can I suggest something you like? | Boleh saya cadang benda yang kamu suka? | |
| 179 | Game 14 play space: answer 2 | Your yes and no taught me. | Ya dan tidak kamu ajar saya. | |
| 180 | Game 14 play space: question 3 | What shall I suggest next? | Apa saya patut cadang lepas ini? | |
| 181 | Game 14 play space: answer 3 | Friends like you helped me suggest. | Kawan macam kamu bantu saya cadang. | |

## Chinese (simplified)

Lines we are unsure about:
- #31 (game 13): "小怪物" (little monsters) is used for the made-up creatures. They are cute, not scary; is there
  a friendlier word?
- #10, "找错误": is "找错误" or "找出错误" better for children?
- #167 to #175 (game 13 play space) also use "小怪物" for the critters.
- #78 to #81: "小小", "大大", "长长", "圆圆" go before "的" ("小小的胡萝卜"). Do they read naturally?
- #51 "谁能做这个？" leaves out "order" (点的). Is that fine?

| # | Where | English | Chinese now | Better wording (leave blank if fine) |
|---|---|---|---|---|
| 1 | Game 1: title | Two cooks | 两个厨师 | |
| 2 | Game 2: title | Fruit shop | 水果店 | |
| 3 | Game 3: title | Bug hunt | 找虫子 | |
| 4 | Game 4: title | Robot gardener | 机器人园丁 | |
| 5 | Game 5: title | Dress the doll | 给娃娃穿衣服 | |
| 6 | Game 6: title | Train ride | 坐火车 | |
| 7 | Game 7: title | Robot puppy | 机器小狗 | |
| 8 | Game 8: title | Rock pool | 海边水池 | |
| 9 | Game 9: title | Busy road | 热闹的马路 | |
| 10 | Game 10: title | Pet show | 宠物秀 | |
| 11 | Game 11: title | Flower meadow | 花草地 | |
| 12 | Game 12: title | Art table | 画画桌 | |
| 13 | Game 13: title | Make a critter | 做小动物 | |
| 14 | Game 14: title | Picnic | 野餐 | |
| 15 | Game 15: title | Toy room | 玩具房 | |
| 16 | Game 1: end message | Rules only know what we wrote. A learning robot learns from examples! | 规则只知道我们写下的。会学习的机器人从例子中学习！ | |
| 17 | Game 2, level 1: end message | The robot learned from your examples! | 机器人从你的例子中学会了！ | |
| 18 | Game 2, level 2: end message | More examples help AI learn better. | 例子越多，AI 学得越好。 | |
| 19 | Game 2, level 3: end message | AI learns what people choose to teach it. | AI 学习人们选择教给它的东西。 | |
| 20 | Game 2, level 5: end message | The robot knows the moves you showed it. | 机器人认得你教给它的动作。 | |
| 21 | Game 3: end message | The robot found the clue that really matters! | 机器人找到了真正重要的线索！ | |
| 22 | Game 4: end message | The robot needed more kinds of examples! | 机器人需要更多种类的例子！ | |
| 23 | Game 5: end message | We tested the robot, fixed it, and it got better! | 我们测试了机器人，修正了它，它变得更好了！ | |
| 24 | Game 6: end message | The robot guesses what comes next from what it has seen. | 机器人根据它看到的东西，猜接下来是什么。 | |
| 25 | Game 7: end message | The robot learns by trying, and a treat tells it when it did well. | 机器人通过尝试来学习，奖励告诉它什么时候做对了。 | |
| 26 | Game 8: end message | The robot asks yes-or-no questions to decide. | 机器人问“是”或“不是”的问题来做决定。 | |
| 27 | Game 9: end message | Many tiny helpers each vote, and together they decide. | 很多小帮手各自投票，一起做决定。 | |
| 28 | Game 10: end message | Robots make mistakes. People check, and people are in charge. | 机器人会犯错。人来检查，人来做主。 | |
| 29 | Game 11: end message | Nobody told the robot the names. It found the groups by itself! | 没有人告诉机器人名字。它自己找到了分组！ | |
| 30 | Game 12: end message | The robot learned what things look like from our drawings! | 机器人从我们的画里学会了东西的样子！ | |
| 31 | Game 13: end message | The robot made new critters, but only out of the critters we showed it! | 机器人做出了新的小怪物，但只能用我们给它看过的小怪物来做！ | |
| 32 | Game 14: end message | The robot suggests things from what we like, and what friends like us like! | 机器人根据我们喜欢的东西，还有和我们一样的朋友喜欢的东西来推荐！ | |
| 33 | Game 15: end message | We decided what the robot learned. It learned our groups from our examples! | 我们决定机器人学什么。它从我们的例子里学会了我们的分组！ | |
| 34 | Every game: start of each level | How to play | 怎么玩 | |
| 35 | Game 1 play space, sandwich wish: question 1 | Can you show me this kind? | 可以给我看这种吗？ | |
| 36 | Game 1 play space, sandwich wish: answer 1 | Now I know. I copied your style. | 现在我知道了，我学了你的做法。 | |
| 37 | Game 1 play space, sandwich wish: question 2 | How do you make this one? | 这个怎么做？ | |
| 38 | Game 1 play space, sandwich wish: answer 2 | Your examples taught me this style. | 你的例子教会了我这种做法。 | |
| 39 | Game 1 play space, sandwich wish: question 3 | Can I learn this style? | 我能学会这种做法吗？ | |
| 40 | Game 1 play space, sandwich wish: answer 3 | Now I know. New things fit too. | 现在我知道了，新的东西也能用。 | |
| 41 | Game 1 play space, rule cook wish: question 1 | Can the rule cook finish one? | 规则厨师能做完一个吗？ | |
| 42 | Game 1 play space, rule cook wish: answer 1 | Now I know. People write the rules. | 现在我知道了，规则是人写的。 | |
| 43 | Game 1 play space, rule cook wish: question 2 | Why did the rule cook stop? | 规则厨师为什么停下了？ | |
| 44 | Game 1 play space, rule cook wish: answer 2 | Now I know. It only knows its card. | 现在我知道了，它只知道卡片上的。 | |
| 45 | Game 1 play space, rule cook wish: question 3 | What is on its card? | 它的卡片上写了什么？ | |
| 46 | Game 1 play space, rule cook wish: answer 3 | Now I know. You fixed its card. | 现在我知道了，你改好了它的卡片。 | |
| 47 | Game 1 play space, customer wish: question 1 | A customer! What do they want? | 有客人！他们要什么？ | |
| 48 | Game 1 play space, customer wish: answer 1 | Now I know. We check before serving. | 现在我知道了，上菜前要检查。 | |
| 49 | Game 1 play space, customer wish: question 2 | Can we make their order? | 我们能做他们点的吗？ | |
| 50 | Game 1 play space, customer wish: answer 2 | Now I know. I look closely at orders. | 现在我知道了，我要看清楚点了什么。 | |
| 51 | Game 1 play space, customer wish: question 3 | Who can make this order? | 谁能做这个？ | |
| 52 | Game 1 play space, customer wish: answer 3 | Now I know. Rules and learning both help. | 现在我知道了，规则和学习都有用。 | |
| 53 | Game 2 play space: question 1 | Can you show me {fruit+s}? | 可以给我看看{fruit}吗？ | |
| 54 | Game 2 play space: answer 1 | Now I know {fruit+s} from your examples. | 看了你的例子，现在我认识{fruit}了。 | |
| 55 | Game 2 play space: question 2 | Which ones are {fruit+s}? | 哪些是{fruit}？ | |
| 56 | Game 2 play space: answer 2 | I see. These are all {fruit+s}. | 我明白了，这些都是{fruit}。 | |
| 57 | Game 2 play space: question 3 | I want to learn {fruit+s}. | 我想认识{fruit}。 | |
| 58 | Game 2 play space: answer 3 | I learned {fruit+s} from what you gave. | 你给我的，教我认识了{fruit}。 | |
| 59 | Game 3 play space: question 1 | Which clue finds the {bug}? | 哪个线索能找出{bug}？ | |
| 60 | Game 3 play space: answer 1 | Now I know the {bug}'s clue. | 现在我知道{bug}的线索了。 | |
| 61 | Game 3 play space: question 2 | Can {clue} find the {bug}? | {clue}能找出{bug}吗？ | |
| 62 | Game 3 play space: answer 2 | Now I know. The {clue} fooled me. | 现在我知道了，{clue}骗了我。 | |
| 63 | Game 3 play space: question 3 | How do I spot the {bug}? | 我怎么认出{bug}？ | |
| 64 | Game 3 play space: answer 3 | Now I look at better clues. | 现在我会看更好的线索。 | |
| 65 | Game 3 play space: name (a bug clue) | colour | 颜色 | |
| 66 | Game 3 play space: name (a bug clue) | size | 大小 | |
| 67 | Game 3 play space: name (a bug clue) | spots | 斑点 | |
| 68 | Game 3 play space: name (a bug clue) | stripes | 条纹 | |
| 69 | Game 3 play space: name (a bug clue) | wings | 翅膀 | |
| 70 | Game 3 play space: name (a bug clue) | legs | 腿 | |
| 71 | Game 3 play space: name (a bug clue) | shell | 壳 | |
| 72 | Game 4 play space: question 1 | Why is that {veg} so dry? | 那个{veg}为什么干了？ | |
| 73 | Game 4 play space: answer 1 | Now I know {look} {veg+s} too. | 现在我也认识{look}的{veg}了。 | |
| 74 | Game 4 play space: question 2 | Have I seen every {veg}? | 每种{veg}我都见过吗？ | |
| 75 | Game 4 play space: answer 2 | I only know what I've seen. | 我只认识我见过的东西。 | |
| 76 | Game 4 play space: question 3 | Which {veg+s} did I miss? | 我漏掉了哪些{veg}？ | |
| 77 | Game 4 play space: answer 3 | {look} ones are {veg+s} too. | {look}的也是{veg}。 | |
| 78 | Game 4 play space: name (a vegetable look) | tiny | 小小 | |
| 79 | Game 4 play space: name (a vegetable look) | big | 大大 | |
| 80 | Game 4 play space: name (a vegetable look) | long | 长长 | |
| 81 | Game 4 play space: name (a vegetable look) | round | 圆圆 | |
| 82 | Game 5 play space: question 1 | Am I ready for {day}? | 我准备好过{day}了吗？ | |
| 83 | Game 5 play space: answer 1 | Now I know clothes for {day}. | 现在我知道{day}穿什么了。 | |
| 84 | Game 5 play space: question 2 | Will my dolls be cosy there? | 我的娃娃在那里会舒服吗？ | |
| 85 | Game 5 play space: answer 2 | Now I know. Tests show my mistakes. | 现在我知道了，测试能找出我的错。 | |
| 86 | Game 5 play space: question 3 | Can you test what I learned? | 你能测试我学到的吗？ | |
| 87 | Game 5 play space: answer 3 | Now I know. Better examples fix me. | 现在我知道了，更好的例子能改正我。 | |
| 88 | Game 6 play space: question 1 | Can you start a pattern for me? | 你能帮我开始一个规律吗？ | |
| 89 | Game 6 play space: answer 1 | Now I know. I guess from patterns. | 现在我知道了，我从规律去猜。 | |
| 90 | Game 6 play space: question 2 | Shall I finish your pattern train? | 我来接完你的规律火车好吗？ | |
| 91 | Game 6 play space: answer 2 | Now I know how to finish it. | 现在我知道怎么接完了。 | |
| 92 | Game 6 play space: question 3 | What comes next on the train? | 火车上接下来是什么？ | |
| 93 | Game 6 play space: answer 3 | Now I know what comes next. | 现在我知道接下来是什么了。 | |
| 94 | Game 7 play space: question 1 | Can the puppy reach that treat? | 小狗能拿到那里的奖励吗？ | |
| 95 | Game 7 play space: answer 1 | Now I know. Treats teach the way. | 现在我知道了，奖励教它认路。 | |
| 96 | Game 7 play space: question 2 | Where should the treat go? | 奖励要放在哪里呢？ | |
| 97 | Game 7 play space: answer 2 | It tried, got treats, got quicker. | 它试一试，得到奖励，越来越快。 | |
| 98 | Game 7 play space: question 3 | Can the puppy learn the way there? | 小狗能学会去那里的路吗？ | |
| 99 | Game 7 play space: answer 3 | Now I know. Each try teaches more. | 现在我知道了，每次尝试都学到更多。 | |
| 100 | Game 8 play space: question 1 | Which question splits them? | 哪个问题能分开它们？ | |
| 101 | Game 8 play space: answer 1 | Now I know. Yes or no sorts them. | 现在我知道了，是或否能分开它们。 | |
| 102 | Game 8 play space: question 2 | Where does the {a} live? | {a}住在哪里？ | |
| 103 | Game 8 play space: answer 2 | Now I know which question splits them. | 现在我知道哪个问题能分开它们了。 | |
| 104 | Game 8 play space: question 3 | Can you show me who lives where? | 你能告诉我谁住在哪里吗？ | |
| 105 | Game 8 play space: answer 3 | Now I know. Your examples showed me. | 现在我知道了，是你的例子教我的。 | |
| 106 | Game 9 play space: question 1 | Where do {vehicle+s} go? | {vehicle}去哪里？ | |
| 107 | Game 9 play space: answer 1 | Now I know: {vehicle+s} go {home}. | 现在我知道了：{vehicle}去{home}。 | |
| 108 | Game 9 play space: question 2 | Which helper knows {vehicle+s}? | 哪个小帮手认识{vehicle}？ | |
| 109 | Game 9 play space: answer 2 | Now I know. Tiny helpers vote together. | 现在我知道了，小帮手一起投票。 | |
| 110 | Game 9 play space: question 3 | Can my helpers spot {vehicle+s}? | 我的小帮手能认出{vehicle}吗？ | |
| 111 | Game 9 play space: answer 3 | When I was wrong, my wires changed. | 我错了，我的线就变一变。 | |
| 112 | Game 9 play space: name (a vehicle) | bus | 巴士 | |
| 113 | Game 9 play space: name (a vehicle) | bike | 自行车 | |
| 114 | Game 9 play space: name (a vehicle) | tractor | 拖拉机 | |
| 115 | Game 9 play space: name (a vehicle) | train | 火车 | |
| 116 | Game 9 play space: name (a vehicle) | plane | 飞机 | |
| 117 | Game 9 play space: name (a vehicle) | boat | 船 | |
| 118 | Game 9 play space: name (a vehicle) | scooter | 滑板车 | |
| 119 | Game 9 play space: name (a vehicle) | fire engine | 消防车 | |
| 120 | Game 9 play space: name (a vehicle) | van | 面包车 | |
| 121 | Game 9 play space: name (a vehicle) | helicopter | 直升机 | |
| 122 | Game 9 play space: name (a vehicle) | hot-air balloon | 热气球 | |
| 123 | Game 9 play space: name (a vehicle) | submarine | 潜水艇 | |
| 124 | Game 9 play space: name (where it goes) | on the road | 马路上 | |
| 125 | Game 9 play space: name (where it goes) | in the sky | 天上 | |
| 126 | Game 9 play space: name (where it goes) | to sea | 海里 | |
| 127 | Game 10 play space, checking wish: question 1 | Did I tag the pets right? | 我给宠物标对了吗？ | |
| 128 | Game 10 play space, checking wish: answer 1 | Now I know. Checks catch my mistakes. | 现在我知道了，检查能找到我的错。 | |
| 129 | Game 10 play space, checking wish: question 2 | Can you check my tags? | 你能检查我的名牌吗？ | |
| 130 | Game 10 play space, checking wish: answer 2 | AI can be wrong. You checked. | AI 会出错，你帮我检查了。 | |
| 131 | Game 10 play space, checking wish: question 3 | Are my pet tags right? | 我的宠物名牌对吗？ | |
| 132 | Game 10 play space, checking wish: answer 3 | Now I know. People check my work. | 现在我知道了，人来检查我的工作。 | |
| 133 | Game 10 play space, unknown pet wish: question 1 | I don't know these pets. Do you? | 这些宠物我不认识，你认识吗？ | |
| 134 | Game 10 play space, unknown pet wish: answer 1 | Now I know. I can ask when unsure. | 现在我知道了，不确定就可以问。 | |
| 135 | Game 10 play space, unknown pet wish: question 2 | Who are these new pets? | 这些新宠物是谁？ | |
| 136 | Game 10 play space, unknown pet wish: answer 2 | It's OK to say "I don't know". | 说“我不知道”也没关系。 | |
| 137 | Game 10 play space, unknown pet wish: question 3 | What is this pet? | 这是什么宠物？ | |
| 138 | Game 10 play space, unknown pet wish: answer 3 | Now I know them. You told me. | 现在我认识了，是你告诉我的。 | |
| 139 | Game 10 play space, wrong photo wish: question 1 | Are my photos named right? | 我的照片名字对吗？ | |
| 140 | Game 10 play space, wrong photo wish: answer 1 | Now I know. Good examples matter. | 现在我知道了，好例子很重要。 | |
| 141 | Game 10 play space, wrong photo wish: question 2 | Is one of my photos wrong? | 我有照片标错了吗？ | |
| 142 | Game 10 play space, wrong photo wish: answer 2 | Wrong examples made wrong tags. | 错的例子，带来错的名牌。 | |
| 143 | Game 10 play space, wrong photo wish: question 3 | Did I learn these right? | 这些我学对了吗？ | |
| 144 | Game 10 play space, wrong photo wish: answer 3 | Now I know. You fixed my examples. | 现在我知道了，你改好了我的例子。 | |
| 145 | Game 11 play space: question 1 | Which plants go together? | 哪些植物是一组？ | |
| 146 | Game 11 play space: answer 1 | Now I know. I found groups myself. | 现在我知道了，我自己找到了分组。 | |
| 147 | Game 11 play space: question 2 | By {way}? Which plants go together? | 按{way}？哪些植物是一组？ | |
| 148 | Game 11 play space: answer 2 | Now I know. I grouped by {way}. | 现在我知道了，我按{way}分了组。 | |
| 149 | Game 11 play space: question 3 | How many groups? Which way? | 分几组？按什么分？ | |
| 150 | Game 11 play space: answer 3 | Now I know. Many ways to group. | 现在我知道了，分组有很多方法。 | |
| 151 | Game 11 play space: name (a way to group) | colour | 颜色 | |
| 152 | Game 11 play space: name (a way to group) | shape | 形状 | |
| 153 | Game 11 play space: name (a way to group) | size | 大小 | |
| 154 | Game 11 play space: name (a way to group) | flower or leaf | 花或叶 | |
| 155 | Game 12 play space, one doodle: question 1 | Can you show me {d1}? | 你能给我看{n1}吗？ | |
| 156 | Game 12 play space, one doodle: answer 1 | Now I know {n1+s}. | 现在我认识{n1}了。 | |
| 157 | Game 12 play space, one doodle: question 2 | What does {d1} look like? | {n1}长什么样？ | |
| 158 | Game 12 play space, one doodle: answer 2 | Your drawings taught me {n1+s}. | 你的画教会我认{n1}。 | |
| 159 | Game 12 play space, one doodle: question 3 | Will you draw {d1} for me? | 你能为我画{n1}吗？ | |
| 160 | Game 12 play space, one doodle: answer 3 | I only know what I've seen. | 我只认识我见过的东西。 | |
| 161 | Game 12 play space, two doodles: question 1 | Can I see {d1} and {d2}? | 能给我看{n1}和{n2}吗？ | |
| 162 | Game 12 play space, two doodles: answer 1 | Now I know {n1+s} and {n2+s}. | 现在我认识{n1}和{n2}了。 | |
| 163 | Game 12 play space, two doodles: question 2 | What do {n1+s} and {n2+s} look like? | {n1}和{n2}长什么样？ | |
| 164 | Game 12 play space, two doodles: answer 2 | Your drawings taught me both. | 你的画教会我认这两样。 | |
| 165 | Game 12 play space, two doodles: question 3 | Will you draw {d1} and {d2}? | 你能画{n1}和{n2}吗？ | |
| 166 | Game 12 play space, two doodles: answer 3 | I only know what I've seen. | 我只认识我见过的东西。 | |
| 167 | Game 13 play space: question 1 | Can we make this new one? | 我们能做出这只新的吗？ | |
| 168 | Game 13 play space: answer 1 | Now I know. It came from yours. | 现在我知道了，它来自你的小怪物。 | |
| 169 | Game 13 play space: question 2 | Can I make a new critter? | 我能做一只新的小怪物吗？ | |
| 170 | Game 13 play space: answer 2 | I made it from what I saw. | 我用我见过的做出来了。 | |
| 171 | Game 13 play space: question 3 | What can I make from yours? | 用你的小怪物我能做什么？ | |
| 172 | Game 13 play space: answer 3 | I only mix what I've seen. | 我只会把见过的混在一起。 | |
| 173 | Game 13 play space: oops 1 | Hmm. I haven't seen that yet. | 嗯，我还没见过那个。 | |
| 174 | Game 13 play space: oops 2 | I can only use what I've seen. | 我只能用我见过的。 | |
| 175 | Game 13 play space: oops 3 | Hmm. Can you show me that one? | 嗯，你能给我看看那个吗？ | |
| 176 | Game 14 play space: question 1 | What food do you like? | 你喜欢什么食物？ | |
| 177 | Game 14 play space: answer 1 | Now I know what you like. | 现在我知道你喜欢什么了。 | |
| 178 | Game 14 play space: question 2 | Can I suggest something you like? | 我能推荐你喜欢的东西吗？ | |
| 179 | Game 14 play space: answer 2 | Your yes and no taught me. | 你的要和不要教会了我。 | |
| 180 | Game 14 play space: question 3 | What shall I suggest next? | 下一个我推荐什么好呢？ | |
| 181 | Game 14 play space: answer 3 | Friends like you helped me suggest. | 和你像的朋友帮我推荐。 | |

## Not in this list

The games use no other words: everything else is pictures, by design (children aged 5 can't read yet). The
menu shows the titles in the language chosen on the table.

The robot's lines for the older levels (kept beside the play spaces), the names that fill the {curly brackets}, and
the Toy room's lines are in ROBOT-TALK.md with their Malay and Chinese, not repeated here.
