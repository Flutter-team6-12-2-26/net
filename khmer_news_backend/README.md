# Khmer News Multi-Agent Backend (Python + Gemini + Firestore)

ក្រុម AI Agents សម្រាប់ប្រមូលព័ត៌មានស្វ័យប្រវត្តិពី **RSS + Telegram + YouTube**, សង្ខេប/បកប្រែ/បែងចែកប្រភេទដោយ **Gemini API**, និងបង្ហោះចូល **Firebase Firestore** ដើម្បីឱ្យ Flutter App (`khmer_news`) ទាញយកមកបង្ហាញ។

## ការដំឡើង (Setup)

1. បង្កើត virtual environment និងដំឡើងកញ្ចប់បណ្ណាល័យ៖
   ```bash
   cd khmer_news_backend
   python -m venv .venv
   .venv\Scripts\activate
   pip install -r requirements.txt
   ```
2. ចម្លង `.env.example` ទៅជា `.env` ហើយបំពេញ៖
   - `GEMINI_API_KEY` (ពី Google AI Studio)
   - `FIREBASE_CREDENTIALS_PATH` (ឯកសារ `serviceAccountKey.json` ពី Firebase Console > Project Settings > Service Accounts)
   - `TELEGRAM_CHANNELS` (ឈ្មោះ Channel សាធារណៈ ដូចជា `kampucheathmeydaily,dapnews`)
   - `YOUTUBE_CHANNEL_IDS` (ID របស់ YouTube Channel)
3. សាកល្បងដំណើរការ (Dry Run មិនទាន់សរសេរចូល Firestore)៖
   ```bash
   python main.py --dry-run
   ```
4. ដំណើរការបញ្ចូល Firestore ជាប្រចាំរៀងរាល់ ១៥ នាទីម្តង៖
   ```bash
   python main.py --loop
   ```
