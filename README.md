# PrivacyLens

[Open the live demo](https://aditya9vyas.github.io/PrivacyLens/) · No sign-in required

Redact screenshots before sharing them in bug reports, support tickets or public posts. PrivacyLens runs English OCR in a browser worker. The app never sends image pixels or recognized text to a server.

![Review of a fictional account with four fields covered](docs/review.png)

## Try it

With Flutter, Node.js, npm, Bash and Chrome installed, run from the repository root:

```sh
npm ci
bash prepare.sh
flutter pub get
flutter run -d chrome
```

The app starts with your device theme. Use the moon or sun in the header to switch modes. Only the theme preference is saved in local storage.

Choose **Try a sample image**. Check the four suggested masks, then drag a rectangle over Alex Morgan to hide the name. Tap a mask label to toggle it. **Download PNG** exports a flattened copy at the original resolution. **Start over** releases the working canvas and OCR worker.

## Editing

Choose **Solid** or **Blur**, then draw a rectangle, oval or freehand brush stroke. Drag to size shapes. Adjust brush width and blur strength with the sliders. To change existing masks, select their labels and click **Apply blur to selected** or **Apply solid to selected**. Undo removes the last drawing.

**Blur is a visual effect. Use solid masks for sensitive data.** Review the final image before sharing.

![Mixed solid and blurred selections](docs/editor.png)

## How it works

- Flutter renders the editor. Browser APIs decode PNG, JPEG and WebP files up to 24 megapixels.
- Small images are enlarged for OCR. If no patterns match, a second scan uses stronger contrast and a different text layout. When OCR finds only unmatched text, you can cover all detected lines. Tesseract.js returns word coordinates. Dart joins words by line and maps pattern matches back to the original word boxes, including grouped card numbers.
- Manual selections use image coordinates so resizing the preview preserves the selection.
- The preview and PNG export share a Flutter canvas renderer. Solid rectangles round outwards to cover edge pixels. Opaque marks render after all blur effects. The original file stays unchanged.

OCR can miss small, stylized or low-contrast text. Rules look for email, phone, IPv4, card, PAN and Aadhaar patterns. They do not verify identities or number validity. Names, faces, QR codes and addresses need manual review. Always inspect the exported image before sharing.

## Verification

```sh
flutter analyze
flutter test
flutter build web --no-web-resources-cdn
python3 -m http.server 8764 --bind 127.0.0.1 --directory build/web
```

In another terminal run `node smoke.cjs`. The Chrome test opens the sample, adds a manual box and checks one pixel in each of five exported regions. It uses a fixed desktop viewport.

The build copies Tesseract.js, its WebAssembly core and the English trained model from npm packages using `prepare.sh`. Generated OCR files are excluded from Git.

## Dark mode

![Dark mode screenshot](docs/dark.png)

## GitHub Pages

Run `bash build-pages.sh` after installing dependencies. Publish the contents of `build/web/` including `.nojekyll` at the root of the separate `gh-pages` branch. The relative base supports project URLs. Pushing source to main alone does not publish changes.

Run `SEMANTICS=1 node smoke.cjs https://aditya9vyas.github.io/PrivacyLens/` to test the published site with Flutter web semantics enabled.

Set `UPLOAD=1` alongside `SEMANTICS=1` to exercise the file picker with a synthetic PNG instead of the built-in sample.
