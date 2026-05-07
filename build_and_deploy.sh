#!/bin/bash

# Exit on error
set -e

echo "=========================================="
echo "    Cross-Platform Build & Deploy Script  "
echo "=========================================="

echo "[1/4] Cleaning previous builds..."
flutter clean
flutter pub get

echo "[2/4] Building macOS executable..."
flutter build macos --release

echo "[3/4] Packaging macOS app for Google Drive..."
cd build/macos/Build/Products/Release
# Zip the application so it can be uploaded to Google Drive easily
zip -r WeatherForecast-macOS.zip weatherforecast.app
mv WeatherForecast-macOS.zip ../../../../../
cd ../../../../../
echo "✅ macOS build packaged successfully: WeatherForecast-macOS.zip"
echo "👉 Please upload 'WeatherForecast-macOS.zip' (in this folder) to your Google Drive and share the link."

echo "[4/4] Building Web application..."
flutter build web --release

echo "=========================================="
echo "    Deployment Instructions               "
echo "=========================================="
echo "✅ Web build completed successfully in build/web/"
echo ""
echo "To deploy to Surge (free, no account required), run:"
echo "  npx surge ./build/web weather-forecast-crossplatform.surge.sh"
echo ""
echo "To deploy to Vercel, run:"
echo "  cd build/web && npx vercel --prod"
echo ""
echo "To deploy to Netlify, run:"
echo "  npx netlify deploy --prod --dir=build/web"
echo "=========================================="
