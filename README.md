# PrivacyLens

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

Choose **Try a sample image**. Check the four suggested masks, then drag a rectangle over Alex Morgan to hide the name. Tap any box or chip to toggle it. **Download PNG** exports a flattened copy at the original resolution. **Start over** releases the working canvas and OCR worker.

## How it works

- Flutter renders the editor. Browser APIs decode PNG, JPEG and WebP files up to 24 megapixels.
- Tesseract.js returns word coordinates. Dart joins words by line and maps pattern matches back to the original word boxes, including grouped card numbers.
- Manual selections use image coordinates so resizing the preview preserves the selection.
- Export paints opaque black rectangles on a separate canvas, rounding outwards to cover edge pixels. The original file stays unchanged.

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

## Accessibility limitation

Manual drawing passed the standard Chrome mouse test. With Flutter web semantics enabled, the automated drag did not create a box. Verify each selection visually before downloading.

![PrivacyLens opening screen](docs/home.png)
