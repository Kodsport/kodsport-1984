# Lock down live screen sharing

## Confirmed in the code
- Contestants send screen images on `live-screenshots-<room name>` (`useScreenCapture.tsx`), and the admin dashboard listens on the same name (`AdminDashboard.tsx`). Both are **public** channels. Anyone holding the public key can listen in or send fake images.
- `admin-alerts` (`useAdminNotifications.tsx`, `discord-alert` function) is also public. Outsiders can read alerts or send fake ones.

## Fix
1. **Make every live channel private.** Add `private: true` to the channel config in `useScreenCapture.tsx`, `AdminDashboard.tsx` and `useAdminNotifications.tsx`. Also add it to the server send in `discord-alert`. Anonymous visitors can no longer join.
2. **Add access rules on live messages** (a migration with policies on `realtime.messages`):
   - Reading `live-screenshots-*` and `admin-alerts`: admins only, checked with `has_role(auth.uid(),'admin')` for signed-in users.
   - Sending on `live-screenshots-<room>`: only a signed-in user with an `online` competitor row in that room. Admins can also send.
   - Sending on `admin-alerts`: no rule for users. Only the server function, which uses the service key, can send.
   - Contestants never get read access. This follows the rule that competitors must not see any screen captures.
3. **Check whether the screen image is real.** The admin dashboard ignores an image unless its `competitorId` and `userId` match a known competitor in that room.
4. **Clean up the test accounts.** Remove the `sectest-*` accounts and `user-test-1796743400@example.com`, along with their competitor rows. Check the exact emails with a query first.

## Verification
- An anonymous listener script, like the tester's, gets refused on `live-screenshots-Chalmers` and `admin-alerts`.
- A signed-in non-admin can't receive images and can't send to a room they aren't competing in.
- Admin live view and alerts still work. If a contestant can't join a private channel without read access, switch contestants to a per-competitor channel (`live-screenshots-<competitorId>`). The admin dashboard would then listen on each online competitor's channel, and contestants would still have no read access to others.

## Not changing (decisions for you)
- The room list stays readable to signed-in users, because the room picker needs it. Room names are no longer secret-sensitive once channels are protected.
- Open signup and email verification stay off, as you chose earlier. With the fixes above, a new account can't see anything.

## Optional ideas
- Stop sending full images over live channels. Send only a small "new frame" signal and let admins fetch frames through protected storage.
