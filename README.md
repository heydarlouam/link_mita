# link_mita

اپلیکیشن وب/موبایل «لینک‌میتا» — ساخت و انتشار پروفایل‌های شخصی و کسب‌وکار (لینک‌های شبکه‌های اجتماعی، اطلاعات تماس، رزرو نوبت، نمونه‌کار و ...) بر اساس دامنه و مسیر درخواست.

> این پروژه روی برنچ **`supabase`** توسعه داده می‌شود و از Supabase به‌عنوان بک‌اند استفاده می‌کند.

---

## 📱 ساختار پروژه

```
lib/
├── main.dart                      # نقطه ورود اپلیکیشن
├── config/
│   ├── theme/                     # تم روشن/تاریک + تنظیمات تصاویر
│   │   ├── theme.dart
│   │   └── theme_picture.dart
│   └── util/                      # ابزارهای کمکی (تاریخ، فونت، اجرای لینک)
├── core/
│   ├── data/                      # لایه داده (Clean Architecture)
│   │   ├── datasource/            # منابع داده (Supabase و ریموت)
│   │   │   └── services/
│   │   │       └── supabase_service.dart
│   │   ├── models/                # مدل‌های داده (JSON serializable)
│   │   ├── network/               # کلاینت شبکه و ثابت‌های API
│   │   ├── repositories/          # ریپازیتوری‌ها (منبع واحد داده برای BLoC)
│   │   ├── error/                 # Exception و Failure
│   │   └── util/                  # ابزارهای پردازش داده (isolate parser و ...)
│   ├── di/                        # تزریق وابستگی (get_it)
│   │   ├── injection.dart
│   │   ├── injection.config.dart
│   │   └── core_injection.dart
│   └── presentation/              # لایه UI
│       └── home/
│           ├── constant/          # ثابت‌های اندازه و فاصله
│           ├── extensions/        # اکستنشن‌های BuildContext و ری sponsive
│           └── profile/
│               ├── profile_page.dart      # صفحه اصلی پروفایل
│               ├── bloc_profile/          # BLoC پروفایل
│               ├── all_links/             # لیست همه لینک‌ها + BLoC بازدید
│               ├── bank_cards/            # بخش کارت‌های بانکی
│               ├── banners/               # بنرها
│               ├── category/              # دسته‌بندی‌ها و منوها
│               │   ├── bottom_sheet_appointment/   # رزرو نوبت + BLoC
│               │   └── bottom_sheet_menu_portfolio/ # منوی نمونه‌کار + BLoC
│               ├── certificates/          # گواهی‌نامه‌ها
│               ├── custom_link/           # آیتم لینک سفارشی
│               ├── emty_page/             # حالت خالی (Empty State)
│               ├── footer/                # فوتر (bottom / contact)
│               ├── header/                # هدر، دراور و دارک‌مود
│               ├── links_address/         # بخش آدرس‌ها
│               └── widget_global/         # ویجت‌های مشترک
assets/
├── fonts/                         # فونت‌ها
├── image/                         # تصاویر
└── lottie/                        # انیمیشن‌های Lottie
```

---

## 🧩 `lib/main.dart` — چه کاری انجام می‌دهد؟

فایل `main.dart` نقطه شروع اپلیکیشن است و سه بخش اصلی دارد:

### ۱) `main()`
- **`WidgetsFlutterBinding.ensureInitialized()`** — آماده‌سازی موتور Flutter قبل از هر کار async.
- **`Supabase.initialize(...)`** — راه‌اندازی و اتصال به پروژه Supabase (پروژه جدید `fuhusqcdnrgjbmoxmrso`).
- **`LicenseRegistry.addLicense(...)`** — ثبت یک لایسنس خالی برای جلوگیری از نمایش دیالوگ لایسنس پکیج‌ها (مخصوص وب).
- **`configureDependencies()`** — راه‌اندازی کانتینر تزریق وابستگی (`get_it`) و ثبت ریپازیتوری‌ها.
- **`runApp(const MyApp())`** — اجرای ریشه ویجت.

### ۲) `MyApp` (StatelessWidget)
- **`AdaptiveTheme`** — تم روشن/تاریک با مقدار پیش‌فرض `AdaptiveThemeMode.dark`.
- **`MaterialApp`** — `debugShowCheckedModeBanner: false` و صفحه شروع `DomainResolverScreen`.
- **`ResponsiveBreakpoints.builder`** — تعریف نقاط شکست واکنش‌گرا برای اندازه‌های مختلف:

  | نام | بازه (px) |
  |---|---|
  | `SMALL_MOBILE` | ۰ – ۳۶۰ |
  | `MOBILE` | ۳۶۱ – ۴۵۰ |
  | `TABLET` | ۴۵۱ – ۸۰۰ |
  | `DESKTOP` | ۸۰۱ – ۱۹۲۰ |
  | `4K` | ۱۹۲۱ – بی‌نهایت |

### ۳) `DomainResolverScreen` (StatefulWidget)
این صفحه مسیر کاربر را بر اساس **دامنه** و **مسیر URL** تعیین می‌کند:

- **`_extractPath(uri)`** — مسیر را از URL استخراج می‌کند:
  - `/` ابتدا را حذف می‌کند.
  - مسیر خالی → `''`.
  - **فایل‌های استاتیک** (مسیرهایی که شامل `.` هستند، مثل `manifest.json`) را نادیده می‌گیرد و `''` برمی‌گرداند.
- **`_resolveDomain()`** — دامنه را پردازش می‌کند:
  - `host` را lowercase می‌کند و `www.` را حذف می‌کند.
  - اگر دامنه `localhost` یا `127.0.0.1` بود، از `localhost:{port}` استفاده می‌کند (محیط توسعه).
  - نتیجه را در `_domain` و `_path` ذخیره می‌کند.
- **`build`** — بر اساس حالت، یکی از این‌ها را نمایش می‌دهد:
  - در حال پردازش → `CircularProgressIndicator.adaptive()`.
  - خطا → متن خطا.
  - دامنه نامشخص → `Domain Not Found`.
  - در غیر این صورت → `ProfilePage(domain, path)`.

---

## 🚀 ورک‌فلو انتشار (`.github/workflows/deploy.yml`)

این ورک‌فلو نسخه وب پروژه را می‌سازد و در Object Storage آروان آپلود می‌کند.

### ورودی‌ها (`workflow_dispatch`)

| ورودی | نوع | اجباری | توضیح |
|---|---|---|---|
| `payload` | string | ✅ | JSON شامل اطلاعات پروفایل، SEO، تصاویر و اطلاعات Object Storage |
| `supabase_url` | string | ❌ | آدرس پروژه Supabase (در صورت ارسال، جایگزین مقدار `main.dart` می‌شود) |
| `supabase_anon_key` | string | ❌ | کلید publishable ساپابیس (در صورت ارسال، جایگزین مقدار `main.dart` می‌شود) |

> **نکته:** `workflow_dispatch` کلید `branches` را پشتیبانی نمی‌کند. برای اجرا روی برنچ `supabase` باید از `ref` در درخواست استفاده کنید:
> ```json
> { "ref": "supabase", "inputs": { ... } }
> ```

### مراحل ورک‌فلو

| # | مرحله | توضیح |
|---|---|---|
| ۱ | **Checkout repository** | دریافت کد از برنچ `supabase` |
| ۱.۵ | **Verify branch** | بررسی `GITHUB_REF_NAME == supabase` (در غیر این صورت خطا می‌دهد) |
| ۲ | **Parse deployment payload** | پارس JSON ورودی و استخراج خروجی‌ها (پروفایل، SEO، آرایه‌ها، تصاویر، Object Storage، Supabase) |
| ۳ | **Setup Flutter** | نصب Flutter نسخه stable |
| ۴ | **Flutter Pub Get** | دریافت وابستگی‌ها |
| ۵ | **Prepare assets** | دانلود تصاویر (آیکن، اسپلش روشن/تاریک) با fallback برای SSL |
| ۶ | **Generate launcher icons** | ساخت آیکن لانچر با `flutter_launcher_icons` |
| ۶.۵ | **Generate splash screen** | ساخت اسپلش وب با `flutter_native_splash` |
| ۷ | **Inject Supabase config** | تزریق `supabase_url` و `supabase_anon_key` در `lib/main.dart` |
| ۸ | **Build Flutter Web** | `flutter build web --release` |
| ۹ | **Generate SEO files** | ساخت `index.html` سئو، JSON-LD و `manifest.json` |
| ۱۰ | **Install SEO files** | دانلود `robots.txt`، `sitemap.xml` و فایل تأیید گوگل |
| ۱۱ | **Validate build** | بررسی وجود فایل‌های کلیدی خروجی |
| ۱۲ | **Install rclone** | نصب ابزار همگام‌سازی |
| ۱۳ | **Deploy to object storage** | پاکسازی bucket و آپلود کامل `build/web` |
| ۱۴ | **Deployment summary** | نمایش خلاصه |

### مرحله «Inject Supabase config»

این مرحله (که اضافه شده است) مقادیر `url` و `anonKey` را در `Supabase.initialize(...)` داخل `lib/main.dart` جایگزین می‌کند:

- اگر هیچ input ای ارسال نشود → مقادیر موجود در `main.dart` دست‌نخورده باقی می‌مانند.
- اگر فقط یکی ارسال شود → فقط همان مورد جایگزین می‌شود.
- اگر مقدار شامل کوتیشن (`'`) باشد → خطا می‌دهد تا سینتکس Dart نشکند.
- کلید anon در لاگ‌ها ماسک می‌شود.

### اجرای ورک‌فلو

**با `gh` CLI:**
```bash
gh workflow run deploy.yml \
  --ref supabase \
  -f payload=@payload.json \
  -f supabase_url='https://fuhusqcdnrgjbmoxmrso.supabase.co' \
  -f supabase_anon_key='sb_publishable_9hebaqh-r_SQqrFU-K78oA_ud8wTTx7'
```

**با cURL:**
```bash
curl -X POST \
  -H "Authorization: Bearer $GITHUB_TOKEN" \
  -H "Accept: application/vnd.github+json" \
  https://api.github.com/repos/heydarlouam/link_mita/actions/workflows/deploy.yml/dispatches \
  -d '{
    "ref": "supabase",
    "inputs": {
      "payload": "{...}",
      "supabase_url": "https://fuhusqcdnrgjbmoxmrso.supabase.co",
      "supabase_anon_key": "sb_publishable_9hebaqh-r_SQqrFU-K78oA_ud8wTTx7"
    }
  }'
```

---

## 📦 ساخت نسخه محلی

```bash
flutter pub get
flutter build web --release
```

### اسپلش و آیکن لانچر
```bash
dart run flutter_native_splash:create
dart run flutter_launcher_icons:main
```

---

## 🔐 توجه: اطلاعات حساس

در `main.dart` مقادیر Supabase و در کامنت‌های آن توکن‌هایی وجود دارد. این مقادیر را در مخزن عمومی قرار ندهید و در صورت نشت، فوراً در پنل مربوطه باطل کنید.

---

## 📌 تنظیمات پروفایل

```jsonc
// تست حالت تقارن (پیشنهادی)
"profilePosition": "overlap"

// تست حالت روی بنر
"profilePosition": "overlay"

// تست حالت زیر بنر
"profilePosition": "after"
```

توجه: مقدار `profileAlignment` می‌تواند `"center"`، `"left"` یا `"right"` باشد.
