#!/bin/bash
set -e

echo "🧹 Limpiando build previa..."
flutter clean

echo "📦 Obteniendo dependencias..."
flutter pub get

echo "⚒️  Compilando para web..."
flutter build web

echo "➕ Agregando carpeta build/web al commit..."
git add -f build/web
git commit -m "deploy" || true

echo "⬆️  Subiendo a GitHub Pages..."
git subtree push --prefix build/web origin gh-pages

echo "✅ Deploy listo."
echo "🌐 Abre tu app en: https://TU_USUARIO.github.io/dado_random_app/"
#!/bin/bash
set -e

echo "🧹 Limpiando proyecto..."
flutter clean
flutter pub get

echo "⚒️  Compilando para web..."
flutter build web --base-href "/dado_random_app/"

echo "📤 Subiendo a GitHub Pages..."
git add -f build/web
git commit -m "deploy" || true
git subtree push --prefix build/web origin gh-pages

echo "✅ Listo! Abre: https://wilsonflores.github.io/dado_random_app/"

