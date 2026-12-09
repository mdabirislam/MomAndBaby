Mom & Baby — Home Screen Widget: exact calendar month calculation + subtle week font adjustment

এই patch আগের 4×2 transparent widget-এর UI ফিরিয়ে রাখে। কোনো নতুন dependency নেই।

UI পরিবর্তন:
- আগের layout, রং, spacing, illustration, EDD এবং appointment display অপরিবর্তিত।
- শুধু সপ্তাহ/দিনের লেখার font size 12sp থেকে 14sp করা হয়েছে—সামান্য বড়, অতিরিক্ত bold/highlight নয়।
- মাসের লেখার typography আগের মতোই থাকবে।

গণনা:
- 28/29/30/31 দিনের প্রকৃত Gregorian calendar month ব্যবহার করে পূর্ণ মাস ও অবশিষ্ট দিন গণনা।
- Leap year বিবেচনা করা হয়।
- মাসের anniversary প্রতিবার মূল LMP থেকে গণনা করা হয়, তাই 31 জানুয়ারির মতো তারিখে ফেব্রুয়ারির পরের মাসে date drift হয় না।
- Week/day count elapsed calendar days থেকে আগের মতোই গণনা করা হয়।

প্রয়োগ:
এই ZIP-এর ভিতরের android/ ফোল্ডারের দুটি ফাইল একই path-এ replace করুন:
1. android/app/src/main/kotlin/com/example/pregnancy_care/PregnancyHomeWidgetProvider.kt
2. android/app/src/main/res/layout/pregnancy_home_widget.xml

তারপর চালান:
flutter analyze
flutter test
flutter build apk --release

APK install করার পর প্রয়োজন হলে Home Screen widget remove করে আবার add করুন। App data clear বা app uninstall করবেন না।
