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
│   │   ├── repositories/          # ریپازیتوری‌ها (منبع واحد داده برای BLoC)
│   │   ├── error/                 # Exception و Failure
│   │   └── util/                  # ابزارهای پردازش داده
│   ├── di/                        # تزریق وابستگی (get_it)
│   │   ├── injection.dart
│   │   └── injection.config.dart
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
| `supabase_url` | string | ✅ | آدرس پروژه Supabase (جایگزین مقدار `main.dart` می‌شود) |
| `supabase_anon_key` | string | ✅ | کلید publishable ساپابیس (جایگزین مقدار `main.dart` می‌شود) |

> **چرا این دو ورودی اجباری هستند؟** این پروژه **multi-tenant** است و هر کاربر پروژه Supabase خودش را دارد. اگر خالی فرستاده شوند، GitHub خطای ۴۲۲ می‌دهد و ورک‌فلو اصلاً اجرا نمی‌شود — در غیر این صورت بیلد به Supabase پیش‌فرض داخل `main.dart` وصل می‌شد.
>
> با این حال، مرحله ۷ هنوز **fallback** دارد: اگر این مقادیر از طریق payload (با کلیدهای `supabase_url` / `supabase_anon_key`) ارسال شوند، استفاده می‌شوند.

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
| ۵ | **Prepare assets** | دانلود تصاویر (آیکن، اسپلش روشن/تاریک) — اگر URL خالی بود فایل ثابت ریپو نگه داشته می‌شود |
| ۶ | **Generate launcher icons** | ساخت آیکن لانچر با `flutter_launcher_icons` |
| ۶.۵ | **Generate splash screen** | ساخت اسپلش وب با `flutter_native_splash` |
| ۷ | **Inject Supabase config** | تزریق `supabase_url` و `supabase_anon_key` در `lib/main.dart` |
| ۸ | **Build Flutter Web** | `flutter build web --release` |
| ۹ | **Generate SEO files** | ساخت `index.html` سئو، JSON-LD و `manifest.json` (شامل keywords، screenshots و shortcuts) |
| ۱۰ | **Install SEO files** | دانلود **اختیاری** `robots.txt`، `sitemap.xml` و فایل تأیید گوگل |
| ۱۱ | **Validate build** | بررسی وجود فایل‌های کلیدی خروجی |
| ۱۲ | **Install rclone** | نصب ابزار همگام‌سازی |
| ۱۳ | **Deploy to object storage** | پاکسازی bucket و آپلود کامل `build/web` + **تأیید یک‌طرفه آپلود** |
| ۱۴ | **Deployment summary** | نمایش خلاصه |

### مرحله «Inject Supabase config»

این مرحله (که اضافه شده است) مقادیر `url` و `anonKey` را در `Supabase.initialize(...)` داخل `lib/main.dart` جایگزین می‌کند:

- اولویت: ورودی‌های `supabase_url` / `supabase_anon_key` → سپس کلیدهای داخل `payload` (`supabase_url` / `SUPABASE_URL` و `supabase_anon_key` / `SUPABASE_ANON_KEY`).
- اگر هیچ‌کدام ارسال نشود → مقادیر موجود در `main.dart` دست‌نخورده باقی می‌مانند (حالت fallback).
- اگر فقط یکی ارسال شود → فقط همان مورد جایگزین می‌شود.
- اگر مقدار شامل کوتیشن (`'`) باشد → خطا می‌دهد تا سینتکس Dart نشکند.
- کلید anon در لاگ‌ها ماسک می‌شود.

### مرحله «Prepare assets» — مقاومت در برابر مقادیر خالی

این مرحله طوری طراحی شده که **هیچ‌وقت بیلد کرش نکند**:

| حالت | رفتار |
|---|---|
| URL خالی یا `null` ارسال شود | ⏭️ دانلود انجام نمی‌شود و **فایل ثابت داخل ریپو** (`assets/image/...`) دست‌نخورده باقی می‌ماند |
| URL ارسال شود ولی غیرقابل دسترس باشد | ⚠️ فقط هشتدار داده می‌شود و فایل ثابت نگه داشته می‌شود — بیلد ادامه می‌یابد |
| URL معتبر باشد | ✅ ابتدا در یک فایل موقت (`mktemp`) دانلود و سپس با `mv` جایگزین می‌شود (atomic) |

> **چرا atomic؟** در نسخه قبلی `curl -o "$output"` مستقیماً روی فایل هدف می‌نوشت؛ اگر دانلود شکست می‌خورد، فایل معتبر موجود را **به ۰ بایت تبدیل** می‌کرد و باعث خرابی `flutter_launcher_icons` و `flutter_native_splash` می‌شد. الان فایل موقت اول دانلود می‌شود و فقط در صورت موفقیت جایگزین می‌شود.

فایل‌های ثابت داخل ریپو (که در `pubspec.yaml` هم به آن‌ها ارجاع شده):

| خروجی payload | فایل ثابت |
|---|---|
| `launcher_icon` | `assets/image/link_tm_luncher.png` |
| `splash_light` | `assets/image/logo_bg_tm_dark.png` |
| `splash_dark` | `assets/image/logo_bg_tm_light.png` |

> در صورت خالی بودن همه URLها، نصب بسته‌های SSL هم انجام نمی‌شود و مستقیماً از فایل‌های ثابت استفاده می‌شود.

### مرحله «Install SEO files» — دانلود اختیاری

- اگر `google_verification_url`، `robots_url` یا `sitemap_url` **خالی یا `null`** باشند → آن فایل دانلود و آپلود **نمی‌شود**.
- اگر دانلود شکست بخورد → فقط هشتدار داده می‌شود و بیلد متوقف نمی‌شود.

### مرحله «Deploy to object storage» — تأیید یک‌طرفه آپلود

سرور Arvan گاهی یک **خطای ۵۰۴ موقت** برمی‌گرداند و به‌جای پاسخ XML استاندارد S3 یک صفحه HTML خطا می‌فرستد. rclone نمی‌تواند آن HTML را parse کند و خطای عجیبی می‌دهد:

```
ERROR : favicon.png: Failed to copy: ... StatusCode: 504 ...
       XML syntax error on line 1: element <link> closed by </head>
```

برای مقابله با این حالت:

- تعداد retryها افزایش یافته است (`--retries 5`، `--retries-sleep 10s`، `--low-level-retries 20`) تا فایل در نهایت آپلود شود.
- بعد از آپلود، `rclone check --one-way --checksum` اجرا می‌شود: هر فایلی که در `build/web` وجود دارد باید **دقیقاً همان محتوا** را در bucket داشته باشد. اگر فایلی جا افتاده باشد، ورک‌فلو **fail** می‌شود تا یک استقرار ناقص به‌عنوان «موفق» گزارش نشود.

> **نکته:** در اجرای #۸۴ این خطا برای `favicon.png` رخ داد ولی چون `rclone copy` در نهایت exit 0 برگرداند، ورک‌فلو «succeeded» گزارش شد. با این تغییر، چنین حالتی باعث شکست واضح می‌شود.

### مرحله «Generate SEO files» — مصرف همه کلیدهای payload

هیچ کلید پارس‌شده‌ای بدون استفاده نمی‌ماند. ۲۴ کلید اصلی payload به این شکل مصرف می‌شوند (به‌علاوه کلیدهای Object Storage و Supabase):

| کلید payload | محل استفاده |
|---|---|
| `profile_id` | لاگ خلاصه انتشار |
| `display_name` | `<title>`، JSON-LD `name`، `manifest.name`/`short_name`، meta `author` |
| `brand_name` | fallback عنوان و `og:site_name`، نام shortcut |
| `job_title` | JSON-LD `jobTitle` |
| `description` | JSON-LD `description` و `manifest.shortcuts[].description` |
| `location` | JSON-LD `address.addressLocality` |
| `profile_url` | JSON-LD `url` |
| `seo_title` | `<title>` و `og:title` |
| `seo_description` | meta `description`، `og:description`، `manifest.description` |
| `canonical_url` | `<link rel="canonical">` و `og:url` |
| `theme_color` | meta `theme-color` و `manifest.theme_color` |
| `background_color` | `manifest.background_color` |
| `orientation` | `manifest.orientation` |
| `display` | `manifest.display` |
| `alternate_names` | JSON-LD `alternateName` |
| `search_terms` | `<meta name="keywords">` |
| `knows_about` | JSON-LD `knowsAbout` |
| `screenshots` | `manifest.screenshots` (۱۲۸۰×۷۲۰، `form_factor: wide`) |
| `launcher_icon` / `splash_light` / `splash_dark` | مرحله «Prepare assets» |
| `google_verification_url` / `robots_url` / `sitemap_url` | مرحله «Install SEO files» |
| `access_key` / `secret_key` / `bucket_endpoint` / `bucket_name` | مرحله «Deploy» — تنها فیلدهای **اجباری** |
| `supabase_url` / `supabase_anon_key` | ورودی‌های اجباری ورک‌فلو (و fallback از داخل payload) → مرحله «Inject Supabase config» |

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

## 🖼️ بخش بنر (`banners/`)

بنرها به‌صورت یک **کاروسل تمام عرض** با افکت «پیک» (peek) نمایش داده می‌شوند:

- `PageController(viewportFraction: 0.8)` — اسلاید جاری مرکز قرار نمی‌گیرد، بلکه کمی به چپ می‌رود تا اسلاید بعدی از لبه راست **نمایان (peek)** شود و مابقی آن بیرون از صفحه بماند.
- ارتفاع بنر با `_bannerHeight()` بر اساس عرض صفحه مقیاس می‌یابد: موبایل (≤450px) 260، تبلت (≤800px) 380، دسکتاپ (>800px) 500 پیکسل — عرض هیچ‌وقت محدود نمی‌شود.
- شکل کارت **پیل (pill)** با گوشه‌های ۲۸ درجه و **هاله نرم** به جای سایه سنگین است؛ برای جلوگیری از بریده شدن هاله، `clipBehavior: Clip.none` و ارتفاع اضافی در نظر گرفته شده است.
- تصاویر با `CachedNetworkImage` (در `widget_global/image_loader.dart`) روی دیسک کش می‌شوند، بنابراین با برگشت به عقب دوباره از اینترنت گرفته نمی‌شوند تا زمانی که صفحه رفرش شود. کش با `precacheImage` گرم می‌شود و اندازه‌گیری ابعاد تصویر نیز از همان پروایدر کش می‌خواند (نه از `NetworkImage` مستقل).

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
