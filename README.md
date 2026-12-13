[Readme.md](https://github.com/user-attachments/files/36294808/Readme.md)
# NovaOS for CC:Tweaked (1.12.2)

[English](#english) | [العربية](#arabic)

---

&lt;a name=&quot;english&quot;&gt;&lt;/a&gt;
## English

A **macOS-inspired desktop environment** and **iOS 27-style Pocket Computer OS (NovaPhone)** for **CC:Tweaked (Minecraft 1.12.2)**.

- **Version:** `4.3.8`
- **Repository:** `Moaz1kingXG/webos`
- **Site:** `https://moaz1kingxg.github.io/webos`

### Features

- **NovaOS Desktop (macOS-style, `/webos_desktop.lua`):**
  - Top macOS-style menu bar, floating bottom Dock, left traffic-light window controls, Light/Dark themes, lock screen, and external monitor support.
  - **Drag & Drop App Moving:** Drag apps freely across the Desktop or reorder/pin them directly on the Dock (`settings.deskPos` & `settings.pins`).
  - **Dark Mode Game Color Fix:** Built-in games (**Reversi**, **Reversi MP**, **Sudoku**, **Blackjack**, **Mines**, **Wordle**, and card games) preserve their true piece and card colors when Dark Mode is enabled.
- **NovaPhone — iOS 27 Liquid Glass (`/phone/os.lua`):**
  - **Liquid Glass UI & Dynamic Island 2.0:** Live Dynamic Island status pill for alerts, active audio/calls, and Focus modes, plus an **iOS 27 Control Center**.
  - **iOS Lock Screen & Home Screen:** Date above the large iOS clock, notification cards, bottom Torch & Camera quick buttons, a Smart Stack Weather & Clock widget, paginated App Grid, floating iOS Dock, and Home Indicator bar.
  - **Upgraded Apps:** Enhanced **Weather** (hourly + 5-day forecast, humidity, wind), **Clock** (orange iOS styling, Stopwatch Laps, Timer presets), and **Calculator** (iOS operator styling + clickable History).
- **Modern Messenger (`apps/messenger.lua`):**
  - Two-pane chat UI with conversation sidebar (`# All Chat` broadcast + direct Phone/PC threads), unread badges, and chat bubbles.
  - Direct two-way messaging between NovaOS Desktop and NovaPhone (`phone/apps/messages.lua`) over Rednet (`webos-sms` & `webos-chat`), with background saving (`/.webos_messenger`).
- **App Store & Updates (`apps/store.lua`, `phone/apps/store.lua`):**
  - Browse, install, update, and submit apps/games, plus built-in NovaOS system updates (`version.txt` + `install.lua`).
  - 1–5 star ratings, average score badges, and user comments saved locally (`/.webos_store_reviews`) and synced via `store.db` or `ntfy.sh` (works even without a GitHub token).
- **Global Account System (`Sign up` / `Sign in` / `Sign out`):**
  - Password-protected accounts stored hashed in `/.webos_accounts` and synced across devices via `ntfy.sh` (and `store.db` when configured) to prevent duplicate usernames.

### Installation (CC:Tweaked 1.12.2)

1. Ensure **HTTP API** is enabled in your CC:Tweaked config.
2. **Option A — Latest Release from GitHub:**
   ```lua
   wget https://github.com/Moaz1kingXG/webos/releases/latest/download/install.lua install.lua
   install
   ```
3. **Option B — Quick Install via Pastebin (`v4.3.1` + Auto-Update):**
   ```lua
   pastebin run ryds408d
   ```
   After installing, open **Store** → **Updates** → **Check for updates** → **Update now** to upgrade directly to the latest release.
4. Follow the setup wizard and reboot when prompted.

### Uninstalling

NovaOS backs up `/startup.lua` to `/startup.lua.bak`. Delete `/apps`, `/phone`, `/webos_desktop.lua`, and rename `/startup.lua.bak` back to `/startup.lua`.

---

&lt;a name=&quot;arabic&quot;&gt;&lt;/a&gt;
## العربية

نظام تشغيل **NovaOS** بواجهة مستوحاة من **macOS** لأجهزة الكمبيوتر، ونظام **NovaPhone** بواجهة **iOS 27 (Liquid Glass)** لأجهزة **Pocket Computer** في مود **CC:Tweaked (ماينكرفت 1.12.2)**.

- **الإصدار:** `4.3.7`
- **المستودع:** `Moaz1kingXG/webos`
- **الموقع:** `https://moaz1kingxg.github.io/webos`

### المميزات

- **سطح المكتب NovaOS (بشكل macOS — `/webos_desktop.lua`):**
  - شريط علوي، وDock عائم في الأسفل، وأزرار النوافذ اليسرى، ووضع فاتح/داكن، وشاشة قفل، ودعم الشاشات الخارجية.
  - **تحريك وترتيب التطبيقات بالسحب:** سحب التطبيقات بحرية على سطح المكتب أو ترتيبها وتثبيتها على الـ Dock مباشرة.
  - **إصلاح ألوان الألعاب في الوضع الداكن:** الحفاظ على الألوان الحقيقية للقطع والبطاقات في الألعاب (مثل **Reversi** و**Sudoku** و**Blackjack** و**Mines**) عند تفعيل الوضع الداكن.
- **هاتف NovaPhone — واجهة iOS 27 Liquid Glass (`/phone/os.lua`):**
  - **تصميم Liquid Glass وDynamic Island 2.0:** كبسولة علوية تفاعلية للإشعارات والموسيقى والمكالمات وأوضاع Focus، مع **Control Center iOS 27**.
  - **شاشة قفل ورئيسية بأسلوب iPhone:** التاريخ فوق الساعة الكبيرة، بطاقات الإشعارات، أزرار الكشاف والكاميرا السريعة، ويدجت Smart Stack للطقس والساعة، وصفحات التطبيقات، والـ Dock العائم، وشريط Home Bar السفلي.
  - **تطبيقات محدّثة:** تطوير تطبيق **الطقس** (توقعات بالساعة و5 أيام)، وتطبيق **الساعة** (Laps للـ Stopwatch وأزرار سريعة للـ Timer)، وتطبيق **الحاسبة** (ألوان iOS وسجل عمليات تفاعلي).
- **تطبيق Messenger الحديث (`apps/messenger.lua`):**
  - واجهة محادثات بقائمة جانبية وفقاعات رسائل وإشعارات غير مقروءة، مع إرسال واستقبال مباشر بين الكمبيوتر والهاتف (**NovaPhone**) عبر Rednet.
- **متجر التطبيقات والتحديثات (`apps/store.lua` و`phone/apps/store.lua`):**
  - تصفح وتثبيت وتحديث وإرسال التطبيقات والألعاب، مع تقييمات من 1 إلى 5 نجوم وتعليقات ومزامنة عبر `store.db` أو `ntfy.sh`.
- **نظام الحسابات العالمي (`Sign up` / `Sign in` / `Sign out`):**
  - حسابات محمية بكلمة مرور مشفّرة ومزامنة عبر `ntfy.sh` لمنع تكرار الأسماء.

### التثبيت (CC:Tweaked 1.12.2)

1. تأكد من تفعيل **HTTP API** في إعدادات CC:Tweaked.
2. **الطريقة الأولى — تنزيل أحدث إصدار مباشرة من GitHub:**
   ```lua
   wget https://github.com/Moaz1kingXG/webos/releases/latest/download/install.lua install.lua
   install
   ```
3. **الطريقة الثانية — التثبيت السريع عبر Pastebin (إصدار `4.3.1` ثم التحديث التلقائي):**
   ```lua
   pastebin run ryds408d
   ```
   بعد التثبيت، افتح **Store** ← **Updates** ← **Check for updates** ← **Update now** للترقية فوراً إلى أحدث إصدار.
4. أكمل خطوات التثبيت وأعد تشغيل الجهاز عند الطلب.

### إزالة النظام

يحفظ NovaOS نسخة احتياطية من `/startup.lua` باسم `/startup.lua.bak`. للإزالة، احذف `/apps` و`/phone` و`/webos_desktop.lua` وأعد تسمية `/startup.lua.bak` إلى `/startup.lua`.
