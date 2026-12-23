# Boundaries and states

## Browser and server

- Decide for each piece of code whether it runs in the browser or on the server. Keep as much as the framework allows on the server, and send the browser only the data it shows.
- Never import server-only code (secrets, service-role client, admin helpers) into code that is bundled for the browser.

## Saving

- One user action is one call (an RPC for anything that touches more than one table).
- While saving: disable the action and show that it is working. On success: refresh the affected data and confirm. On failure: keep the user's input and show the error next to what failed.

## States

- Never leave a load or a save silent: every one ends in a visible loaded, empty, error or success state.
