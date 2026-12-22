# Claude Hands Free: project write-up

**Archived, December 2026.** A macOS app for running several Claude Code sessions by voice. Built October to November 2026.

![Three views of the panel: answering a question, the send countdown, and the waiting list](shots/0-overview.png)

## The problem it solved

Working with Claude Code often means several sessions running at once. Each one stops now and then to ask a question, request permission or report back, and each time you had to go back to the keyboard, find the right window and type.

When this project started, Claude Code's built-in voice feature was dictation: it typed your words into the prompt, but it did not talk back. Claude Hands Free filled that gap. You could hear a reply, answer it out loud, say "next session" and carry on.

## What it did

- **Talk and listen.** It read replies aloud and sent your speech to the chosen session. Speech recognition ran on the Mac.
- **Switch by voice.** "Next session" or "switch to the website session" moved between conversations. If a name was unclear, it stayed where it was.
- **Answer safely.** Each answer was tied to the exact question on screen. A command needed the words "approve action"; an ordinary "yes" never approved one.
- **Check before sending.** A short countdown showed what it had heard, with time to add more or cancel.
- **Keep a waiting list.** Anything that needed an answer got a number, so you could say "reply to number two".

It was a Claude Code mod (TypeScript) plus a native menu-bar app (Swift and SwiftUI), joined by a small Python bridge. It added no server and no extra account. It grew from the MIT-licensed read-aloud mod.

| Answer a question | Approve a command | Waiting list |
| --- | --- | --- |
| ![Answering a question by voice](shots/1-answer-by-voice.png) | ![Approving one command by voice](shots/2-approve-by-voice.png) | ![Numbered list of threads waiting for an answer](shots/4-waiting-list.png) |

## Why it is now redundant

On 15 December 2026 Anthropic released [voice conversations in Claude Code](https://claude.com/changelog/voice-conversations-in-claude-code), in beta on the Pro, Max, Ultra and Team plans. You select **Talk to Claude** in a session on desktop or web, speak, and [Claude answers out loud and passes your requests to the session](https://code.claude.com/docs/en/desktop#talk-to-claude-in-a-voice-call). It works in both local and cloud sessions.

That covers the main reason this project existed, without a separate app to install and maintain. The two are not identical. At launch, Anthropic's version asks you to answer permission prompts on screen, where this project let you do it by voice. That difference is not enough to justify keeping a separate tool going.

## Where it stopped

It was a working prototype, not a finished product. The offline demo recognised speech and held a scripted conversation. Reading replies aloud worked, and a typed test reply reached a real project thread. These parts were unfinished or unproven:

- An interrupt word ("wait") to pause a long reply and resume it was planned but not built.
- Replying to a project thread entirely by voice was built but never confirmed with a live microphone.
- Use with music playing, and interrupting over speakers, were not tested properly. Occasional gurgling in playback was never explained.
- It was only run on one Apple Silicon Mac, and there was no signed installer.

## About the pictures

They are the app's real interface, drawn from its source with invented sessions and messages. The backdrop was added. `sh docs/portfolio/shots.sh` redraws them.
