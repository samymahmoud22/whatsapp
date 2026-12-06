# تشغيل Firebase

الكود جاهز للربط، لكن لا يوجد مشروع Firebase أو إعدادات حساب حقيقية داخل هذا المستودع. لا تستخدم مفاتيح service account داخل تطبيق Flutter.

## تجربة محلية الآن

```powershell
flutter pub get
flutter run --dart-define=DEMO_MODE=true
```

اكتب رقم هاتف صحيحًا، ثم استخدم الرمز `123456`. هذا وضع تجريبي صريح: لا يرسل SMS ولا رسائل إلى أجهزة أخرى. المحادثات والرسائل والتفضيلات فيه تُحفظ محليًا لكل رقم تجريبي. بقية البيانات التجريبية مثل سجل المكالمات والحالات لا تمثل خدمة متصلة.

## إنشاء المشروع وربط Android

1. أنشئ مشروعًا في [Firebase Console](https://console.firebase.google.com/).
2. أضف تطبيق Android بالحزمة الحالية `com.example.clone_whatsapp_round34`. قبل النشر اختر اسم حزمة نهائيًا وسجله في Firebase.
3. فعّل **Authentication → Sign-in method → Phone**. أضف أرقام اختبار وأكوادها من لوحة Firebase أولًا. هذه الأكواد تختلف عن رمز الوضع التجريبي.
4. أضف بصمات SHA-1 وSHA-256 لمفتاح توقيع Android. اضبط مناطق إرسال SMS والفوترة المطلوبة في حسابك. إرسال SMS الحقيقي خدمة خارجية، وليس جزءًا مجانيًا مضمونًا من الكود.
5. أنشئ قاعدة **Cloud Firestore Standard / Native mode**. لا تترك قاعدة البيانات بقواعد Test mode.
6. انسخ `config/firebase.example.json` إلى `config/firebase.json` واملأ إعدادات التطبيق: `projectId`, `appId`, `apiKey`, `messagingSenderId` بالحقول المقابلة ذات الحروف الكبيرة. استخدم App ID الخاص بالمنصة التي تشغلها. يحتفظ الملف بـ`DEMO_MODE: false`.
7. ملف Android `google-services.json` وإعدادات Google Services Gradle قد يحتاجهما مسار التحقق الأصلي وreCAPTCHA؛ نزّله من لوحة Firebase وأكمل إعداد المنصة باستخدام FlutterFire CLI. هذا المشروع يهيئ Firebase صراحةً من ملف `--dart-define-from-file`؛ إذا ولّد FlutterFire ملف `firebase_options.dart` فانقل قيم المنصة إلى ملف الإعداد أعلاه، أو وحّد التهيئة في `BackendConfig` قبل التشغيل. لا تترك مصدري إعداد يشيران إلى مشروعين مختلفين.
8. انشر القواعد على مشروعك بعد مراجعتها:

```powershell
npm --prefix firebase-tests ci
.\firebase-tests\node_modules\.bin\firebase.cmd login
.\firebase-tests\node_modules\.bin\firebase.cmd deploy --only firestore --project YOUR_PROJECT_ID
flutter run --dart-define-from-file=config/firebase.json
```

غياب الإعدادات يعرض شاشة إعداد واضحة. لا يحدث انتقال تلقائي إلى تسجيل دخول وهمي.

## Web وiOS

- **Web:** سجل تطبيق Web واستخدم إعداداته، وأضف نطاق التشغيل إلى Authorized domains. يستخدم تسجيل الهاتف reCAPTCHA و`signInWithPhoneNumber`. التسجيل على iOS/Android يستخدم `verifyPhoneNumber`.
- **iOS:** سجل Bundle ID، أضف `GoogleService-Info.plist` وAPNs وإعدادات التحقق المطلوبة، واملأ `FIREBASE_IOS_BUNDLE_ID`. تشغيل وبناء iOS يحتاجان macOS/Xcode.
- التسجيل بهاتف عبر Firebase هنا لا يدعم Windows كتطبيق أصلي. استخدم Android/iOS أو Web.

## سيناريو قبول على جهازين

1. سجّل حسابين مختلفين على نفس مشروع Firebase، وحدّث الاسم لكل حساب.
2. من زر بدء محادثة اكتب رقم الحساب الآخر بصيغة `+201001234567`. لا يستخدم الوضع المتصل جهات الاتصال الوهمية القديمة.
3. أرسل نصًا من الطرف الأول، وتأكد من ظهوره لحظيًا لدى الثاني، ثم أغلق التطبيق وافتحه.
4. جرّب الرد، والتفاعل، والنجمة، والتثبيت، والأرشفة. النجوم/التثبيت/الحذف هنا تخص حسابك فقط. علامة الانتظار تعني أن الكتابة لم تعتمد بعد؛ علامة صح واحدة تعني حفظ الرسالة، وليست إثبات قراءة المستلم.
5. أنشئ مجموعة بأرقام مستخدمين مسجلين، وتأكد من استقبال الأعضاء فقط. الحد الحالي 50 عضوًا شامل المنشئ، ولا توجد إدارة أعضاء بعد الإنشاء.
6. أضف حالة نصية. جمهورها الحالي هو الأشخاص المشاركون معك في محادثات، بما فيها المجموعات، وقت النشر. تختفي من نتائج العرض بعد 24 ساعة عند تحديث الحالات؛ اضبط سياسة TTL على `stories.expiresAt` لحذف المستندات القديمة من الخادم أيضًا. إعداد TTL خارجي ولم يُنفّذ تلقائيًا.
7. اخرج من الحساب وادخل بحساب آخر؛ تحقق من عدم عرض بيانات الحساب الأول.

## اختبارات محلية بدون حساب Firebase

```powershell
flutter analyze
flutter test
npm --prefix firebase-tests ci
# استخدم Java 21 أو أحدث في PATH قبل تشغيل المحاكي.
.\firebase-tests\node_modules\.bin\firebase.cmd emulators:exec --only firestore --project demo-whatsapp-round34 "npm --prefix firebase-tests test"
```

اختبارات القواعد تستخدم محاكيًا محليًا باسم `demo-...` ولا تنشر بيانات أو قواعد على حساب حقيقي. نجاحها لا يغني عن اختبار Flutter على جهازين بعد ضبط المشروع.

## حدود هذه المرحلة

المحادثات النصية والمجموعات الأساسية والحالات النصية والملف الشخصي متصلة في الكود. رفع الصور والفيديو والملفات والصوت، والإشعارات، والمكالمات، وربط الأجهزة، والنسخ الاحتياطية، والتشفير التام بين الطرفين لم تُنفّذ كخدمات مكتملة بعد. النسخة المتصلة ترفض نشر مسارات الملفات المحلية وتوقف تدفقات المكالمات وربط الأجهزة التجريبية. راجع [PROJECT_AUDIT.md](PROJECT_AUDIT.md) لترتيب الاستكمال.

المراجع: [Firebase Phone Auth for Flutter](https://firebase.google.com/docs/auth/flutter/phone-auth)، [Realtime Firestore listeners](https://firebase.google.com/docs/firestore/query-data/listen)، [Security Rules](https://firebase.google.com/docs/firestore/security/rules-conditions)، [Firestore TTL](https://firebase.google.com/docs/firestore/ttl).
