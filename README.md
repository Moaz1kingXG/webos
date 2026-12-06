[README.md](https://github.com/user-attachments/files/35951141/README.md)
<div align="center">

# 🪟 WebOS

**A Windows 11 style desktop operating system for ComputerCraft (CC:Tweaked) and CraftOS-PC**

**نظام تشغيل بشكل ويندوز 11 لـ ComputerCraft (CC:Tweaked) و CraftOS-PC**

[English](#-english) · [العربية](#-العربية)

![version](https://img.shields.io/badge/version-4.3.2-blue) ![platform](https://img.shields.io/badge/CC%3ATweaked-1.12.2-green) ![store](https://img.shields.io/badge/App%20Store-built--in-orange)

</div>

---

<a name="-english"></a>

# 🇬🇧 English

## ✨ Features

- **Desktop** with draggable windows, taskbar, Start menu, quick settings, light/dark theme.
- **Built-in apps**: File Explorer, Notepad, WordPad, Paint, Calculator, Media Player, Browser, Calendar, To Do, Photos, Task Manager, Terminal and more.
- **40 games** (including multiplayer ones) such as Tetris, Snake, 2048, Wordle, Minesweeper, Solitaire and Pong.
- **Phone OS** for pocket computers.
- **App Store** (Microsoft Store style): browse Apps and Games, search, install, update and remove apps with one click.
- **Community apps**: anyone can submit an app, and the owner reviews it before it appears in the store.
- **Online updates**: the system checks GitHub Releases and updates itself without touching your settings or installed apps.

## 📦 Requirements

- ComputerCraft: Tweaked 1.12.2 (or later) or **CraftOS-PC**.
- **HTTP API enabled** (needed for installing, the store and updates).
- Allowed domains: `pastebin.com`, `github.com`, `githubusercontent.com`, `api.github.com`, and `ntfy.sh` (only for app submissions).

## 🚀 Installation

On a computer, run:

```
pastebin run ryds408d
```

This downloads the full installer from this repository and starts the setup wizard. Choose the components you want, wait for the installation to finish, and the computer reboots into WebOS.

> The installer file is large, so the Pastebin script is only a tiny downloader. The real installer always comes from this repository.

## 🛍️ App Store

Open **App Store** from the Start menu.

| Tab | What it does |
| --- | --- |
| **Home** | Featured app and the newest apps. |
| **Apps / Games** | Browse by type. |
| **Library** | Everything you installed, with Update and Open buttons. |
| **Updates** | Check for and install WebOS updates. |
| **Settings** | Repository, token and inbox settings (for the owner). |

- Use the **search box** to find apps by name, description or author.
- Click **Get** to install, **Open** to run, **Update** when a new version is available.
- Apps are downloaded from Pastebin and listed in `store.db` in this repository.

> ⚠️ Store apps run with full access to the computer. Install only apps you trust.

## 📤 Submit your own app

1. Write your app as a normal Lua program (see below) and save it as a `.lua` file.
2. In the store press **Submit**, choose your file, then enter an id, name, type (`app` or `game`), description and author.
3. The app is uploaded to Pastebin and the request goes to the store owner.
4. After the owner approves it, everyone sees it in the store.

To publish a new version of your app, submit it again with the **same id**. The version number goes up and users get an **Update** button.

### Writing an app

An app is just a Lua program that draws with the `term` API and reads events:

```lua
local W, H = term.getSize()
term.setBackgroundColor(colors.white)
term.setTextColor(colors.black)
term.clear()
term.setCursorPos(2, 2)
term.write("Hello from my app!")

while true do
  local e, a, b, c = os.pullEvent()
  if e == "mouse_click" then
    -- a = button, b = x, c = y
  elseif e == "key" then
    -- a = key code
  end
end
```

Tips: use `term.getSize()` and handle `term_resize`, because apps run inside resizable windows.

## 🔄 Updating WebOS

Open **App Store → Updates → Check for updates**. If a newer release exists, press **Update now**, then **Restart now**. Your settings and store apps are kept.

## 🧑‍💻 For the maintainer

<details>
<summary>Releasing a new version</summary>

1. Change `WEBOS_VERSION` at the top of `install.lua`.
2. Upload `install.lua` (and `version.txt` with the same number) to this repository.
3. Create a **GitHub Release**: the tag is the version number (for example `4.3.2`), and attach `install.lua` as a release file.
4. Devices see the new version in **Updates**.

</details>

<details>
<summary>Setting up the store owner computer</summary>

1. Create a fine-grained GitHub token for this repository only, with **Contents: Read and write**.
2. In the store open **Settings** and fill in GitHub user, Repository, Branch and the token.
3. Set **Inbox topic (ntfy)** to a long random name. After the first publish, every device learns it automatically and submissions arrive in that inbox.
4. Press **Review** to see pending submissions, check the code (**View code**), then **Approve & publish** or **Reject**.

Never put your token on computers that belong to other people.

</details>

### Repository files

| File | Purpose |
| --- | --- |
| `install.lua` | Full installer and updater source. |
| `version.txt` | Version number (used as a fallback). |
| `store.db` | The store catalog (created automatically). |
| `index.html` | Placeholder page for GitHub Pages. |

---

<a name="-العربية"></a>

<div dir="rtl" align="right">

# 🇪🇬 العربية

## ✨ المميزات

- **سطح مكتب** بنوافذ قابلة للتحريك، وشريط مهام، وقائمة Start، وإعدادات سريعة، ووضع فاتح وداكن.
- **تطبيقات جاهزة**: مستكشف الملفات، Notepad، WordPad، Paint، آلة حاسبة، مشغل وسائط، متصفح، تقويم، قائمة مهام، صور، مدير مهام، Terminal وغيرها.
- **40 لعبة** (منها ألعاب جماعية) مثل Tetris وSnake و2048 وWordle وMinesweeper وSolitaire وPong.
- **نظام موبايل** للكمبيوتر الجيب (Pocket Computer).
- **متجر تطبيقات** بشكل Microsoft Store: تصفح التطبيقات والألعاب، بحث، تثبيت وتحديث وحذف بضغطة واحدة.
- **تطبيقات المجتمع**: أي شخص يقدر يقدّم تطبيق، والمالك بيراجعه قبل ما يظهر في المتجر.
- **تحديث أونلاين**: النظام بيفحص GitHub Releases ويحدّث نفسه من غير ما يمس إعداداتك أو تطبيقاتك.

## 📦 المتطلبات

- ComputerCraft: Tweaked نسخة 1.12.2 أو أحدث، أو **CraftOS-PC**.
- **تفعيل HTTP API** (مطلوب للتثبيت والمتجر والتحديث).
- لازم المواقع دي تكون مسموحة: `pastebin.com` و`github.com` و`githubusercontent.com` و`api.github.com`، وكمان `ntfy.sh` (لإرسال التطبيقات فقط).

## 🚀 التثبيت

على أي كمبيوتر اكتب:

```
pastebin run ryds408d
```

ده بينزّل ملف التثبيت الكامل من الـ repo ده ويفتح معالج التثبيت. اختار المكونات اللي عاوزها، واستنى لحد ما يخلّص، والكمبيوتر هيعمل ريستارت على WebOS.

> ملف التثبيت كبير، فالسكريبت على Pastebin مجرد محمّل صغير. ملف التثبيت الحقيقي بييجي دايمًا من الـ repo.

## 🛍️ متجر التطبيقات

افتح **App Store** من قائمة Start.

| التاب | وظيفته |
| --- | --- |
| **Home** | التطبيق المميز وأحدث التطبيقات. |
| **Apps / Games** | تصفح حسب النوع. |
| **Library** | كل اللي نزّلته، مع أزرار Update و Open. |
| **Updates** | فحص وتثبيت تحديثات WebOS. |
| **Settings** | إعدادات الـ repo والتوكن والصندوق (للمالك). |

- استخدم **مربع البحث** للبحث بالاسم أو الوصف أو المؤلف.
- اضغط **Get** للتثبيت، و**Open** للتشغيل، و**Update** لما يكون فيه إصدار أحدث.
- التطبيقات بتتنزّل من Pastebin، وقايمتها موجودة في `store.db` في الـ repo.

> ⚠️ تطبيقات المتجر بتشتغل بصلاحيات كاملة على الكمبيوتر. نزّل بس اللي تثق فيه.

## 📤 قدّم تطبيقك

1. اكتب تطبيقك كبرنامج Lua عادي (شوف المثال تحت) واحفظه كملف `.lua`.
2. في المتجر اضغط **Submit**، واختار الملف، واكتب الـ id والاسم والنوع (`app` أو `game`) والوصف واسم المؤلف.
3. التطبيق بيترفع على Pastebin، والطلب بيوصل لمالك المتجر.
4. بعد موافقة المالك، التطبيق يظهر للجميع في المتجر.

لنشر نسخة جديدة من تطبيقك، قدّمه تاني بنفس الـ **id**. رقم الإصدار بيزيد، وبيظهر للمستخدمين زر **Update**.

### كتابة تطبيق

التطبيق مجرد برنامج Lua بيرسم باستخدام `term` ويقرا الأحداث:

```lua
local W, H = term.getSize()
term.setBackgroundColor(colors.white)
term.setTextColor(colors.black)
term.clear()
term.setCursorPos(2, 2)
term.write("Hello from my app!")

while true do
  local e, a, b, c = os.pullEvent()
  if e == "mouse_click" then
    -- a = الزر، b = x، c = y
  elseif e == "key" then
    -- a = كود المفتاح
  end
end
```

نصيحة: استخدم `term.getSize()` وتعامل مع حدث `term_resize`، لأن التطبيقات بتشتغل جوه نوافذ بتتغير أحجامها.

## 🔄 تحديث WebOS

افتح **App Store ← Updates ← Check for updates**. لو فيه إصدار أحدث اضغط **Update now** وبعدها **Restart now**. إعداداتك وتطبيقات المتجر بتفضل زي ما هي.

## 🧑‍💻 للمالك (Maintainer)

<details>
<summary>إصدار نسخة جديدة</summary>

1. غيّر `WEBOS_VERSION` في أول `install.lua`.
2. ارفع `install.lua` (و`version.txt` بنفس الرقم) على الـ repo.
3. اعمل **GitHub Release**: الـ tag هو رقم الإصدار (مثلًا `4.3.2`)، وارفق `install.lua` كملف في الـ Release.
4. الأجهزة هتشوف النسخة الجديدة في **Updates**.

</details>

<details>
<summary>إعداد كمبيوتر المالك</summary>

1. اعمل GitHub token من النوع fine-grained للـ repo ده بس، بصلاحية **Contents: Read and write**.
2. في المتجر افتح **Settings** واملا GitHub user و Repository و Branch والتوكن.
3. اكتب في **Inbox topic (ntfy)** اسم عشوائي طويل. بعد أول نشر، كل الأجهزة بتعرفه لوحدها، والطلبات بتوصل للصندوق ده.
4. اضغط **Review** لتشوف الطلبات المعلقة، وراجع الكود (**View code**)، وبعدين **Approve & publish** أو **Reject**.

ما تحطش التوكن أبدًا على أجهزة بتاعة ناس تانية.

</details>

### ملفات الـ repo

| الملف | وظيفته |
| --- | --- |
| `install.lua` | ملف التثبيت والتحديث الكامل. |
| `version.txt` | رقم الإصدار (احتياطي). |
| `store.db` | كتالوج المتجر (بيتعمل تلقائيًا). |
| `index.html` | صفحة بسيطة لـ GitHub Pages. |

</div>

---

<div align="center">

Made with ❤️ by [Moaz1kingXG](https://github.com/Moaz1kingXG)

</div>
