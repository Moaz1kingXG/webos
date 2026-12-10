[readme_1.md](https://github.com/user-attachments/files/36182856/readme_1.md)
# NovaOS

**NovaOS** is a macOS-inspired desktop and mobile operating system for **CC:Tweaked (ComputerCraft 1.12.2)**, packaged with a graphical setup wizard, a dedicated Pocket Computer edition, and an integrated **App Store** powered by a catalog of 53 downloadable apps and games.

> **العربية:** يتوفر الشرح الكامل باللغة العربية في القسم الثاني من هذا الملف أدناه.

## Key Features

- **macOS-Inspired Desktop Environment**: Floating Dock with pinned apps, Launchpad (`Apps`), top menu bar with `Nova` menu, `Quick` Control Center, live clock (12h/24h & optional seconds), and traffic-light window controls (`x` close, `-` minimize, `+` maximize/restore).
- **Personalization & Themes**: Light and Dark modes, custom accent colors, multiple wallpaper styles (`bands`, `dots`, `lines`, `grid`), icon styles (`flat`, `tile`, classic), brightness slider, night-light tinting, and lock screen.
- **Multi-Language Support**: Built-in localization (`lang.lua`) for **English**, **Español**, **Français**, **Deutsch**, **Português**, and **Italiano**.
- **Pocket Computer Edition**: `startup.lua` automatically detects `pocket` devices and boots `/phone/os.lua` with a mobile-friendly launcher and 29 pocket apps and games.
- **External Monitor Support**: Switch display output between the computer terminal and an attached CC:Tweaked monitor directly from the Nova menu or Quick Control Center.
- **Integrated App Store & OTA Updates**: Browse and install extra applications and games directly from the repository (`store.db`), and update the OS from the latest **GitHub Release** while keeping your apps and settings.

## Installation (CC:Tweaked)

Make sure `http` is enabled in your CC:Tweaked config, then open a **Computer** or **Pocket Computer** (Advanced / Color recommended) and choose one of the two methods below:

### Method 1: Install via Pastebin (WebOS 4.3.1 → NovaOS 4.3.6)

1. Run the Pastebin installer in CraftOS (it reads directly from the repository and installs **WebOS 4.3.1**):

```lua
pastebin run ryds408d
```

2. Once installed, open **Settings** (or **App Store → Updates**) and click **Check for updates** → **Update now**. The updater automatically fetches the latest release from **GitHub Releases** and upgrades to **NovaOS 4.3.6** while keeping your apps and settings.

### Method 2: Direct Install via GitHub (`install.lua`)

Run directly in one step from the latest GitHub Release:

```lua
wget run https://github.com/<USER>/<REPO>/releases/latest/download/install.lua
```

Or download and run manually:

```lua
wget https://github.com/<USER>/<REPO>/releases/latest/download/install.lua install.lua
install
```

Then follow the **NovaOS Setup** wizard:
1. Select your language and review the welcome screen.
2. Accept the license terms (`F8`).
3. Choose the components to install and confirm the target drive (any existing `startup.lua` is automatically backed up to `startup.lua.bak`).
4. Wait for installation to finish and reboot into NovaOS.

## Repository Structure

```text
webos/
├── install.lua        # Self-extracting GUI installer & OS bundle (v4.3.6, 63 embedded files)
├── store.db           # App Store catalog database (53 apps & games)
├── store_apps.zip     # Archive of all 53 App Store Lua packages
├── store_apps/        # Extracted App Store .lua files (required for live in-game downloads)
└── version.txt        # Optional fallback version string (4.3.6)
```

> **Note for Repository Setup:** Extract `store_apps.zip` into the `store_apps/` directory at the root of the `main` branch so the in-game App Store can download `store_apps/<id>.lua` directly, and publish `install.lua` as a **GitHub Release** asset so **Check for updates** fetches the latest release automatically.

## Built-in Applications

### Desktop (`apps/`)

| Category | Included Apps |
| :--- | :--- |
| **Core & Productivity** | File Explorer (`explorer`), Edge Browser (`browser`), Notepad (`notepad`), Calculator (`calc`), Clock (`clock`), Terminal (`cmd`), Task Manager (`taskman`), Settings (`settings`), App Store (`store`) |
| **Communication & Media** | Messenger (`messenger`), Call (`call`), Camera (`camera`) |
| **Built-in Games** | Games Hub (`games`), 2048 (`game2048`), Minesweeper (`minesweeper`), Snake (`snake`), Tetris (`tetris`), Breakout (`breakout`), Flappy (`flappy`), Tic-Tac-Toe (`ttt`), Simon (`simon`), 15 Puzzle (`puzzle15`), Dodge (`dodge`), Catch (`catch`), Reversi (`reversi`), Reversi MP (`reversimp`) |

### Pocket Edition (`phone/apps/`)

Includes a dedicated mobile launcher (`phone/os.lua`) with **Files**, **Browser**, **Calendar**, **Clock**, **Contacts**, **Messages**, **Music**, **Gallery**, **Weather**, **Flashlight**, **Paint**, **Radio**, **Timer**, **Settings**, **App Store**, and 14 pocket games (`breakout`, `flappy`, `g2048`, `memory`, `mines`, `pong`, `snake`, `tetris`, `ttt`, `dice`, `simon`, `puzzle15`, `dodge`, `catch`).

## App Store Catalog (`store.db`)

The `store.db` catalog provides **53** additional packages (**26 Apps** and **27 Games**) inside `store_apps.zip`:

### Apps (26)

| App | ID | Description |
| :--- | :--- | :--- |
| **Alarm** | `alarm` | Alarm clock |
| **Budget** | `budget` | Expense and budget tracker |
| **Calendar** | `calendar` | Monthly calendar view |
| **Calculator Pro** | `scicalc` | Scientific calculator |
| **Converter** | `converter` | Unit and currency converter |
| **Devices** | `devices` | Connected peripherals manager |
| **Disk Usage** | `diskuse` | Storage usage analyzer |
| **Events** | `events` | Upcoming events planner |
| **Flashcards** | `flashcards` | Study flashcards app |
| **Habits** | `habits` | Daily habit tracker |
| **Journal** | `journal` | Daily personal journal |
| **Media Center** | `mediacenter` | Fullscreen media hub |
| **Media Player** | `media` | Audio and playlist player |
| **Messages** | `messages` | Simple broadcast chat |
| **Paint** | `paint` | Pixel drawing and sketching app |
| **Passwords** | `passgen` | Random password generator |
| **Photos** | `photos` | Image viewer |
| **Piano** | `piano` | Playable note keyboard |
| **Quiz** | `quiz` | Trivia quiz app |
| **Redstone** | `redstone` | Redstone signal controller |
| **Snipping Tool** | `snip` | Screen capture utility |
| **Sticky Notes** | `sticky` | Quick desktop sticky notes |
| **Stopwatch** | `stopwatch` | Precision stopwatch and laps |
| **System Info** | `sysinfo` | Hardware and OS information |
| **To Do** | `todo` | Simple task checklist |
| **WordPad** | `wordpad` | Rich text document editor |

### Games (27)

| Game | ID | Description |
| :--- | :--- | :--- |
| **Blackjack** | `blackjack` | Classic 21 card game |
| **Coin Miner** | `clicker` | Idle coin clicker game |
| **Connect4** | `connect4` | Classic 4-in-a-row strategy |
| **Dino Run** | `dino` | Endless runner game |
| **FreeCell** | `freecell` | Classic FreeCell solitaire |
| **Hangman** | `hangman` | Classic word guessing game |
| **Invaders** | `spaceinv` | Retro space shooter |
| **Life** | `life` | Conway's Game of Life |
| **Lights Out** | `lightsout` | Logic grid puzzle |
| **Mastermind** | `mastermind` | Code-breaking logic game |
| **Maze** | `maze` | Procedural maze runner |
| **Memory** | `memory` | Card matching memory game |
| **Pong** | `pong` | Classic arcade paddle game |
| **Racing** | `racing` | Top-down arcade racing |
| **Rock Paper Scissors** | `rps` | Multiplayer RPS game |
| **Slots** | `slots` | Arcade slot machine |
| **Soccer** | `soccer` | 2D arcade soccer match |
| **Sokoban** | `sokoban` | Box-pushing puzzle game |
| **Solitaire** | `solitaire` | Klondike card solitaire |
| **Spider** | `spider` | Spider card solitaire |
| **Sudoku** | `sudoku` | 9x9 number logic puzzle |
| **Tic-Tac-Toe MP** | `tttmp` | Multiplayer Tic-Tac-Toe |
| **Tron** | `tron` | Lightcycle arena game |
| **Typing Test** | `typing` | WPM typing speed test |
| **Whack-a-Mole** | `whack` | Fast reaction arcade game |
| **Wordle** | `wordle` | 5-letter word guessing game |
| **Wordle Race** | `wordlemp` | Multiplayer Wordle race |

## Releasing Updates

1. Update `WEBOS_VERSION` at the top of `install.lua`.
2. Publish a new **GitHub Release** with the version tag (e.g. `4.3.6`) and attach `install.lua` as a release asset.
3. Update `store.db` and `store_apps/` if adding or bumping Store packages (`ver`).

---

# NovaOS (النسخة العربية)

نظام **NovaOS** هو نظام تشغيل مستوحى من macOS لأجهزة الكمبيوتر والهواتف داخل **CC:Tweaked (ComputerCraft 1.12.2)**، يأتي مع معالج تثبيت رسومي، وإصدار مخصص لأجهزة **Pocket Computer**، بالإضافة إلى **متجر تطبيقات (App Store)** مدمج يضم 53 تطبيقاً ولعبة قابلة للتنزيل.

## المميزات الرئيسية

- **واجهة سطح مكتب مستوحاة من macOS**: شريط Dock عائم للتطبيقات المثبتة، وقائمة تطبيقات (`Apps`)، وشريط علوي يحتوي على قائمة `Nova` ومركز التحكم السريع `Quick` وساعة حية (نظام 12/24 ساعة مع خيار الثواني)، وأزرار نوافذ (`x` إغلاق، `-` تصغير، `+` تكبير/استعادة).
- **التخصيص والثيمات**: دعم الوضع الفاتح والداكن، ألوان تمييز متعددة، أنماط خلفيات (`bands`, `dots`, `lines`, `grid`)، أنماط أيقونات (`flat`, `tile`, عادي)، شريط للتحكم في السطوع، والوضع الليلي، وشاشة قفل.
- **دعم تعدد اللغات**: ترجمة مدمجة (`lang.lua`) تشمل **English** و**Español** و**Français** و**Deutsch** و**Português** و**Italiano**.
- **إصدار الهاتف (Pocket Computer)**: يقوم `startup.lua` تلقائياً باكتشاف أجهزة `pocket` وتشغيل `/phone/os.lua` مع واجهة هاتف مخصصة و29 تطبيقاً ولعبة.
- **دعم الشاشات الخارجية (Monitor)**: إمكانية تحويل العرض بين شاشة الكمبيوتر والشاشة الخارجية المتصلة مباشرة من قائمة Nova أو مركز التحكم السريع.
- **متجر تطبيقات وتحديثات تلقائية**: تصفح وتثبيت تطبيقات وألعاب إضافية مباشرة من المستودع عبر `store.db`، مع تحديث النظام من أحدث إصدار في **GitHub Releases** مع الحفاظ على تطبيقاتك وإعداداتك.

## طريقة التثبيت (CC:Tweaked)

تأكد من تفعيل `http` في إعدادات CC:Tweaked، ثم افتح جهاز **Computer** أو **Pocket Computer** (يُفضل Advanced / Color) واختر إحدى الطريقتين التاليتين:

### الطريقة الأولى: التثبيت عبر Pastebin (من WebOS 4.3.1 إلى NovaOS 4.3.6)

1. نفّذ الأمر التالي في CraftOS (يقرأ مباشرة من المستودع ويثبّت إصدار **WebOS 4.3.1**):

```lua
pastebin run ryds408d
```

2. بعد اكتمال التثبيت، افتح **الإعدادات (Settings)** (أو **App Store → Updates**) واضغط على **Check for updates** ثم **Update now**. يقوم المحدّث بسحب أحدث إصدار من **الإصدارات (GitHub Releases)** تلقائياً والترقية إلى **NovaOS 4.3.6** مع الحفاظ على تطبيقاتك وإعداداتك.

### الطريقة الثانية: التثبيت المباشر من GitHub (`install.lua`)

للتثبيت المباشر من أحدث إصدار في Releases في خطوة واحدة:

```lua
wget run https://github.com/<USER>/<REPO>/releases/latest/download/install.lua
```

أو تحميل المثبّت وتشغيله يدوياً:

```lua
wget https://github.com/<USER>/<REPO>/releases/latest/download/install.lua install.lua
install
```

ثم اتبع خطوات معالج **NovaOS Setup**:
1. اختر اللغة وراجع شاشة الترحيب.
2. وافق على شروط الترخيص بالضغط على `F8`.
3. حدد المكونات المطلوب تثبيتها وأكّد القرص المستهدف (يتم حفظ نسخة احتياطية من أي `startup.lua` موجود باسم `startup.lua.bak`).
4. انتظر انتهاء التثبيت وإعادة تشغيل الجهاز للدخول إلى NovaOS.

## هيكل المستودع على GitHub

```text
webos/
├── install.lua        # المثبّت الرسومي وحزمة النظام الكاملة (v4.3.6، 63 ملفاً مدمجاً)
├── store.db           # قاعدة بيانات متجر التطبيقات (53 تطبيقاً ولعبة)
├── store_apps.zip     # أرشيف يضم جميع ملفات تطبيقات المتجر الـ 53
├── store_apps/        # مجلد ملفات .lua بعد فك الضغط (مطلوب للتحميل المباشر داخل اللعبة)
└── version.txt        # ملف اختياري برقم الإصدار (4.3.6)
```

> **ملاحظة لإعداد المستودع:** فك ضغط `store_apps.zip` داخل مجلد `store_apps/` في المسار الرئيسي لفرع `main` ليتمكن المتجر من تنزيل `store_apps/<id>.lua` مباشرة، وارفع ملف `install.lua` ضمن أصول **GitHub Release** حتى يعمل التحديث التلقائي من أحدث إصدار.

## التطبيقات المدمجة

### سطح المكتب (`apps/`)

| الفئة | التطبيقات المدمجة |
| :--- | :--- |
| **الأساسية والإنتاجية** | مستكشف الملفات (`explorer`)، متصفح Edge (`browser`)، المفكرة (`notepad`)، الآلة الحاسبة (`calc`)، الساعة (`clock`)، الطرفية (`cmd`)، مدير المهام (`taskman`)، الإعدادات (`settings`)، متجر التطبيقات (`store`) |
| **التواصل والوسائط** | المراسلة (`messenger`)، المكالمات (`call`)، الكاميرا (`camera`) |
| **الألعاب المدمجة** | مركز الألعاب (`games`)، `game2048`، `minesweeper`، `snake`، `tetris`، `breakout`، `flappy`، `ttt`، `simon`، `puzzle15`، `dodge`، `catch`، `reversi`، `reversimp` |

### نسخة الهاتف (`phone/apps/`)

تعمل عبر واجهة `/phone/os.lua` وتضم: الملفات (`files`)، المتصفح (`browser`)، التقويم (`calendar`)، الساعة (`clock`)، جهات الاتصال (`contacts`)، الرسائل (`messages`)، الموسيقى (`music`)، المعرض (`gallery`)، الطقس (`weather`)، الكشاف (`flashlight`)، الرسام (`paint`)، الراديو (`radio`)، المؤقت (`timer`)، الإعدادات (`settings`)، المتجر (`store`)، بالإضافة إلى 14 لعبة هاتف.

## دليل متجر التطبيقات (`store.db`)

يحتوي المتجر على **53** حزمة إضافية داخل `store_apps.zip` موزعة على **26 تطبيقاً** و**27 لعبة**:

- **التطبيقات (26)**: `alarm`, `budget`, `calendar`, `scicalc`, `converter`, `devices`, `diskuse`, `events`, `flashcards`, `habits`, `journal`, `mediacenter`, `media`, `messages`, `paint`, `passgen`, `photos`, `piano`, `quiz`, `redstone`, `snip`, `sticky`, `stopwatch`, `sysinfo`, `todo`, `wordpad`.
- **الألعاب (27)**: `blackjack`, `clicker`, `connect4`, `dino`, `freecell`, `hangman`, `spaceinv`, `life`, `lightsout`, `mastermind`, `maze`, `memory`, `pong`, `racing`, `rps`, `slots`, `soccer`, `sokoban`, `solitaire`, `spider`, `sudoku`, `tttmp`, `tron`, `typing`, `whack`, `wordle`, `wordlemp`.

## نشر التحديثات الجديدة

1. حدّث قيمة `WEBOS_VERSION` في أعلى ملف `install.lua`.
2. أنشئ إصداراً جديداً في **GitHub Releases** برقم الإصدار (مثل `4.3.6`) وأرفق معه ملف `install.lua`.
3. حدّث `store.db` ومجلد `store_apps/` عند إضافة تطبيقات جديدة أو ترقية رقم إصدارها (`ver`).
