# IntuitionPad

IntuitionPad is a native iPadOS MVP for solving university physics equations with Apple Pencil while a voice tutor guides the learner and writes ghosted hints on a separate teacher layer.

## What is included

- SwiftUI iPad app scaffold generated with XcodeGen.
- PencilKit solving canvas with separate student and tutor layers.
- Local-first notebook/session model with append-only stroke events.
- OpenAI Realtime tutor client abstraction with demo fallback.
- Supabase schema and Edge Functions for realtime sessions, work analysis, and tutor event persistence.
- Unit tests for stroke serialization, tutor state transitions, prompt policy, and tutor overlay isolation.

## Setup

1. Generate the Xcode project:

   ```sh
   xcodegen generate
   ```

2. Open `IntuitionPad.xcodeproj` in Xcode and run the `IntuitionPad` scheme on an iPad simulator or device.

3. For live AI/backend behavior, configure these values in the app target Info.plist or build settings:

   - `SUPABASE_URL`
   - `SUPABASE_ANON_KEY`

4. Deploy Supabase resources:

   ```sh
   supabase db push
   supabase functions deploy realtime-session
   supabase functions deploy analyze-work
   supabase functions deploy tutor-event
   ```

5. Set Supabase Edge Function secrets:

   ```sh
   supabase secrets set OPENAI_API_KEY=...
   supabase secrets set OPENAI_REALTIME_MODEL=gpt-realtime-2
   supabase secrets set OPENAI_ANALYSIS_MODEL=gpt-5.2
   ```

Without Supabase configuration, the app runs in demo mode and returns a deterministic physics hint.
