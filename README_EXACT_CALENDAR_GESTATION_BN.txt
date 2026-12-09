Mom & Baby — Home Screen Widget: Exact Calendar Gestation Fix

এই patch-এ:
- সপ্তাহ ও দিন সবচেয়ে বড় ও prominent করে দেখানো হয়েছে।
- মাসের হিসাব আর “প্রায়” নয়; LMP থেকে পূর্ণ ক্যালেন্ডার মাস + অবশিষ্ট দিন দেখায়।
- ২৮/২৯/৩০/৩১ দিনের মাস এবং Gregorian leap year স্বয়ংক্রিয়ভাবে হিসাব হয়।
- মাসের anniversary মূল LMP তারিখ থেকে হিসাব করা হয়, তাই ৩১ জানুয়ারি থেকে ফেব্রুয়ারিতে গিয়ে পরের মাসে date drift হয় না।
- ভুল/অসম্ভব LMP তারিখ reject করা হয়।
- 4×2 size, transparent background, pregnant-woman illustration, EDD এবং next appointment আগের মতোই রাখা হয়েছে।

প্রয়োগ:
1. ZIP extract করে ভেতরের android/ folder-এর ফাইলগুলো project-এর android/ folder-এ একই path-এ replace করো।
2. Project root-এ চালাও: flutter analyze, flutter test, flutter build apk --release
3. নতুন APK আগের ইনস্টলের ওপর install করো; app uninstall বা Clear Data করবে না।
4. Home Screen widget remove করে আবার add/update করো।

নোট: গর্ভকাল সপ্তাহ+দিন হলো LMP থেকে elapsed calendar days / 7। মাস+দিন হলো পূর্ণ calendar-month anniversaries ও অবশিষ্ট দিন। দুটি একই সময়কালকে আলাদা এককে প্রকাশ করে; মাসকে ৪ সপ্তাহ ধরে অনুমান করা হয় না।
