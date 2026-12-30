<p align="center"><img src="docs/banner.png" alt="ventoy-black-theme: a dark boot menu for your Ventoy USB stick" width="100%"></p>

<p align="center"><a href="#english">🇬🇧 English</a> · <a href="#russian">🇷🇺 Русский</a></p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-a99be0?style=flat-square&amp;labelColor=231b4a" alt="License: MIT"></a>
  <img src="docs/badges/ventoy.svg" alt="Tested with Ventoy 1.1.19">
  <img src="docs/badges/boot.svg" alt="BIOS and UEFI">
  <img src="docs/badges/systems.svg" alt="Installers for Linux and Windows">
</p>

<a id="contents"></a>

## 📖 Contents · Содержание

| 🇬🇧 English | 🇷🇺 Русский |
| --- | --- |
| [🐧 Install on Linux](#en-linux) | [🐧 Установка в Linux](#ru-linux) |
| [🪟 Install on Windows](#en-windows) | [🪟 Установка в Windows](#ru-windows) |
| [✋ Install by hand](#en-hand) | [✋ Установка вручную](#ru-hand) |
| [🔍 What changes on the stick](#en-changes) | [🔍 Что меняется на флешке](#ru-changes) |
| [🎨 Your own theme](#en-own) | [🎨 Своя тема](#ru-own) |
| [🧪 What is tested](#en-tested) | [🧪 Что проверено](#ru-tested) |
| [🧹 Remove](#en-remove) | [🧹 Удалить](#ru-remove) |
| [📄 License](#en-license) | [📄 Лицензия](#ru-license) |

<a id="english"></a>

# 💽 ventoy-black-theme

A dark theme for the boot menu of [Ventoy](https://www.ventoy.net), with installers that find the stick and keep your other Ventoy settings.

<p align="center"><img src="docs/menu.png" alt="The Ventoy menu with the theme: a list of ISO files in a rounded frame, the selected line is violet" width="100%"><br><sub>The real Ventoy 1.1.19 menu at 1920×1080, UEFI. The ISO names are examples</sub></p>

The menu uses 1920×1080 if the screen can show it, otherwise 1024×768:

<p align="center"><img src="docs/menu-1024x768.png" alt="The same menu at 1024×768" width="60%"></p>

<a id="en-linux"></a>
## 🐧 Install on Linux

Plug in a stick that already has Ventoy, download this repo and run:

```sh
./apply-ventoy-theme.sh
```

<p align="center"><img src="docs/terminal.png" alt="Terminal: the script finds two sticks, asks for a number and installs the theme" width="80%"></p>

It needs `python3`, `lsblk` and `udisksctl`; most desktops have them. Do not use `sudo`.

| Command | What it does |
|---|---|
| `./apply-ventoy-theme.sh --all` | all connected Ventoy sticks, no questions |
| `./apply-ventoy-theme.sh /media/user/Ventoy` | a folder you name |
| `./apply-ventoy-theme.sh --shortcut` | adds an entry to the applications menu, so the next time one click is enough |

With `zenity` installed, the shortcut shows its questions and results in windows.

<a id="en-windows"></a>
## 🪟 Install on Windows

Plug in the stick, download this repo and double-click `Apply-VentoyTheme.bat`. It lists the removable drives and asks for the letter.

To name the drive at once:

```bat
Apply-VentoyTheme.bat -Drive F
```

<a id="en-hand"></a>
## ✋ Install by hand

1. Open the partition with your ISO files and create the folder `ventoy`, if it is not there.
2. Copy the folder `p4c-black` into it.
3. If there is no `ventoy.json` next to it, copy `p4c-black/ventoy.json` there. If there is one, move only the `theme` section into it.

<a id="en-changes"></a>
## 🔍 What changes on the stick

| On the stick | What happens |
|---|---|
| `ventoy/p4c-black/` | 📁 the theme is copied here, about 0.6 MB |
| `ventoy/ventoy.json` | ✏️ only the `theme` section is replaced, the other settings stay |
| ISO files and everything else | 🔒 not touched |

If `ventoy.json` is damaged, the installer says so and changes nothing. On Linux a stick is recognised by its `VTOYEFI` partition, so ordinary disks are never offered.

<a id="en-own"></a>
## 🎨 Your own theme

Put a folder with your theme next to the scripts. It needs its own `ventoy.json` with a `theme` section, as in `p4c-black`. Then:

```sh
./apply-ventoy-theme.sh --theme my-theme
```

```bat
Apply-VentoyTheme.bat -Theme my-theme
```

To change the colours of `p4c-black`, edit `tools/background.svg` and `tools/draw-theme.py`, then run `tools/build-theme.sh`.

<a id="en-tested"></a>
## 🧪 What is tested

| What | State |
|---|---|
| Boot menu of Ventoy 1.1.19 in a virtual machine, BIOS and UEFI | ✅ |
| Linux installer, 26 checks | ✅ |
| Windows installer in PowerShell 7 on Linux, 15 checks | ✅ |
| Windows installer on real Windows | 🟡 not tried yet |
| A real USB stick on a real computer | 🟡 not tried yet |

<a id="en-remove"></a>
## 🧹 Remove

Delete the folder `ventoy/p4c-black` on the stick and the `theme` section in `ventoy/ventoy.json`. Ventoy goes back to its own look.

<a id="en-license"></a>
## 📄 License

[MIT](LICENSE). The menu font is made from DejaVu Sans and has [its own free license](p4c-black/LICENSE-DejaVu.txt).

This project is not connected with the authors of Ventoy.

<a id="russian"></a>

# 💽 ventoy-black-theme

Тёмная тема для загрузочного меню [Ventoy](https://www.ventoy.net) и установщики, которые сами находят флешку и сохраняют остальные настройки Ventoy.

<p align="center"><img src="docs/menu.png" alt="Меню Ventoy с темой: список ISO в скруглённой рамке, выбранная строка фиолетовая" width="100%"><br><sub>Настоящее меню Ventoy 1.1.19 в 1920×1080, UEFI. Названия ISO для примера</sub></p>

Меню открывается в 1920×1080, если экран это умеет, иначе в 1024×768:

<p align="center"><img src="docs/menu-1024x768.png" alt="То же меню в 1024×768" width="60%"></p>

<a id="ru-linux"></a>
## 🐧 Установка в Linux

Вставьте флешку, на которой уже есть Ventoy, скачайте этот репозиторий и запустите:

```sh
./apply-ventoy-theme.sh
```

<p align="center"><img src="docs/terminal.png" alt="Терминал: скрипт нашёл две флешки, спросил номер и поставил тему" width="80%"></p>

Нужны `python3`, `lsblk` и `udisksctl`, на обычном рабочем столе они уже есть. `sudo` не нужен.

| Команда | Что делает |
|---|---|
| `./apply-ventoy-theme.sh --all` | все подключённые флешки Ventoy, без вопросов |
| `./apply-ventoy-theme.sh /media/user/Ventoy` | папка, которую вы указали |
| `./apply-ventoy-theme.sh --shortcut` | добавляет ярлык в меню приложений, дальше хватит одного клика |

Если установлен `zenity`, ярлык задаёт вопросы и показывает результат в окнах.

<a id="ru-windows"></a>
## 🪟 Установка в Windows

Вставьте флешку, скачайте этот репозиторий и дважды щёлкните `Apply-VentoyTheme.bat`. Он покажет съёмные диски и спросит букву.

Можно указать диск сразу:

```bat
Apply-VentoyTheme.bat -Drive F
```

<a id="ru-hand"></a>
## ✋ Установка вручную

1. Откройте раздел с ISO и создайте папку `ventoy`, если её нет.
2. Скопируйте в неё папку `p4c-black`.
3. Если рядом нет файла `ventoy.json`, скопируйте туда `p4c-black/ventoy.json`. Если есть, перенесите в него только раздел `theme`.

<a id="ru-changes"></a>
## 🔍 Что меняется на флешке

| На флешке | Что происходит |
|---|---|
| `ventoy/p4c-black/` | 📁 сюда копируется тема, около 0,6 МБ |
| `ventoy/ventoy.json` | ✏️ меняется только раздел `theme`, остальные настройки остаются |
| ISO и всё остальное | 🔒 не трогается |

Если `ventoy.json` повреждён, установщик скажет об этом и ничего не изменит. В Linux флешка узнаётся по разделу `VTOYEFI`, поэтому обычные диски скрипт не предлагает.

<a id="ru-own"></a>
## 🎨 Своя тема

Положите папку со своей темой рядом со скриптами. В ней нужен свой `ventoy.json` с разделом `theme`, как в `p4c-black`. Затем:

```sh
./apply-ventoy-theme.sh --theme my-theme
```

```bat
Apply-VentoyTheme.bat -Theme my-theme
```

Чтобы поменять цвета `p4c-black`, поправьте `tools/background.svg` и `tools/draw-theme.py`, потом запустите `tools/build-theme.sh`.

<a id="ru-tested"></a>
## 🧪 Что проверено

| Что | Состояние |
|---|---|
| Меню Ventoy 1.1.19 в виртуальной машине, BIOS и UEFI | ✅ |
| Установщик для Linux, 26 проверок | ✅ |
| Установщик для Windows в PowerShell 7 на Linux, 15 проверок | ✅ |
| Установщик для Windows на настоящей Windows | 🟡 ещё не проверено |
| Настоящая флешка на настоящем компьютере | 🟡 ещё не проверено |

<a id="ru-remove"></a>
## 🧹 Удалить

Удалите на флешке папку `ventoy/p4c-black` и раздел `theme` в `ventoy/ventoy.json`. Ventoy вернётся к своему обычному виду.

<a id="ru-license"></a>
## 📄 Лицензия

[MIT](LICENSE). Шрифт меню сделан из DejaVu Sans, у него [своя свободная лицензия](p4c-black/LICENSE-DejaVu.txt).

Проект не связан с авторами Ventoy.
