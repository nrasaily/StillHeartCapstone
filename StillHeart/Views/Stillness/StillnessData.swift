//
//  StillnessData.swift
//  StillHeart
//

import Foundation

struct StillnessExercise: Identifiable {
    let id = UUID()
    let title: String
    let instruction: String
}

let stillnessExercises: [StillnessExercise] = [
    StillnessExercise(
        title: "1. Conscious Breathing",
        instruction: "Focus all your attention on your breath. Slowly inhale, then exhale. If your mind wanders, gently come back to the breath."
    ),
    StillnessExercise(
        title: "2. Watch the Thinker",
        instruction: "Notice each thought as it appears. Do not judge or follow it. Simply observe it and let it pass."
    ),
    StillnessExercise(
        title: "3. Inner Body Awareness",
        instruction: "Place attention inside your body. Feel the aliveness in your hands, chest, legs, and whole body."
    ),
    StillnessExercise(
        title: "4. Presence Pause",
        instruction: "Stop for a moment. Feel your breathing, your posture, and the stillness available right now."
    ),
    StillnessExercise(
        title: "5. Listening to Silence",
        instruction: "Listen to sounds around you, then notice the silence underneath and between the sounds."
    ),
    StillnessExercise(
        title: "6. Accept This Moment",
        instruction: "Ask yourself: Can I allow this moment to be exactly as it is? Breathe and soften."
    ),
    StillnessExercise(
        title: "7. Emotional Awareness",
        instruction: "Notice any emotional discomfort in the body. Do not create a story around it. Just feel it."
    ),
    StillnessExercise(
        title: "8. Nature Stillness",
        instruction: "Observe a tree, sky, flower, or light. Look quietly without naming or analyzing."
    ),
    StillnessExercise(
        title: "9. Mindful Walking",
        instruction: "Walk slowly and feel each step. Let your attention rest in movement and contact with the ground."
    ),
    StillnessExercise(
        title: "10. Space Awareness",
        instruction: "Notice the space around objects, around your body, and in the room. Rest in openness."
    ),
    StillnessExercise(
        title: "11. Present-Moment Sensing",
        instruction: "Become aware of what is here now: breathing, hearing, sitting, temperature, and light."
    ),
    StillnessExercise(
        title: "12. Let Go of Labels",
        instruction: "Look at something familiar without naming it. Experience it directly in silence."
    ),
    StillnessExercise(
        title: "13. Three Conscious Breaths",
        instruction: "Before speaking or reacting, take three slow, aware breaths and feel your body."
    ),
    StillnessExercise(
        title: "14. Gratitude for Being",
        instruction: "Sit quietly and feel gratitude for simple existence. No need to achieve anything right now."
    ),
    StillnessExercise(
        title: "15. Alert Stillness",
        instruction: "Sit upright and relaxed. Stay awake, present, and still without chasing thoughts."
    )
]
