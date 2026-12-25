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

## On the phone

- **Android:** open the site in Chrome, then menu, Add to Home screen.
- **iPhone:** open the site in Safari, then Share, Add to Home Screen.
