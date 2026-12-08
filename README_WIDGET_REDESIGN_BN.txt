Mom & Baby — Home Screen Widget Redesign

এই patch-এ widget-কে compact 4×1 layout করা হয়েছে। Launcher অনুমতি দিলে height resize করে 4×1-এর চেয়ে একটু বড়ও করা যাবে; 4×1.5 Android-এর নির্দিষ্ট standard cell size নয়।

ডিজাইন:
- বাম পাশে নতুন pregnant-woman illustration
- হালকা গোলাপি translucent background (wallpaper কিছুটা দেখা যাবে)
- গাঢ় plum/pink লেখা, যাতে পড়তে সুবিধা হয়
- গর্ভকাল (প্রায় মাস+দিন), সঠিক সপ্তাহ+দিন, EDD এবং থাকলে পরবর্তী appointment
- পুরো widget-এ tap করলে অ্যাপ খুলবে
- কোনো নতুন Flutter package বা database নেই

কীভাবে apply করবে:
1. ZIP extract করো।
2. ZIP-এর ভেতরের android/ folder-এর ফাইলগুলো project-এর android/ folder-এ একই path-এ copy/replace করো।
3. আগের widget data-fix patch-এর Kotlin file-টি এই patch-এর PregnancyHomeWidgetProvider.kt দিয়ে replace হবে।
4. তারপর project root থেকে চালাও:

   flutter clean
   flutter pub get
   flutter analyze
   flutter test
   flutter build apk --release

5. নতুন APK আগের অ্যাপের ওপর install করো। অ্যাপ uninstall করবে না, data clear করবে না।
6. Home Screen থেকে পুরোনো widget remove করে নতুন করে add করো। Widget picker-এ 4×1 হিসেবে দেখাবে; launcher অনুযায়ী actual width/height সামান্য আলাদা হতে পারে।

গুরুত্বপূর্ণ:
- 4-column launcher grid-এ widget-টি 4 cell width নেবে। Launcher-এর নিজস্ব outer margins থাকলে একেবারে edge-to-edge হবে না; Android launcher তা নিয়ন্ত্রণ করে।
- Appointment না থাকলে appointment line লুকানো থাকবে।
- illustration-টি widget-এর জন্য তৈরি করা হয়েছে এবং app-এর drawable-nodpi resource থেকে load হবে।
