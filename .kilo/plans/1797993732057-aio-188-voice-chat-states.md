# AIO-188 Implementation Plan: Improve Web Voice Chat Interaction

**Ticket:** AIO-188 — "Improve web voice chat interaction" (Voice chat states are clear for listening, processing, speaking, and errors.)
**Mode:** READ-ONLY PLAN (no source changes made in this phase)
**Branch:** `aio-188-improve-web-voice-chat-interaction` (aligned with `origin/main`, 0 behind / 0 ahead; `git status` clean)

---

## 1. Step 0 — Git checks (complete, read-only)

| Check | Result |
|-------|--------|
| Current branch | `aio-188-improve-web-voice-chat-interaction` (correct Jira-created branch) ✓ |
| `git rev-list --left-right --count origin/main...HEAD` | `0 0` (aligned, not behind) ✓ |
| `git status --short` | Clean (no pre-existing changes) ✓ |

---

## 2. Files located (voice-chat related)

| File | Role | Voice content |
|------|------|---------------|
| `dashboard.html` (root, 4080 lines) | Primary web page | mic button (L1167-1169), `aiStartVoice()` (L4043-4076), `aiSendMessage()` (L3802-3910) |
| `public/dashboard.html` | Exact mirror of root | Identical voice code at same line numbers ✓ |
| `css/style.css` | Global styles | No voice styles (all inline/Tailwind utility classes) |
| `transactions.html` / `public/transactions.html` | `getUserMedia` usage | Receipt CAMERA only (`audio: false`) — NOT voice chat, out of scope |
| `lib/screens/receipt_scanner_screen.dart` (Flutter) | Receipt scanner UI | `ReceiptScanState.idle` etc. — receipt feature only, NO voice chat |

**Mirror decision:** `public/dashboard.html` is a byte-for-byte mirror of `dashboard.html` for the voice sections. Both must receive identical edits. No separate `public/css` or `public/js` voice files exist.

**Flutter:** No Flutter voice chat exists. The only Dart `Idle/Listening/...` matches belong to the receipt scanner (`ReceiptScanState`), a different feature. No state-naming parity conflict; **no Flutter changes planned.**

---

## 3. Current implementation audit (dashboard.html:4043 `aiStartVoice()`)

Existing code uses the Web Speech API (`SpeechRecognition`) with `interimResults = false`, `lang = 'en-MY'`. It only toggles the mic button icon (red pulse on start, reset on result/error/end).

| Ticket state | Current coverage | Gap |
|--------------|------------------|-----|
| `Idle` | Mic button + `placeholder="Speak or type..."` | No explicit "Tap to speak" prompt; no `aria-label` on mic button |
| `Listening` | Red pulse mic icon only | No `Listening...` label; `interimResults=false` (no interim transcript); no `Stop`/`Cancel` control |
| `Processing` | None voice-scoped (generic typing indicator in `aiSendMessage`) | No loading/thinking indicator for voice; no duplicate-click prevention |
| `Speaking` | **None** — no `speechSynthesis`/TTS anywhere | No playback indicator, no `Speaking...` label, no `Stop`/`Interrupt` (barge-in) |
| `Error` | `onerror` just resets mic icon | No readable reason, no distinct error visual, no `Retry`/`Back to Idle` |
| Lifecycle/race safety | None | No mic/TTS stop on cancel/tab-hide/unload; no stale-async-callback guard |
| Accessibility | None | No `aria-live="polite"` status, no `aria-label`, focus states rely on Tailwind defaults only |

Error types not handled: `NotAllowedError` (mic permission), no device, silence/no-speech timeout, network/API/STT errors.

---

## 4. Target files to edit

1. `C:\Users\ching\Documents\GitHub\AIO\dashboard.html`
2. `C:\Users\ching\Documents\GitHub\AIO\public/dashboard.html` (identical mirror)

No CSS/JS/Flutter files. All changes are inline HTML + `<script>` within the two HTML files.

---

## 5. Minimal state machine & UI changes (AIO-188 only)

Add a single voice state machine scoped to the mic input area (root input `#aiChatInput`, mic button, status label). States: `idle`, `listening`, `processing`, `speaking`, `error`.

### Per-file changes (applied identically to `dashboard.html` and `public/dashboard.html`)

**HTML (mic button + status area, near L1159-1174):**
- Add `id="aiMicBtn"` and `aria-label="Tap to speak"` to the mic button; keep `onclick="aiStartVoice()"`.
- Add a visually-hidden/polite status region: `<span id="aiVoiceStatus" aria-live="polite" class="...sr-only...">Tap to speak</span>`.
- Add a `Listening...` / `Speaking...` / `Error:` label element (visually shown in relevant states), e.g. `<span id="aiVoiceLabel">`.
- Add `Stop & Send` / `Cancel` button (shown in `listening`), hidden by default.
- Add `Stop / Interrupt` (barge-in) button (shown in `speaking`), hidden by default.
- Add `Retry` / `Back to Idle` buttons (shown in `error`), hidden by default.
- Add interim transcript preview element (shown in `listening` when `interimResults=true`).

**JS — replace `aiStartVoice()` (L4043-4076) with a state machine:**
- `let voiceState = 'idle'; let recognition = null; let utterance = null; let voiceSessionId = 0;`
- Helper `setVoiceState(state, reason)` that updates button icon/color, status label (`aria-live="polite"`), shows/hides per-state controls, and disables mic during `processing`/`speaking` (duplicate-click prevention).
- `Idle`: static mic, `Tap to speak` prompt, all controls hidden.
- `Listening`: `recognition.interimResults = true`; pulse mic + `Listening...` label; show `Stop & Send` / `Cancel`; interim transcript preview updates `#aiChatInput` as it arrives.
- `Processing`: after final transcript, set state `processing`, show thinking indicator, disable mic button, call existing `aiSendMessage()` flow.
- `Speaking`: use `speechSynthesis` to speak the AI response; `Speaking...` label + active playback indicator; show `Stop / Interrupt` (calls `utterance.cancel()` / `window.speechSynthesis.cancel()` = barge-in).
- `Error`: distinct error visual + readable reason (map `event.error`: `not-allowed` → mic permission denied; `no-speech` → silence timeout; `audio-capture`/`not-found` → no device; `network`/`api`/`service` → network/STT/TTS error); show `Retry` (restarts from idle) and `Back to Idle`.
- Lifecycle: `recognition.stop()` + `speechSynthesis.cancel()` on Cancel, on `visibilitychange` (tab hide), and on `beforeunload`/`pagehide`.
- Race safety: increment `voiceSessionId` on each start; all async callbacks check `sessionId === current` before acting; guard `recognition.start()` against already-started state.

### Edits to `aiSendMessage()` / typing flow (voice-scoped only)
- When triggered from voice, the existing typing indicator (`ai-typing-indicator`) serves as the `processing` visual; ensure the voice state machine transitions `listening → processing → speaking` and clears the mic pulse. No change to the non-voice send path.

---

## 6. Verification steps

### Syntax check
The JS is inline in HTML (not a standalone `.js`), so `node --check` does not apply directly. Optionally extract the inline `<script>` block to a temp `.js` file and run `node --check <file>` to catch syntax errors.

### DevTools Console checks
1. Open `dashboard.html` (and `public/dashboard.html`) in Chrome/Edge.
2. Console: `voiceState` should be `'idle'` initially; mic button has `aria-label="Tap to speak"`.
3. Click mic → state `listening`: label `Listening...`, pulse active, `Stop & Send`/`Cancel` visible, speaking a few words updates `#aiChatInput` interim preview.
4. Click `Stop & Send` → state `processing`: thinking indicator, mic disabled.
5. AI response arrives → state `speaking`: `Speaking...` label, audio plays, `Stop / Interrupt` visible; clicking it stops speech (barge-in).
6. Deny mic permission / revoke → state `error`: readable reason ("Microphone permission denied"), `Retry`/`Back to Idle` visible.
7. Tab-hide/unload during `listening`/`speaking` → mic/TTS stopped, no console errors, no stale callbacks.

### Manual state transition checklist
- `Idle → Listening`: mic click, pulse + label appear.
- `Listening → Idle`: `Cancel` click.
- `Listening → Processing`: `Stop & Send` click or auto-end.
- `Processing → Speaking`: AI response ready, TTS starts.
- `Speaking → Idle`: `Stop / Interrupt` click or utterance end.
- `Any → Error`: mic denied, silence timeout, network failure → error visual + reason + recovery buttons.
- `Error → Idle`: `Back to Idle` click; `Error → Listening`: `Retry` click.

### Cross-file parity
After editing, confirm `dashboard.html` and `public/dashboard.html` voice sections are identical (diff the `aiStartVoice` block and mic button markup).

---

## 7. Open questions / out of scope

- Flutter voice chat does not exist; no Flutter changes (out of scope). If Flutter voice is added later, reuse state names `Idle`/`Listening`/`Processing`/`Speaking`/`Error` for parity.
- TTS voice selection/language defaults to browser default; `en-MY` used for STT recognition only.
- No backend/API changes; `aiSendMessage()` existing parse flow is reused unchanged.
