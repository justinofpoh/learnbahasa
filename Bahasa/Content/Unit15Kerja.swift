import SwiftUI

extension Curriculum {
    static let unit15 = Unit(
        id: "u15",
        number: 15,
        indoTitle: "Kerja & Chat",
        title: "Work and texting",
        blurb: "Talk about what you do, text like a local, and make plans that actually happen.",
        accent: .indigo,
        symbol: "message",
        lessons: [lesson151, lesson152, lesson153]
    )

    static let lesson151 = Lesson(
        id: "15.1",
        title: "What you do",
        subtitle: "kerja apa, kerja dari rumah",
        symbol: "laptopcomputer",
        steps: [
            .learn(
                "What do you do?",
                "Kerja apa? is the question. Answer with Saya + the job, or Saya kerja di + the place. No \"a\", no \"am\".",
                pattern: "Saya/S kerja/V di/L kafe/O",
                examples: [
                    Example("Kerja apa?", "What do you do?"),
                    Example("Saya guru", "I'm a teacher"),
                    Example("Saya kerja di kafe", "I work at a café"),
                    Example("Saya kerja dari rumah", "I work from home")
                ]
            ),
            .pick(
                "You work remotely. Say:",
                ["Saya kerja dari rumah", "Saya kerja ke rumah", "Saya rumah kerja"],
                answer: "Saya kerja dari rumah",
                why: "dari = from. ke would mean towards home."
            ),
            .arrange(
                "I'm a teacher",
                "Saya guru",
                alt: ["Saya adalah guru"],
                extras: ["adalah", "kerja"],
                why: "Just Saya + job. adalah also works, but sounds formal."
            ),
            .learn(
                "Job words",
                "Many jobs borrow English: desainer, programmer, fotografer. A few useful home-grown ones:",
                examples: [
                    Example("Saya punya usaha sendiri", "I run my own business"),
                    Example("Saya pensiunan", "I'm retired"),
                    Example("Saya mahasiswa", "I'm a university student"),
                    Example("Saya lagi cari kerja", "I'm looking for work")
                ]
            ),
            .hear(
                "Saya punya usaha sendiri",
                ["I run my own business", "I work alone", "I have my own house"],
                answer: "I run my own business",
                why: "usaha = business. sendiri = own, by yourself."
            ),
            .pick(
                "Ask a friend how work is going:",
                ["Gimana kerjaannya?", "Kerja di mana kamu?", "Kerjaan apa sih?"],
                answer: "Gimana kerjaannya?",
                why: "kerjaan = the job (casual), -nya = your. Gimana? = how is it?"
            ),
            .arrange(
                "I'm looking for work",
                "Saya lagi cari kerja",
                alt: ["Saya sedang cari kerja"],
                extras: ["sedang", "sudah"],
                why: "lagi or sedang = in the middle of. cari = look for."
            ),
            .hear(
                "Kerja dari jam berapa?",
                ["What time do you start work?", "Where do you work?", "How long have you worked?"],
                answer: "What time do you start work?",
                why: "dari jam berapa = from what time."
            )
        ]
    )

    static let lesson152 = Lesson(
        id: "15.2",
        title: "Texting",
        subtitle: "wkwk, otw, gpp, siap",
        symbol: "ellipsis.message",
        steps: [
            .learn(
                "WhatsApp shorthand",
                "Indonesian chats are packed with shortcuts. You'll read them long before you say them.",
                examples: [
                    Example("wkwk", "haha", note: "the more k's, the funnier"),
                    Example("otw", "on the way", note: "said o-te-we"),
                    Example("gpp", "no worries", note: "gak apa-apa"),
                    Example("bsk", "tomorrow", note: "besok"),
                    Example("sip!", "great, got it")
                ]
            ),
            .pick(
                "Your friend texts \"Udah otw?\" They're asking:",
                ["Are you on your way?", "Are you awake?", "Are you OK?"],
                answer: "Are you on your way?",
                why: "udah = already. otw = on the way."
            ),
            .hear(
                "Oke, nanti kabari, ya",
                ["OK, let me know later", "OK, see you later", "OK, call me now"],
                answer: "OK, let me know later",
                why: "nanti = later. kabari = let me know."
            ),
            .learn(
                "Friendly sign-offs",
                "Short replies carry a lot of warmth. Siap! (literally \"ready!\") is the everyday \"will do\".",
                examples: [
                    Example("Makasih banyak, ya!", "Thanks so much!"),
                    Example("Sama-sama", "You're welcome", note: "usually with 🙏"),
                    Example("Siap!", "Will do!"),
                    Example("Hati-hati di jalan", "Safe travels")
                ]
            ),
            .pick(
                "Your landlady texts \"Besok tukang datang jam 9.\" Reply:",
                ["Siap, Bu. Makasih!", "Siap, Bu. Sama-sama!", "Gpp, Bu. Wkwk"],
                answer: "Siap, Bu. Makasih!",
                why: "Siap = noted, will do. Sama-sama answers thanks; wkwk is for friends."
            ),
            .arrange(
                "No worries, I'm on my way",
                "Gpp, aku otw",
                extras: ["wkwk", "bsk"],
                why: "gpp = no worries. aku fits a casual chat."
            ),
            .hear(
                "Sip, sampai nanti!",
                ["Great, see you later!", "Wait, I'm almost there!", "Sure, see you tomorrow!"],
                answer: "Great, see you later!",
                why: "sip = great. sampai nanti = until later. Tomorrow would be sampai besok."
            ),
            .pick(
                "Something in the group chat is hilarious. Reply like a local:",
                ["Wkwkwk", "Hahaha saya tertawa", "Lucu adalah"],
                answer: "Wkwkwk",
                why: "wkwk is how Indonesians type laughter."
            )
        ]
    )

    static let lesson153 = Lesson(
        id: "15.3",
        title: "Making plans",
        subtitle: "ketemu, jadi, batal",
        symbol: "calendar",
        steps: [
            .learn(
                "Setting it up",
                "ketemu is the everyday \"meet up\". jemput is to pick someone up, and you'll hear it from every driver.",
                examples: [
                    Example("Ketemu di mana?", "Where shall we meet?"),
                    Example("Jam berapa?", "What time?"),
                    Example("Ketemu di sana aja", "Let's just meet there"),
                    Example("Aku jemput, ya", "I'll pick you up")
                ]
            ),
            .pick(
                "Ask where to meet:",
                ["Ketemu di mana?", "Ketemu kapan di?", "Di mana ketemu siapa?"],
                answer: "Ketemu di mana?",
                why: "di mana = where, and it usually comes last."
            ),
            .learn(
                "Is it still on?",
                "jadi asks whether a plan is still happening. batal means it's off. Plans shift a lot, so these get used daily.",
                examples: [
                    Example("Jadi gak?", "Is it still on?"),
                    Example("Jadi, dong!", "Of course it's on!"),
                    Example("Maaf, batal, ya", "Sorry, I have to cancel"),
                    Example("Telat dikit, ya", "I'll be a little late")
                ]
            ),
            .hear(
                "Jadi ketemu nanti malam?",
                ["Are we still meeting tonight?", "Did we meet last night?", "Shall we meet tomorrow?"],
                answer: "Are we still meeting tonight?",
                why: "jadi = still on. nanti malam = tonight."
            ),
            .arrange(
                "Sorry, I'll be a little late",
                "Maaf, telat dikit, ya",
                alt: ["Maaf telat dikit ya", "Maaf, telat sedikit, ya"],
                extras: ["sedikit", "batal"],
                why: "telat = late, dikit = a little (casual sedikit)."
            ),
            .pick(
                "It's pouring and the beach plan is off. Text:",
                ["Maaf, batal, ya. Hujan", "Maaf, jadi, ya. Hujan", "Maaf, telat, ya. Hujan"],
                answer: "Maaf, batal, ya. Hujan",
                why: "batal = cancelled. jadi would say it's still on."
            ),
            .arrange(
                "I'll pick you up at seven",
                "Aku jemput jam tujuh",
                alt: ["Saya jemput jam tujuh"],
                extras: ["saya", "delapan"],
                why: "jemput = pick up. jam tujuh = seven o'clock."
            ),
            .hear(
                "Ketemu di sana aja",
                ["Let's just meet there", "Let's meet here instead", "It's only there"],
                answer: "Let's just meet there",
                why: "aja softens it: let's just. di sana = there."
            )
        ]
    )
}
