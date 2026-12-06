# LUVI Reading Space

A Soft Blue PDF reading app starter for Android.

## What this first version does
- Import a PDF from Android's file picker
- Copy the PDF into the app's private documents folder
- Show a simple personal PDF library
- Open and read digital PDFs and scanned/image-based PDFs
- Remember the last page opened for each book

## Not yet included
Text OCR for scanned pages, selectable text highlighting, notes, bookmarks, reading-time analytics and cloud sync are planned for later iterations. Scanned PDFs can be displayed now, but OCR is not implemented yet.

## Build in GitHub Codespaces (phone-friendly)
1. Create a new empty GitHub repository named `luvi-reading-space`.
2. Open the repository in GitHub Codespaces (Code > Codespaces > Create codespace on main).
3. In the Codespaces terminal, upload/extract this starter ZIP into the repository root, or upload the extracted files using the browser editor.
4. Make sure `.github/workflows/build-apk.yml`, `pubspec.yaml`, and `lib/main.dart` are in the repository root.
5. Commit and push to `main`.
6. Open the repository's Actions tab. Select **Build LUVI Android APK** and tap **Run workflow** if it has not started automatically.
7. When the workflow finishes, open the run, scroll to Artifacts, and download `LUVI-Reading-Space-APK`.
8. Extract the downloaded artifact ZIP, then install `app-release.apk` on your Android phone.

## Notes
- GitHub Actions builds the APK in the cloud; Android Studio is not needed on your phone.
- The workflow uses the current stable Flutter channel. Package versions are declared in `pubspec.yaml`.
- This is a starter project. Test the APK on your phone before using it as your main reading library.
