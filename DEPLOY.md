# Putting Sri OS online

The live site is https://sripathi-os.netlify.app. Netlify builds it from `main`
with `tool/netlify_build.sh` after every push. If a build fails, the version
before it stays online.

- **Go back to an older version:** in Netlify, open Deploys, choose it, and
  press "Publish deploy".
- **New Flutter version:** change it in `tool/netlify_build.sh` too.
- **Progress in the browser** belongs to the address. What you entered on
  `localhost` only reaches the live site through sync.

## Sync

The Firebase project is "Life-OS" (`life-os-d30c0`), on the free plan and with
its database in Frankfurt. Signing in only works at the addresses listed in the
[Firebase console](https://console.firebase.google.com) under
**Authentication > Settings > Authorized domains**.

To set it up again in another project:

1. Create a project for Sri OS only, and add no card.
2. **Firestore Database:** create it in `europe-west3` (Frankfurt), in
   production mode. The place can't be changed later.
3. **Firestore Database > Rules:** paste `firestore.rules`, put your Google
   address in place of `OWNER_EMAIL`, and publish. Don't save the address in
   this folder.
4. **Authentication > Sign-in method:** turn on Google.
5. **Authentication > Settings > Authorized domains:** add the address of the
   site. `localhost` has to be there too for trying it on the Mac.
6. **Project settings > Your apps:** add a web app, and copy its values into
   `lib/firebase_options.dart`.

## On the phone

- **Android:** open the site in Chrome, then menu, Add to Home screen.
- **iPhone:** open the site in Safari, then Share, Add to Home Screen. Sign in
  after opening it from there, because the icon doesn't share its data with
  Safari.
