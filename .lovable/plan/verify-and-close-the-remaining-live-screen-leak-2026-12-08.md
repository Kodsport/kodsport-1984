# Verify and close the remaining live-screen leak

## What we know
- The new contestant code no longer joins the room channel. It sends each frame as a **private** message (`httpSend` with `private: true`), and only admins are allowed to read private messages on `live-screenshots-*`.
- An anonymous **private** join is already rejected by the server ("You do not have permissions to read…").
- The tester joined with `private: false`, which the server still allows. Public and private messages are delivered separately, so a public listener should only get frames sent **publicly**, which the old code did.
- Most likely cause: the browser tab doing the recording was still running the old code, loaded before the update. I haven't confirmed this yet.

## Steps
1. **Reproduce cleanly.** Run a script that signs in as a throwaway contestant with a freshly loaded client and sends frames the new way. At the same time, run an anonymous public listener and a signed-in non-admin listener on the same room. Both listeners must receive nothing. If either receives a frame, go to step 3.
2. **Switch off public channels for the whole project** if the backend's live-message settings allow it ("private channels only"). Then any join without permission is refused outright, whatever the client asks for. Re-run the tester's raw `private: false` probe to confirm it is rejected or gets nothing.
3. **Fallback if public delivery still leaks:** stop sending images over live channels. The contestant uploads the latest frame to the protected storage that only admins can read, and the admin dashboard fetches it. The live channel carries no image data.
4. **Remove `userId` from the live message.** The dashboard can match frames by `competitorId` alone, so the message exposes less.
5. **Force old tabs to stop.** When a contestant's capture page loads, it checks a version flag. Any tab still running old code stops sending and asks the contestant to reload. Old tabs can't keep sending public frames during the competition.
6. **Re-test with the tester.** Ask Rasmus to reload the recording tab and re-run his listener. Expected result: nothing received.

## Still open
- Delete the 4 test accounts in the backend's Users list.
