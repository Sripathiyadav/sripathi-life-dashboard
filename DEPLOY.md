# Putting Sri OS online

The live site, https://sripathi-os.netlify.app, still shows the old React
version. Netlify builds it with `npm run build`, which no longer exists here.
Change the hosting before this project is pushed to `main`.

## Switch the live site to Flutter

1. Open the live site and export a backup under Settings, to be safe.
2. In Netlify, stop the automatic builds of the site.
3. Build the app. The finished site is then in `build/web`.

   ```bash
   flutter build web --release
   ```

4. In Netlify, open the same site, go to Deploys and drop the `build/web` folder
   there. Keep the same address: the browser then still has your progress.

Repeat steps 3 and 4 after each change.

## Set up sync, once

1. In the [Firebase console](https://console.firebase.google.com), create a
   project for Sri OS only. Leave Google Analytics off and add no card.
2. **Firestore Database:** create it in `europe-west3` (Frankfurt), in
   production mode. The place can't be changed later.
3. **Firestore Database > Rules:** paste `firestore.rules`, put your Google
   address in place of `OWNER_EMAIL`, and publish. Don't save the address in
   this folder.
4. **Authentication > Sign-in method:** turn on Google.
5. **Authentication > Settings > Authorized domains:** add
   `sripathi-os.netlify.app`. `localhost` has to be there too for trying it on
   the Mac.
6. **Project settings > Your apps:** add a web app, and copy its values into
   `lib/data/sync/firebase_config.dart`.

## On the phone

- **Android:** open the site in Chrome, then menu, Add to Home screen.
- **iPhone:** open the site in Safari, then Share, Add to Home Screen.
