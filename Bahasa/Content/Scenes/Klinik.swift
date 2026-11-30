import Foundation

// Place: Klinik (a small clinic). Indonesian still needs the native-speaker check (spec §12.1).

extension SceneLibrary {
    static let dokterAyu = Character(
        id: "dokter-ayu",
        name: "Dokter Ayu",
        role: "doctor at a small clinic",
        register: .neutral,
        addressAs: ["Dok", "Bu"],
        moods: [.warm, .busy],
        defaultMood: .warm,
        confused: [
            Utterance("Maaf, bisa diulang?", gloss: "Sorry, could you say that again?"),
            Utterance("Pelan-pelan saja. Sakitnya di mana?", gloss: "Take it slowly. Where does it hurt?"),
            Utterance("Hmm, maksudnya bagaimana?", gloss: "Hmm, what do you mean?")
        ]
    )

    static let klinikDokter = RehearsalScene(
        id: "id.klinik.dokter",
        language: "id",
        place: "Klinik",
        title: "Ke dokter",
        titleEn: "Seeing a doctor",
        setting: "A small clinic off the main road. A fan turns slowly; the doctor waves you into her room.",
        level: .getBy,
        accent: .jambu,
        symbol: "stethoscope",
        character: dokterAyu,
        goalSummary: "Say what's wrong and since when, mention your allergy, and understand how to take the medicine.",
        goals: [
            GoalFlag(id: "symptom", label: "Say what hurts"),
            GoalFlag(id: "since", label: "Say since when"),
            GoalFlag(id: "allergy", label: "Mention your allergy"),
            GoalFlag(id: "dose", label: "Check the dose")
        ],
        warmUps: [
            WarmUp(title: "What hurts · sakit, pusing", lessonID: "13.1"),
            WarmUp(title: "Doses · tiga kali sehari", lessonID: "13.2")
        ],
        culture: [
            "Small clinics (klinik) see walk-ins without an appointment. Bring your passport for the form.",
            "Doctors are often called Dok, short for dokter. Medicine is usually handed over right there, with the dose written on the packet."
        ],
        slots: [.name],
        entry: "k1",
        nodes: [
            SceneNode(
                id: "k1",
                them: Utterance("Silakan duduk. Ada keluhan apa?", casual: "Kenapa, Mas? Sakit apa?",
                                gloss: "Please sit down. What's the problem?", chips: "Silakan/X duduk/V Ada/V keluhan/O apa/Q"),
                variants: [.busy: Utterance("Ya, sakit apa?", gloss: "Yes, what's wrong?")],
                replies: [
                    .natural("Saya demam dan sakit kepala, Dok.", "I've got a fever and a headache.",
                             accept: ["saya demam dan sakit kepala", "demam dan sakit kepala", "saya demam sakit kepala"],
                             sets: ["symptom"], next: "k2", chips: "Saya/S demam/D dan/L sakit_kepala/O Dok/X"),
                    .natural("Perut saya sakit, Dok.", "My stomach hurts.",
                             accept: ["perut saya sakit", "saya sakit perut", "sakit perut"],
                             sets: ["symptom"], next: "k2", chips: "Perut/O saya/S sakit/D Dok/X"),
                    .understood("Saya sakit.", "I'm sick.", sets: ["symptom"], next: "k2",
                                coach: "She'll need to know where. Add the body part: Saya sakit kepala, or Perut saya sakit."),
                    .missed("Saya dokter.", "I'm a doctor.",
                            reaction: Utterance("Oh? Dokter juga? Hehe, jadi sakitnya apa?", gloss: "Oh? A doctor too? Heh, so what's wrong?"),
                            coach: "dokter is the doctor. You want sakit (sick, sore) + where: Saya sakit kepala."),
                    .missed("Kepala saya senang.", "My head is happy.",
                            reaction: Utterance("Senang? Hehe, bagus. Tapi sakitnya di mana?", gloss: "Happy? Heh, good. But where does it hurt?"),
                            coach: "senang is happy. For pain, use sakit: Kepala saya sakit.")
                ]
            ),
            SceneNode(
                id: "k2",
                them: Utterance("Sudah berapa lama?", casual: "Sejak kapan?",
                                gloss: "How long has it been?", chips: "Sudah/T berapa/Q lama/D"),
                replies: [
                    .natural("Sejak kemarin, Dok.", "Since yesterday.",
                             accept: ["sejak kemarin", "dari kemarin", "kemarin"],
                             sets: ["since"], next: "k3", chips: "Sejak/T kemarin/T Dok/X"),
                    .natural("Sudah dua hari.", "Two days now.",
                             accept: ["sudah dua hari", "dua hari", "udah dua hari"],
                             sets: ["since"], next: "k3", chips: "Sudah/T dua_hari/T"),
                    .natural("Sejak tadi malam.", "Since last night.",
                             accept: ["sejak tadi malam", "dari tadi malam", "tadi malam"],
                             sets: ["since"], next: "k3", chips: "Sejak/T tadi_malam/T"),
                    .missed("Sampai besok.", "Until tomorrow.",
                            reaction: Utterance("Sampai besok? Maksudnya mulai kapan?", gloss: "Until tomorrow? You mean when did it start?"),
                            coach: "sampai = until. To say when it started, use sejak: Sejak kemarin."),
                    .missed("Dua jam lagi.", "In two hours.",
                            reaction: Utterance("Lagi? Hmm, sudah sakit berapa lama?", gloss: "From now? Hmm, how long have you been ill?"),
                            coach: "lagi points forward in time. For time already passed: Sudah dua hari.")
                ]
            ),
            SceneNode(
                id: "k3",
                them: Utterance("Ada alergi obat?", casual: "Alergi obat gak?",
                                gloss: "Any allergies to medicine?", chips: "Ada/V alergi/D obat/O"),
                replies: [
                    .natural("Ada, Dok. Saya alergi penisilin.", "Yes. I'm allergic to penicillin.",
                             accept: ["saya alergi penisilin", "alergi penisilin", "ada saya alergi penisilin"],
                             sets: ["allergy"], next: "k4", chips: "Ada/V Dok/X Saya/S alergi/D penisilin/O"),
                    .natural("Penisilin, Dok.", "Penicillin.",
                             accept: ["penisilin", "penisilin dok"],
                             sets: ["allergy"], next: "k4", chips: "Penisilin/O Dok/X"),
                    .missed("Saya suka penisilin.", "I like penicillin.",
                            reaction: Utterance("Suka? Hehe. Maksudnya alergi, ya?", gloss: "Like it? Heh. You mean allergic?"),
                            coach: "suka = like. The word you want is alergi: Saya alergi penisilin."),
                    .off("Tidak ada, Dok.", "None.",
                         reaction: Utterance("Oke, tidak ada… Yakin? Penisilin juga tidak?", gloss: "OK, none… Sure? Not penicillin either?"),
                         coach: "In this chat you're allergic to penicillin, so say so: Saya alergi penisilin.")
                ]
            ),
            SceneNode(
                id: "k4",
                them: Utterance("Oke, ini obatnya. Diminum tiga kali sehari, sesudah makan.", casual: "Ini obatnya, tiga kali sehari, ya.",
                                gloss: "OK, here's your medicine. Take it three times a day, after meals.",
                                chips: "Diminum/V tiga_kali/X sehari/T sesudah/T makan/V"),
                focus: "numbers",
                replies: [
                    .natural("Tiga kali sehari, sesudah makan. Oke.", "Three times a day, after meals. OK.",
                             accept: ["tiga kali sehari sesudah makan", "tiga kali sehari", "oke tiga kali sehari"],
                             sets: ["dose"], next: "k5", chips: "Tiga_kali/X sehari/T sesudah/T makan/V"),
                    .natural("Sampai habis, Dok?", "Until it's all gone?",
                             accept: ["sampai habis", "diminum sampai habis", "harus sampai habis"],
                             sets: ["dose"], next: "k4b", chips: "Sampai/T habis/D Dok/X"),
                    .missed("Tiga tablet sekali, ya?", "Three tablets at once?",
                            reaction: Utterance("Bukan, bukan! Satu tablet, tiga kali sehari.", gloss: "No, no! One tablet, three times a day."),
                            coach: "tiga kali = three times. It's one tablet each time, three times a day."),
                    .missed("Sebelum makan, ya?", "Before meals?",
                            reaction: Utterance("Sesudah makan, ya. Jangan perut kosong.", gloss: "After meals. Not on an empty stomach."),
                            coach: "sesudah = after, sebelum = before. She said sesudah makan.")
                ]
            ),
            SceneNode(
                id: "k4b",
                them: Utterance("Iya, diminum sampai habis, ya. Tiga kali sehari.", gloss: "Yes, take them all, three times a day.",
                                chips: "Diminum/V sampai/T habis/D"),
                replies: [
                    .natural("Baik, Dok. Terima kasih.", "Understood, doctor. Thank you.",
                             accept: ["baik dok terima kasih", "baik terima kasih", "terima kasih dok"],
                             next: "k5", chips: "Baik/D Dok/X Terima_kasih/X"),
                    .natural("Siap, Dok. Makasih.", "Will do. Thanks.",
                             accept: ["siap dok", "siap makasih", "siap dok makasih"],
                             next: "k5", chips: "Siap/X Dok/X Makasih/X"),
                    .missed("Sama-sama, Dok.", "You're welcome.",
                            reaction: Utterance("Hehe, sama-sama juga.", gloss: "Heh, you're welcome too."),
                            coach: "sama-sama answers thanks. Here you're the one thanking: Terima kasih, Dok.")
                ]
            ),
            SceneNode(
                id: "k5",
                them: Utterance("Banyak minum air putih dan istirahat, ya. Semoga cepat sembuh.", casual: "Istirahat, ya. Cepat sembuh!",
                                gloss: "Drink plenty of water and rest. Get well soon.",
                                chips: "Banyak/D minum/V air_putih/O dan/L istirahat/V"),
                replies: [
                    .natural("Terima kasih, Dok.", "Thank you, doctor.",
                             accept: ["terima kasih dok", "terima kasih", "makasih dok"],
                             next: "end", chips: "Terima_kasih/X Dok/X"),
                    .natural("Amin. Makasih banyak, Dok.", "I hope so. Thanks so much.",
                             accept: ["amin makasih banyak", "makasih banyak dok", "amin makasih"],
                             next: "end", chips: "Amin/X Makasih/X banyak/D Dok/X"),
                    .missed("Selamat makan, Dok.", "Enjoy your meal.",
                            reaction: Utterance("Hehe, belum makan. Sama-sama, ya.", gloss: "Heh, I'm not eating yet. You're welcome."),
                            coach: "selamat makan is for someone about to eat. Thank her: Terima kasih, Dok.")
                ]
            ),
            SceneNode(
                id: "end",
                them: Utterance("Sama-sama. Kalau tiga hari belum sembuh, datang lagi, ya.", gloss: "You're welcome. If you're not better in three days, come back.",
                                chips: "Kalau/L belum/T sembuh/D datang/V lagi/X"),
                variants: [.busy: Utterance("Sama-sama. Cepat sembuh!", gloss: "You're welcome. Get well soon!")]
            )
        ],
        listening: [
            ListeningCheck(question: "How often should you take the medicine?",
                           options: ["Three times a day", "Once a day", "Every three days"], answer: "Three times a day"),
            ListeningCheck(question: "Before or after food?",
                           options: ["After meals", "Before meals", "Instead of a meal"], answer: "After meals"),
            ListeningCheck(question: "What should you do if you're not better?",
                           options: ["Come back after three days", "Stop the medicine", "Go to Jakarta"],
                           answer: "Come back after three days")
        ]
    )
}
