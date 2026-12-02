# Khmer News (`khmer_news`)

កម្មវិធីអានព័ត៌មានខ្មែរ (Flutter + RSS + Firebase Auth & Firestore)។

## ការកំណត់រចនាសម្ព័ន្ធ (Setup)

1. ដំឡើងកញ្ចប់បណ្ណាល័យ៖
   ```bash
   flutter pub get
   ```
2. កំណត់រចនាសម្ព័ន្ធ Firebase (សម្រាប់ Auth & Bookmarks)៖
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
3. (ជម្រើស) បន្ថែមរូបភាព `logo`/`splash` ទៅក្នុង `assets/images/` និងពុម្ពអក្សរ `NotoSansKhmer-Regular.ttf`, `NotoSansKhmer-Bold.ttf` ទៅក្នុង `assets/fonts/` (បច្ចុប្បន្នកម្មវិធីប្រើ `google_fonts` សម្រាប់ពុម្ពអក្សរ Noto Sans Khmer ដោយស្វ័យប្រវត្តិ)។
4. ដំណើរការកម្មវិធី៖
   ```bash
   flutter run
   ```
