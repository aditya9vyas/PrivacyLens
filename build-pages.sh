set -eu
bash prepare.sh
flutter build web --no-web-resources-cdn
sed 's@<base href="/">@<base href="./">@' build/web/index.html > build/index.tmp
mv build/index.tmp build/web/index.html
touch build/web/.nojekyll
