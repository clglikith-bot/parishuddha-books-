# Parishuddha Grandham (పరిశుద్ధ గ్రంథము)
### Complete Offline Telugu Bible for Android (Flutter + SQLite)

**Three-Way Reading Modes across all 66 books:**
1. **తెలుగు (Telugu Only)** — Telugu Unicode script
2. **Roman Telugu** — Telugu language written in English letters (phonetic transliteration, not an English translation)
3. **Both Together** — Telugu script first, with its Roman Telugu transliteration directly underneath

---

## Prerequisites (Free Tools)
- **Python 3.8+** (standard library only — no `pip install` needed)
- **Flutter SDK 3.19+** (`flutter doctor` with Android SDK / Android Studio installed)

---

## Pre-Built Offline Database Included
The complete 66-book offline SQLite database (`assets/db/parishuddha_grandham.db`) with all 39 Old Testament and 27 New Testament books in both Telugu script and Roman Telugu transliteration is **already built and bundled** in this archive.

If you ever want to rebuild or customize the transliteration rules, you can re-run `scripts/build_bible_db.py`, which downloads the legitimately licensed **CC BY-SA 4.0 Telugu Indian Revised Version (2019)** from eBible.org (`tel2017_vpl.zip`), transliterates every single verse across all 66 books into Roman Telugu, and creates the offline SQLite + FTS5 database at `assets/db/parishuddha_grandham.db`.

```bash
python3 scripts/build_bible_db.py
```

*(If you prefer to download `tel2017_vpl.zip` manually from `https://ebible.org/find/details.php?id=tel2017`, place it in `scripts/tel2017_vpl.zip` and run `python3 scripts/build_bible_db.py --input scripts/tel2017_vpl.zip`.)*

Verify the script prints `66 books`, `1189 chapters`, and `~31,100 verses` with zero missing Roman Telugu entries.

---

## Step 2: Initialize Platform Runners & Fetch Dependencies
Run these commands inside the extracted `parishuddha_grandham` folder:

```bash
flutter create --platforms=android --org com.parishuddhagrandham .
flutter pub get
```

*(Note: Running `flutter create --platforms=android .` fills in any Gradle wrapper binaries while keeping all custom Dart files, `pubspec.yaml`, and `AndroidManifest.xml` intact. Double-check `android/app/src/main/AndroidManifest.xml` keeps `android:label="పరిశుద్ధ గ్రంథము"`.)*

---

## Step 3: Build the Installable Release APK
```bash
flutter build apk --release
```

The installable APK will be generated at:
```text
build/app/outputs/flutter-apk/app-release.apk
```

---

## Step 4: Install the APK on Your Android Phone
### Option A: Direct Transfer
1. Copy `app-release.apk` to your Android phone (USB cable, Google Drive, or WhatsApp/email).
2. Open the file on your phone using your File Manager.
3. If prompted, enable **Install unknown apps** for your File Manager in Android Settings.
4. Tap **Install**, then open **పరిశుద్ధ గ్రంథము**.

### Option B: Install via USB (ADB)
```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

---

## Verifying 100% Offline Functionality
1. Turn on **Airplane Mode** (Wi-Fi and mobile data off).
2. Open **పరిశుద్ధ గ్రంథము**.
3. Verify:
   - All 39 Old Testament and 27 New Testament books load instantaneously.
   - Switching between **తెలుగు | Roman Telugu | Both** updates verses immediately without losing your scroll position.
   - Searching in Telugu (`దేవుడు`) or Roman Telugu (`devudu`) returns instant offline results.
   - Bookmarks, favorites, reading history, daily verse, font size, and light/dark theme persist across app restarts.
