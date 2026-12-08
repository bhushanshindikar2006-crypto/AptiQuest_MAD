# AptiQuest — Upgraded Project 🚀

## What Was Added

### 🎮 Central Game Controller (`lib/controllers/game_controller.dart`)
- Single source of truth for ALL game state
- Manages: current question, score, timer, combo, power-ups
- Supports 4 game modes: Practice, Timed, Challenge, Survival

### 🗺️ New Game Flow
1. **Practice Tab** → Choose Topic
2. **ModeSelectScreen** → Choose Mode (Practice/Timed/Challenge/Survival)
3. **GameConfigScreen** → Choose Difficulty + Question Count + see Power-ups
4. **QuizScreen** (new) → Fully animated, powered by GameController
5. **ResultScreen** (new) → Score, performance insight, question review

### ⚡ Power-ups (per game, 2 each)
- **Skip** (⏭) — Skip a question without penalty
- **50/50** — Eliminate 2 wrong options
- **+10s** (⏱+) — Add 10 seconds to timer

### 🔥 Combo System
- 2+ consecutive correct answers = combo multiplier
- Multiplier increases by 0.1× per streak
- Speed bonus: answer faster = bonus XP

### ⚔️ Game Modes
| Mode | Timer | Penalty | Special |
|------|-------|---------|---------|
| Practice | ❌ | ❌ | Unlimited time |
| Timed | ✅ | ❌ | Speed bonus |
| Challenge | ✅ Stricter | ✅ -½ pts | Combo matters |
| Survival | ✅ | 💀 Game over | How far can you go? |

### 📊 New Screens
- `screens/quiz_screen.dart` — New reusable quiz engine
- `screens/result_screen.dart` — Rich results with insights
- `screens/game_mode/mode_select_screen.dart` — Mode picker
- `screens/game_config_screen.dart` — Game setup
- `screens/leaderboard_screen.dart` — Global/Weekly/Monthly
- `screens/stats_screen.dart` — Personal analytics + topic breakdown

### 🔧 Setup Steps
1. Run `flutter pub get`
2. Make sure `google-services.json` is in `android/app/`
3. Run `flutter run`

### 📁 Project Structure
```
lib/
├── controllers/
│   └── game_controller.dart    ← NEW: Central game brain
├── screens/                    ← NEW: All game screens
│   ├── quiz_screen.dart
│   ├── result_screen.dart
│   ├── game_config_screen.dart
│   ├── leaderboard_screen.dart
│   ├── stats_screen.dart
│   └── game_mode/
│       └── mode_select_screen.dart
├── models/
│   ├── question_model.dart
│   ├── test_model.dart         ← UPDATED: added gameMode, maxCombo
│   └── user_model.dart
├── views/                      ← UPDATED existing screens
│   ├── practice_screen.dart    ← UPDATED: uses new flow
│   ├── dashboard_screen.dart   ← UPDATED: leaderboard link
│   └── profile_screen.dart     ← UPDATED: stats + leaderboard buttons
└── ...
```
