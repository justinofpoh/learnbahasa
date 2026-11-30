import SwiftUI

extension Curriculum {
    static let unit14 = Unit(
        id: "u14",
        number: 14,
        indoTitle: "Rumah",
        title: "Home life",
        blurb: "Report what's broken, get it fixed, and get on with the neighbours.",
        accent: .kunyit,
        symbol: "house",
        lessons: [lesson141, lesson142, lesson143]
    )

    static let lesson141 = Lesson(
        id: "14.1",
        title: "Things break",
        subtitle: "rusak, mati, bocor",
        symbol: "wrench.and.screwdriver",
        steps: [
            .learn(
                "Three words for most problems",
                "rusak is broken. mati is off or dead: power, wifi, water. bocor is leaking. Add -nya to the thing, because you both know which one.",
                pattern: "AC-nya/O rusak/D",
                examples: [
                    Example("AC-nya rusak", "The air-con is broken"),
                    Example("Listriknya mati", "The power's out"),
                    Example("Atapnya bocor", "The roof is leaking"),
                    Example("Airnya tidak keluar", "No water's coming out")
                ]
            ),
            .pick(
                "The power just went out. Tell your landlady:",
                ["Bu, listriknya mati", "Bu, listriknya bocor", "Bu, listriknya sakit"],
                answer: "Bu, listriknya mati",
                why: "mati = off, not working. bocor is for leaks."
            ),
            .hear(
                "Wifinya mati lagi",
                ["The wifi's down again", "The wifi password changed", "The wifi is fast now"],
                answer: "The wifi's down again",
                why: "mati = dead, not working. lagi = again."
            ),
            .arrange(
                "The roof is leaking",
                "Atapnya bocor",
                extras: ["rusak", "mati"],
                why: "atap = roof, -nya = the. bocor = leaking."
            ),
            .learn(
                "How bad, and since when",
                "A little detail gets things fixed faster: how bad it is and how long it's been going on.",
                examples: [
                    Example("Agak rusak", "A bit broken"),
                    Example("Rusak total", "Completely broken"),
                    Example("Kadang-kadang mati", "It cuts out sometimes"),
                    Example("Dari kemarin", "Since yesterday")
                ]
            ),
            .pick(
                "The hot water cuts out sometimes:",
                ["Air panasnya kadang-kadang mati", "Air panasnya selalu panas", "Air panasnya kadang-kadang bocor"],
                answer: "Air panasnya kadang-kadang mati",
                why: "kadang-kadang = sometimes. mati = cuts out."
            ),
            .arrange(
                "The air-con has been broken since yesterday",
                "AC-nya rusak dari kemarin",
                alt: ["AC-nya rusak sejak kemarin"],
                extras: ["sejak", "besok"],
                why: "dari kemarin or sejak kemarin: both say since yesterday."
            ),
            .hear(
                "WC-nya mampet",
                ["The toilet is blocked", "The toilet is clean", "The toilet is outside"],
                answer: "The toilet is blocked",
                why: "mampet = blocked, clogged. WC (say \"we-se\") is the toilet."
            )
        ]
    )

    static let lesson142 = Lesson(
        id: "14.2",
        title: "Getting it fixed",
        subtitle: "tukang, diperbaiki, kapan bisa datang",
        symbol: "hammer",
        steps: [
            .learn(
                "Asking for a repair",
                "diperbaiki is \"be fixed\" (di- + perbaiki). The person who comes is a tukang, and there's one for everything: tukang listrik, tukang AC.",
                examples: [
                    Example("Bisa diperbaiki?", "Can it be fixed?"),
                    Example("Tolong panggil tukang", "Please call a repairman"),
                    Example("Kapan bisa datang?", "When can you come?"),
                    Example("Berapa ongkosnya?", "How much for the work?")
                ]
            ),
            .pick(
                "Ask if it can be fixed:",
                ["Bisa diperbaiki?", "Bisa memperbaiki?", "Bisa perbaiki saya?"],
                answer: "Bisa diperbaiki?",
                why: "di- turns it around: can it be fixed. memperbaiki needs someone doing the fixing."
            ),
            .arrange(
                "When can you come?",
                "Kapan bisa datang?",
                alt: ["Bisa datang kapan?"],
                extras: ["berapa", "pergi"],
                why: "kapan = when. datang = come."
            ),
            .hear(
                "Besok pagi saya ke sana",
                ["I'll come over tomorrow morning", "I came this morning", "Come tomorrow morning"],
                answer: "I'll come over tomorrow morning",
                why: "besok pagi = tomorrow morning. ke sana = (go) there."
            ),
            .learn(
                "Agreeing a time",
                "Pin the time, then a soft ya. kabari (let me know) comes from kabar, news.",
                examples: [
                    Example("Jam berapa?", "What time?"),
                    Example("Jam sembilan bisa?", "Is nine OK?"),
                    Example("Saya tunggu, ya", "I'll wait for you"),
                    Example("Kalau telat, kabari, ya", "If you're running late, let me know")
                ]
            ),
            .pick(
                "The repairman offers \"Jam dua, ya?\" Two is fine:",
                ["Bisa, saya tunggu", "Tidak tahu, saya tunggu", "Jam dua sudah"],
                answer: "Bisa, saya tunggu",
                why: "bisa = that works. saya tunggu = I'll be waiting."
            ),
            .arrange(
                "If you're running late, let me know",
                "Kalau telat, kabari, ya",
                alt: ["Kalau telat kabari ya", "Kalau terlambat, kabari, ya"],
                extras: ["terlambat", "jangan"],
                why: "kalau = if. telat is casual for terlambat."
            ),
            .pick(
                "Ask how much the work costs:",
                ["Berapa ongkosnya?", "Berapa orangnya?", "Ongkos di mana?"],
                answer: "Berapa ongkosnya?",
                why: "ongkos = the charge for work or a ride."
            )
        ]
    )

    static let lesson143 = Lesson(
        id: "14.3",
        title: "Good neighbours",
        subtitle: "mampir, numpang, pinjam",
        symbol: "person.2",
        steps: [
            .learn(
                "Little courtesies",
                "Neighbours notice manners. numpang (literally \"to ride along\") asks politely to use someone's space or time.",
                examples: [
                    Example("Numpang lewat, ya", "Excuse me, just passing through"),
                    Example("Numpang tanya", "Can I ask you something?"),
                    Example("Mampir dulu!", "Drop in for a bit!"),
                    Example("Ini oleh-oleh dari Jawa", "Here's a little gift from Java")
                ]
            ),
            .pick(
                "You need to squeeze past people sitting outside:",
                ["Numpang lewat, ya", "Numpang tanya, ya", "Mampir dulu, ya"],
                answer: "Numpang lewat, ya",
                why: "lewat = to pass. Saying it, often with a little bow, is a must."
            ),
            .hear(
                "Mampir dulu, Mbak!",
                ["Come in for a bit!", "Wait a moment!", "You go first!"],
                answer: "Come in for a bit!",
                why: "mampir = drop in. Often just friendly: Lain kali, ya (next time) is a fine reply."
            ),
            .arrange(
                "Next time, OK?",
                "Lain kali, ya",
                extras: ["dulu", "sekarang"],
                why: "lain kali = another time. A warm way to say not now."
            ),
            .learn(
                "Borrowing and returning",
                "pinjam is to borrow; kembalikan is to give back. Saying when you'll return it makes the yes easier.",
                examples: [
                    Example("Boleh pinjam tangga?", "Could I borrow a ladder?"),
                    Example("Nanti saya kembalikan", "I'll bring it back later"),
                    Example("Maaf, berisik", "Sorry about the noise"),
                    Example("Sampahnya dibuang di mana?", "Where does the rubbish go?")
                ]
            ),
            .pick(
                "Ask to borrow a ladder:",
                ["Boleh pinjam tangga?", "Boleh beli tangga?", "Tangga boleh pinjam saya?"],
                answer: "Boleh pinjam tangga?",
                why: "boleh = may I. pinjam = borrow; beli = buy."
            ),
            .arrange(
                "I'll bring it back later",
                "Nanti saya kembalikan",
                extras: ["besok", "pinjam"],
                why: "nanti = later today. kembalikan = give back."
            ),
            .hear(
                "Ini oleh-oleh dari Jawa",
                ["Here's a little gift from Java", "This came by post from Java", "I'm going back to Java"],
                answer: "Here's a little gift from Java",
                why: "oleh-oleh = a gift you bring back from a trip. Bringing some is expected."
            )
        ]
    )
}
