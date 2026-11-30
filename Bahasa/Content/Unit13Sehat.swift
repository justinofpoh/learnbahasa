import SwiftUI

extension Curriculum {
    static let unit13 = Unit(
        id: "u13",
        number: 13,
        indoTitle: "Sehat",
        title: "Health",
        blurb: "Say what hurts, get the right medicine, and handle an emergency.",
        accent: .jambu,
        symbol: "cross.case",
        lessons: [lesson131, lesson132, lesson133]
    )

    static let lesson131 = Lesson(
        id: "13.1",
        title: "What hurts",
        subtitle: "sakit, pusing, masuk angin",
        symbol: "bandage",
        steps: [
            .learn(
                "sakit + where",
                "sakit means sick or sore. Put the body part after it, or put the body part first: both are everyday.",
                pattern: "Saya/S sakit/D kepala/O",
                examples: [
                    Example("Saya sakit kepala", "I have a headache"),
                    Example("Perut saya sakit", "My stomach hurts"),
                    Example("Saya sakit gigi", "I have toothache"),
                    Example("Kaki saya sakit", "My leg hurts")
                ]
            ),
            .pick(
                "Your head is pounding. Say:",
                ["Saya sakit kepala", "Saya sakit perut", "Kepala saya senang"],
                answer: "Saya sakit kepala",
                why: "kepala = head. perut is the stomach."
            ),
            .learn(
                "Feeling unwell",
                "A few words cover most of it. masuk angin, literally \"wind got in\", is the classic Indonesian complaint for feeling run-down and chilled.",
                examples: [
                    Example("Saya pusing", "I'm dizzy, my head's spinning"),
                    Example("Saya demam", "I've got a fever"),
                    Example("Saya masuk angin", "I'm feeling run-down"),
                    Example("Saya mual", "I feel sick", note: "nauseous")
                ]
            ),
            .hear(
                "Saya masuk angin",
                ["I'm feeling run-down", "The wind is strong", "I'm going inside"],
                answer: "I'm feeling run-down",
                why: "masuk angin = a cold, achy, run-down feeling. Expect to be offered hot ginger tea."
            ),
            .arrange(
                "My stomach hurts",
                "Perut saya sakit",
                alt: ["Saya sakit perut"],
                extras: ["kepala", "sudah"],
                why: "Body part, owner, then sakit. Saya sakit perut means the same."
            ),
            .pick(
                "The pharmacist asks \"Sejak kapan?\" It started yesterday:",
                ["Sejak kemarin", "Sampai besok", "Kemarin depan"],
                answer: "Sejak kemarin",
                why: "sejak = since. sampai = until."
            ),
            .hear(
                "Saya demam sejak tadi malam",
                ["I've had a fever since last night", "I'll have dinner tonight", "I was hot last night"],
                answer: "I've had a fever since last night",
                why: "demam = fever. tadi malam = last night."
            ),
            .arrange(
                "I'm dizzy and I feel sick",
                "Saya pusing dan mual",
                extras: ["tapi", "sakit"],
                why: "dan joins the two describers. No \"I feel\" needed."
            )
        ]
    )

    static let lesson132 = Lesson(
        id: "13.2",
        title: "At the apotek",
        subtitle: "obat, tiga kali sehari",
        symbol: "pills",
        steps: [
            .learn(
                "Asking for medicine",
                "Name the thing first: obat (medicine), then what it's for. Pharmacists in Indonesia give a lot of advice, so ask away.",
                examples: [
                    Example("Ada obat sakit kepala?", "Do you have something for a headache?"),
                    Example("Saya alergi penisilin", "I'm allergic to penicillin"),
                    Example("Perlu resep dokter?", "Do I need a prescription?"),
                    Example("Untuk anak-anak bisa?", "Is it OK for children?")
                ]
            ),
            .pick(
                "Ask if they have something for a headache:",
                ["Ada obat sakit kepala?", "Ada sakit kepala obat?", "Obat ada kepala sakit?"],
                answer: "Ada obat sakit kepala?",
                why: "obat first, then what it's for: obat sakit kepala."
            ),
            .learn(
                "Reading the dose",
                "Doses are counted as times a day. sesudah (or setelah) and sebelum makan say whether to take it after or before food.",
                pattern: "Tiga/X kali/X sehari/T",
                examples: [
                    Example("Tiga kali sehari", "Three times a day"),
                    Example("Sesudah makan", "After meals"),
                    Example("Satu tablet", "One tablet"),
                    Example("Diminum sampai habis", "Take until finished", note: "often on antibiotics")
                ]
            ),
            .hear(
                "Dua kali sehari, sesudah makan",
                ["Twice a day, after meals", "Two tablets, before meals", "Every two days, with food"],
                answer: "Twice a day, after meals",
                why: "dua kali = twice. sehari = a day, per day."
            ),
            .arrange(
                "Three times a day, after meals",
                "Tiga kali sehari, sesudah makan",
                alt: ["Tiga kali sehari sesudah makan", "Tiga kali sehari, setelah makan"],
                extras: ["sebelum", "setelah"],
                why: "kali = times. sesudah and setelah both mean after."
            ),
            .pick(
                "Tell them you're allergic to penicillin:",
                ["Saya alergi penisilin", "Saya suka penisilin", "Penisilin alergi saya"],
                answer: "Saya alergi penisilin",
                why: "alergi + what you react to. Worth saying at every pharmacy."
            ),
            .hear(
                "Perlu resep dokter?",
                ["Do I need a doctor's prescription?", "Is the doctor in?", "Can I see the doctor?"],
                answer: "Do I need a doctor's prescription?",
                why: "resep = prescription. It also means recipe."
            ),
            .pick(
                "Ask if it's OK for children:",
                ["Untuk anak-anak bisa?", "Untuk anak-anak sakit?", "Anak-anak bisa untuk?"],
                answer: "Untuk anak-anak bisa?",
                why: "untuk = for. bisa? here asks whether it's OK."
            )
        ]
    )

    static let lesson133 = Lesson(
        id: "13.3",
        title: "Emergencies",
        subtitle: "tolong, awas, hati-hati",
        symbol: "exclamationmark.triangle",
        steps: [
            .learn(
                "When it's urgent",
                "tolong is both \"help!\" and \"please do this for me\". 112 is the emergency number from any phone in Indonesia.",
                examples: [
                    Example("Tolong!", "Help!"),
                    Example("Tolong panggil ambulans", "Please call an ambulance"),
                    Example("Ada kecelakaan", "There's been an accident"),
                    Example("Rumah sakit terdekat di mana?", "Where's the nearest hospital?", note: "ter- = the most: terdekat = nearest")
                ]
            ),
            .pick(
                "Ask where the nearest hospital is:",
                ["Rumah sakit terdekat di mana?", "Di mana rumah terdekat?", "Rumah sakit di mana sakit?"],
                answer: "Rumah sakit terdekat di mana?",
                why: "rumah sakit = hospital (literally \"sick house\"). Drop sakit and you're asking for the nearest house."
            ),
            .arrange(
                "Please call an ambulance",
                "Tolong panggil ambulans",
                extras: ["jangan", "polisi"],
                why: "tolong + what you need done. panggil = to call."
            ),
            .learn(
                "Staying safe",
                "awas is the shout for \"watch out\". hati-hati is the gentler \"be careful\", and also how people say goodbye.",
                examples: [
                    Example("Awas, licin!", "Watch out, it's slippery!"),
                    Example("Hati-hati di jalan", "Take care on the road"),
                    Example("Saya tersesat", "I'm lost"),
                    Example("Dompet saya hilang", "My wallet's gone")
                ]
            ),
            .hear(
                "Awas, licin!",
                ["Watch out, it's slippery!", "Careful, it's hot!", "Look, it's shiny!"],
                answer: "Watch out, it's slippery!",
                why: "licin = slippery. Think wet temple steps."
            ),
            .pick(
                "You've lost your way. Say:",
                ["Saya tersesat", "Saya terlambat", "Saya tertidur"],
                answer: "Saya tersesat",
                why: "tersesat = lost. terlambat = late; tertidur = fell asleep."
            ),
            .arrange(
                "There's been an accident",
                "Ada kecelakaan",
                extras: ["tidak", "rumah"],
                why: "ada = there is. kecelakaan = accident."
            ),
            .pick(
                "Someone's about to step on a broken board. Shout:",
                ["Awas!", "Silakan!", "Permisi!"],
                answer: "Awas!",
                why: "Awas! = Watch out! The other two invite them to go ahead."
            )
        ]
    )
}
