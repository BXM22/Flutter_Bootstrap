import '../models/workout_plan.dart';

/// 🏋️ Main Workout leg day + optional finisher (built-in plan).
const WorkoutPlan kLegDayMainWorkout = WorkoutPlan(
  id: 'leg_day_main_v1',
  listTitle: 'Leg Day — Main Workout',
  description: 'Squat-focused leg session with hinge, machines, and calves; optional goblet finisher.',
  sections: [
    WorkoutPlanSection(
      title: '🏋️ Main Workout',
      exercises: [
        WorkoutPlanExercise(
          leadingSymbol: '1️⃣',
          cardHeading: 'Barbell Squats',
          logName: 'Barbell Squat',
          prescription: '4 sets × 6–8 reps',
          focusLines: [
            'depth',
            'controlled movement',
            'drive through heels',
          ],
          setCount: 4,
          defaultReps: 7,
        ),
        WorkoutPlanExercise(
          leadingSymbol: '2️⃣',
          cardHeading: 'Romanian Deadlifts',
          logName: 'Romanian Deadlift',
          prescription: '4 sets × 8–10 reps',
          focusLines: [
            'stretch hamstrings',
            'keep back straight',
          ],
          setCount: 4,
          defaultReps: 9,
        ),
        WorkoutPlanExercise(
          leadingSymbol: '3️⃣',
          cardHeading: 'Leg Press',
          logName: 'Leg Press',
          prescription: '3 sets × 10–12 reps',
          focusLines: [],
          movementCue: 'Slow on the way down.',
          setCount: 3,
          defaultReps: 11,
        ),
        WorkoutPlanExercise(
          leadingSymbol: '4️⃣',
          cardHeading: 'Walking Lunges',
          logName: 'Walking Lunge',
          prescription: '3 sets × 12 steps each leg',
          focusLines: [],
          optionalHint: 'Dumbbells for extra weight',
          setCount: 3,
          defaultReps: 12,
        ),
        WorkoutPlanExercise(
          leadingSymbol: '5️⃣',
          cardHeading: 'Leg Curls',
          logName: 'Leg Curl',
          prescription: '3 sets × 12–15 reps',
          focusLines: [],
          setCount: 3,
          defaultReps: 13,
        ),
        WorkoutPlanExercise(
          leadingSymbol: '6️⃣',
          cardHeading: 'Calf Raises',
          logName: 'Calf Raise',
          prescription: '4 sets × 15–20 reps',
          focusLines: [],
          movementCue: 'Pause at the top.',
          setCount: 4,
          defaultReps: 17,
        ),
      ],
    ),
    WorkoutPlanSection(
      title: '🧊 Finisher (Optional)',
      exercises: [
        WorkoutPlanExercise(
          leadingSymbol: '🔥',
          cardHeading: 'Goblet Squat Burnout',
          logName: 'Goblet Squat',
          prescription: '2 sets to failure',
          focusLines: [],
          setCount: 2,
          defaultReps: 20,
        ),
      ],
    ),
  ],
);
