Mom & Baby — Home Screen Widget 4×2 Transparent Fix

এই patch আগের widget redesign-এর পরবর্তী সংশোধন। এতে:
- Widget default size 4×2 করা হয়েছে (minHeight 110dp, targetCellHeight 2)
- Background সম্পূর্ণ transparent; wallpaper দেখা যাবে
- Text colour গাঢ় plum/pink রাখা হয়েছে যাতে transparent wallpaper-এর ওপরও পড়া যায়
- বাম পাশে generated pregnant-woman illustration থাকবে
- গর্ভকাল, সপ্তাহ+দিন, EDD এবং থাকলে পরবর্তী appointment দেখাবে
- Kotlin provider-এ SharedPreferences-এর integer Long/Number হিসেবে পড়ার fix রাখা হয়েছে
- Widget layout থেকে generic View divider বাদ দিয়ে TextView divider ব্যবহার করা হয়েছে, যাতে RemoteViews inflation compatibility ভালো হয়

প্রয়োগ:
1. ZIP extract করো।
2. ZIP-এর android/ folder-এর ভেতরের ফাইলগুলো project-এর android/ folder-এ একই path-এ copy/replace করো।
3. Project root থেকে চালাও:
   flutter clean
   flutter pub get
   flutter analyze
   flutter test
   flutter build apk --release
4. নতুন APK আগের ইনস্টলের ওপর install করো। Uninstall বা Clear Data করবে না।
5. Home Screen থেকে পুরোনো widget remove করে নতুন করে add করো। Widget picker-এ 4×2 হিসেবে আসার কথা।

গুরুত্বপূর্ণ:
- Widget-টি পুরো transparent; wallpaper-এর রঙ/উজ্জ্বলতা অনুযায়ী লেখা কিছুটা কম contrast হতে পারে।
- Launcher নিজের outer margin রাখলে widget একেবারে edge-to-edge হবে না; এটি launcher-এর নিয়ন্ত্রণে।
- যদি আবার “Can't load widget” আসে, widget যোগ করার পরপরই Android logcat থেকে exception দরকার হবে।
