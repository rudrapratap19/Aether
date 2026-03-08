# Aether

A production-style calm session app built with Flutter.

## Demo Video

Watch the demo here:
 [demo video](https://drive.google.com/file/d/1EllHAk4MgTbX6qmKqaDTMLJExwQrG98s/view?usp=sharing)

## Experience Flow

Ambience Library → Ambience Details → Session Player → Reflection Journal → Journal History

## Tech Stack

- Flutter
- flutter_riverpod (state management)
- just_audio (audio playback)
- hive + hive_flutter (local persistence)
- path_provider

## How to Run

1. Make sure Flutter is installed and configured.
2. From the project root, install packages:

```bash
flutter pub get
```

3. Run the app:

```bash
flutter run
```

## Required Assets

Ambience data is loaded from `assets/data/ambiences.json`.

Media files expected by the app:

- `assets/images/forest.jpg`
- `assets/images/ocean.jpg`
- `assets/images/night.jpg`
- `assets/images/sunrise.jpg`
- `assets/audio/forest.mp3`
- `assets/audio/ocean.mp3`
- `assets/audio/night.mp3`
- `assets/audio/sunrise.mp3`

Current configured session durations:

- Forest Focus: 228s (3:48)
- Ocean Calm: 618s (10:18)
- Night Sleep: 609s (10:09)
- Sunrise Reset: 300s (5:00)

## Project Architecture

```text
lib/
  data/
    models/
    repositories/
  features/
    ambience/
    player/
    journal/
  shared/
    widgets/
    theme/
  services/
  main.dart
```

### Layer Responsibilities

- `data/models`: app entities (`AmbienceModel`, `JournalEntry`)
- `data/repositories`: reading/writing local data sources
- `features/*/controllers`: Riverpod business logic and state orchestration
- `features/*/screens` + `widgets`: UI composition
- `services/audio_service.dart`: just_audio wrapper and loop setup
- `services/storage_service.dart`: Hive initialization and box setup
- `shared/`: reusable UI primitives and app theme

## State Management (Riverpod)

- `AmbienceController`
  - Loads ambience JSON
  - Handles search query and tag filtering (`Focus`, `Calm`, `Sleep`, `Reset`)
- `SessionController`
  - Manages active ambience, timer, elapsed time, play/pause state
  - Ends session when timer reaches JSON duration even with looping audio
  - Persists active session state for mini player restore
  - Handles app lifecycle pause/resume with `WidgetsBindingObserver`
  - Surfaces playback errors when audio files are missing/unavailable
- `JournalController`
  - Saves reflection entries
  - Exposes ordered journal history list

## Data Flow

1. `AmbienceRepository` reads `assets/data/ambiences.json`.
2. `AmbienceController` filters and exposes ambience list to Home.
3. Start Session calls `SessionController.startSession(...)`.
4. `AudioService` loads local audio asset and loops it continuously.
5. Session timer runs independently and ends at configured duration.
6. On completion/end, app navigates to Reflection screen.
7. Save writes journal entry to Hive via `JournalRepository`.
8. History and detail screens read/display persisted entries.

## Implemented UX Features

### Home Screen

- Search bar (client-side)
- Tag filter chips
- Responsive scrollable grid/list
- Empty state: “No ambiences found” + “Clear Filters”
- Tap card opens details

### Ambience Details

- Hero image
- Title, tag, duration, description
- Sensory recipe chips
- “Start Session” CTA

### Session Player

- Play/Pause
- Seek bar
- Elapsed and total duration
- End Session button with confirmation dialog (`Cancel` / `End`)
- Calm pulse animation background
- Session completion navigation to Reflection

### Mini Player

- Appears on Home and Details when session is active
- Displays ambience title + play/pause + thin progress indicator
- Tap returns to Session Player

### Reflection + Journal

- Prompt: “What is gently present with you right now?”
- Multiline input
- Mood selector: Calm, Grounded, Energized, Sleepy
- Save to local Hive storage
- Journal history list with:
  - date/time
  - ambience title
  - mood
  - first-line preview
- Detail screen for full reflection
- Empty state: “No reflections yet. Start a session to begin.”

## Persistence

Hive stores:

- Journal entries
- Last active session state (mini-player restore)

## Stability and Error Handling

- Missing image assets show a graceful fallback visual.
- Missing audio assets are handled safely with user-facing feedback.
- Session timer and playback state stay resilient across app lifecycle changes.

## Quality Notes

- Feature-based modular structure
- No giant `main.dart`
- Reusable shared widgets
- Clear separation of UI and logic
- Analyzer/tests verified during implementation

## Future Improvements

- Add richer controller and repository unit tests
- Add analytics events (`session_start`, `session_end`, `journal_saved`)
- Optional dark mode theme variant
- Background playback controls (platform policy permitting)
