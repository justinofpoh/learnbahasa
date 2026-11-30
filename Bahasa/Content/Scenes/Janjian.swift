import Foundation

// Place: WA (a WhatsApp chat with Putu). Indonesian still needs the native-speaker check (spec §12.1).

extension SceneLibrary {
    /// Putu from the café, now a friend on WhatsApp. Same face and voice as in `temanNgopi`.
    static let putuChat = Character(
        id: "putu",
        name: "Putu",
        role: "your friend, on WhatsApp",
        register: .casual,
        addressAs: ["Putu"],
        moods: [.chatty, .tired],
        defaultMood: .chatty,
        confused: [
            Utterance("Hah? Gimana?", gloss: "Huh? How's that?"),
            Utterance("Wkwk, maksudnya?", gloss: "Haha, meaning?"),
            Utterance("Sori, typo ya?", gloss: "Sorry, typo?")
        ]
    )

    static let waJanjian = RehearsalScene(
        id: "id.wa.janjian",
        language: "id",
        place: "WA",
        title: "Janjian lewat WA",
        titleEn: "Making plans by text",
        setting: "Your phone buzzes. It's Putu, the designer you met at the café.",
        level: .connect,
        accent: .indigo,
        symbol: "ellipsis.message.fill",
        character: putuChat,
        goalSummary: "Confirm the beach plan, agree a time, and warn Putu you'll be a little late.",
        goals: [
            GoalFlag(id: "plan", label: "Say it's still on"),
            GoalFlag(id: "time", label: "Agree a time"),
            GoalFlag(id: "pickup", label: "Sort out the ride", optional: true),
            GoalFlag(id: "late", label: "Say you'll be late")
        ],
        warmUps: [
            WarmUp(title: "Texting · otw, gpp, siap", lessonID: "15.2"),
            WarmUp(title: "Making plans · jadi, batal", lessonID: "15.3")
        ],
        culture: [
            "Plans in Bali bend around rain and traffic, so people check \"Jadi gak?\" on the day. Saying you're running late is normal and polite.",
            "Voice notes and stickers are everywhere. A 🙏 after thanks is the standard sign-off."
        ],
        slots: [.name],
        entry: "w1",
        nodes: [
            SceneNode(
                id: "w1",
                them: Utterance("Eh {name}, besok jadi ke pantai?", casual: "Besok jadi gak?",
                                gloss: "Hey, still on for the beach tomorrow?", chips: "besok/T jadi/X ke/V pantai/O"),
                variants: [.tired: Utterance("Besok jadi gak?", gloss: "Still on for tomorrow?")],
                replies: [
                    .natural("Jadi, dong!", "Of course it's on!",
                             accept: ["jadi dong", "jadi", "jadi dong putu"],
                             sets: ["plan"], next: "w2", chips: "Jadi/X dong/X"),
                    .natural("Jadi. Jam berapa?", "Yes. What time?",
                             accept: ["jadi jam berapa", "jam berapa", "jadi jam berapa nih"],
                             sets: ["plan"], next: "w2", chips: "Jadi/X Jam/T berapa/Q"),
                    .missed("Batal, dong!", "It's off, of course!",
                            reaction: Utterance("Lho, batal? Kenapa?", gloss: "What, it's off? Why?"),
                            coach: "batal = cancelled. To say yes, it's on: Jadi, dong!"),
                    .missed("Kemarin, ya.", "Yesterday, right.",
                            reaction: Utterance("Hah? Besok, wkwk. Jadi gak?", gloss: "Huh? Tomorrow, haha. Still on?"),
                            coach: "He's asking about besok (tomorrow). Answer jadi (it's on).")
                ]
            ),
            SceneNode(
                id: "w2",
                them: Utterance("Ketemu jam empat di pantai, gimana?", casual: "Jam empat, oke?",
                                gloss: "Meet at four at the beach, how's that?", chips: "Ketemu/V jam_empat/T di/L pantai/O gimana/Q"),
                focus: "time",
                replies: [
                    .natural("Oke, sip!", "OK, great!", accept: ["oke sip", "sip", "oke"],
                             sets: ["time"], next: "w3", chips: "Oke/X sip/X"),
                    .natural("Jam lima bisa?", "Could we do five?",
                             accept: ["jam lima bisa", "jam lima", "bisa jam lima"],
                             sets: ["time"], next: "w2b", chips: "Jam_lima/T bisa/H"),
                    .missed("Jam empat di mana?", "Four o'clock where?",
                            reaction: Utterance("Di pantai, wkwk. Oke gak?", gloss: "At the beach, haha. OK?"),
                            coach: "He already said di pantai. Just agree: Oke, sip! Or suggest a time: Jam lima bisa?"),
                    .missed("Jam empat kemarin, ya.", "Four o'clock yesterday.",
                            reaction: Utterance("Kemarin? Besok, dong!", gloss: "Yesterday? Tomorrow!"),
                            coach: "kemarin = yesterday. Keep it simple: Oke, sip!")
                ]
            ),
            SceneNode(
                id: "w2b",
                them: Utterance("Boleh. Jam lima, ya.", gloss: "Sure. Five it is.", chips: "Boleh/H Jam_lima/T ya/X"),
                replies: [
                    .natural("Sip, makasih!", "Great, thanks!", accept: ["sip makasih", "makasih", "sip"],
                             next: "w3", chips: "Sip/X makasih/X"),
                    .natural("Oke, deal!", "OK, deal!", accept: ["oke deal", "deal"],
                             next: "w3", chips: "Oke/X deal/X"),
                    .missed("Jam empat, ya.", "Four, then.",
                            reaction: Utterance("Lho, tadi katanya jam lima?", gloss: "Huh, didn't you just say five?"),
                            coach: "You asked for five and he said yes. Seal it: Sip, makasih!")
                ]
            ),
            SceneNode(
                id: "w3",
                them: Utterance("Mau aku jemput?", casual: "Aku jemput, ya?",
                                gloss: "Want me to pick you up?", chips: "Mau/H aku/S jemput/V"),
                replies: [
                    .natural("Boleh, makasih! Jemput di kos, ya.", "Yes please, thanks! Pick me up at my place.",
                             accept: ["boleh makasih", "jemput di kos", "boleh jemput di kos"],
                             sets: ["pickup"], next: "w4", chips: "Boleh/H makasih/X Jemput/V di/L kos/O ya/X"),
                    .natural("Gak usah, aku naik motor sendiri.", "No need, I'll ride my own bike.",
                             accept: ["gak usah aku naik motor sendiri", "gak usah", "naik motor sendiri"],
                             sets: ["pickup"], next: "w4", chips: "Gak/N usah/X aku/S naik/V motor/O sendiri/X"),
                    .missed("Aku jemput kamu.", "I'll pick you up.",
                            reaction: Utterance("Wkwk, aku yang tanya. Mau dijemput gak?", gloss: "Haha, I'm the one asking. Want a lift?"),
                            coach: "He's offering to pick YOU up. Answer: Boleh, makasih! or Gak usah."),
                    .missed("Jemput apa?", "Pick up what?",
                            reaction: Utterance("Kamu, wkwk. Mau aku jemput?", gloss: "You, haha. Want me to pick you up?"),
                            coach: "jemput = pick someone up. Boleh (yes please) or Gak usah (no need).")
                ]
            ),
            SceneNode(
                id: "w4",
                narration: "Next day, ten to five. The road out of town isn't moving.",
                them: Utterance("Udah otw?", casual: "Otw belum?",
                                gloss: "On your way yet?", chips: "Udah/T otw/X"),
                variants: [.tired: Utterance("Otw?", gloss: "On your way?")],
                replies: [
                    .natural("Udah, tapi macet. Telat dikit, ya.", "Yes, but traffic's bad. I'll be a bit late.",
                             accept: ["udah tapi macet telat dikit ya", "telat dikit ya", "udah tapi macet"],
                             sets: ["late"], next: "w5", chips: "Udah/T tapi/L macet/D Telat/D dikit/X ya/X"),
                    .natural("Otw! Telat sepuluh menit, ya.", "On my way! Ten minutes late.",
                             accept: ["otw telat sepuluh menit", "telat sepuluh menit", "telat sepuluh menit ya"],
                             sets: ["late"], next: "w5", chips: "Otw/X Telat/D sepuluh/X menit/T ya/X"),
                    .missed("Gpp, wkwk.", "No worries, haha.",
                            reaction: Utterance("Hah? Jadi udah jalan belum?", gloss: "Huh? So have you left or not?"),
                            coach: "He asked if you're on your way. Say yes, and that you'll be late: Udah, tapi macet. Telat dikit, ya."),
                    .off("Batal aja, ya.", "Let's just cancel.",
                         reaction: Utterance("Yah… beneran batal?", gloss: "Aww… really cancelling?"),
                         coach: "Traffic happens. Keep the plan and warn him: Telat dikit, ya.")
                ]
            ),
            SceneNode(
                id: "w5",
                them: Utterance("Gpp, santai aja. Hati-hati di jalan!", gloss: "No worries, take your time. Ride safe!",
                                chips: "Gpp/X santai/D aja/X Hati-hati/D di/L jalan/O"),
                replies: [
                    .natural("Siap, makasih!", "Will do, thanks!", accept: ["siap makasih", "siap", "makasih"],
                             next: "end", chips: "Siap/X makasih/X"),
                    .natural("Oke, sampai nanti!", "OK, see you soon!", accept: ["oke sampai nanti", "sampai nanti"],
                             next: "end", chips: "Oke/X sampai/T nanti/T"),
                    .missed("Sama-sama!", "You're welcome!",
                            reaction: Utterance("Wkwk, sama-sama apa?", gloss: "Haha, welcome for what?"),
                            coach: "sama-sama answers thanks. He's wishing you a safe ride, so thank him: Siap, makasih!")
                ]
            ),
            SceneNode(
                id: "end",
                them: Utterance("Sip, aku tunggu di depan, ya. Wkwk.", gloss: "Great, I'll wait out front. Haha.",
                                chips: "aku/S tunggu/V di/L depan/O"),
                variants: [.tired: Utterance("Sip. Tunggu di depan.", gloss: "Great. Waiting out front.")]
            )
        ],
        listening: [
            ListeningCheck(question: "Where are you meeting?",
                           options: ["At the beach", "At the café", "At Putu's house"], answer: "At the beach"),
            ListeningCheck(question: "What did Putu offer?",
                           options: ["To pick you up", "To buy lunch", "To cancel"], answer: "To pick you up"),
            ListeningCheck(question: "How did Putu take the news you'd be late?",
                           options: ["Relaxed: no worries", "Annoyed", "He cancelled"], answer: "Relaxed: no worries")
        ]
    )
}
