set -eu
mkdir -p web/ocr
cp node_modules/tesseract.js/dist/{tesseract.min,worker.min}.js web/ocr/
cp node_modules/tesseract.js-core/tesseract-core-lstm.wasm.js web/ocr/
cp node_modules/@tesseract.js-data/eng/4.0.0_best_int/eng.traineddata.gz web/ocr/
cp node_modules/tesseract.js-core/LICENSE web/ocr/
