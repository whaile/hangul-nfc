# hangul-nfc

맥에서 만든 한글 파일 이름이 윈도우나 웹에서 `ㅎㅏㄴㄱㅡㄹ`처럼 자모가 풀려 보이는 문제를 고칩니다.

![맥에서 보낸 한글 파일 이름이 윈도우와 웹에서 자모로 풀려 보이고, hangul-nfc로 바꾸면 정상으로 보이는 예시](docs/before-after.png)

맥은 한글 이름을 자모가 나뉜 형식(NFD)으로 저장하는 일이 많고, 윈도우와 대부분의 웹 서비스는 완성형(NFC)을 씁니다. hangul-nfc는 맥에서 파일 이름을 NFC로 바꿉니다.

- **Finder 우클릭:** 파일이나 폴더를 선택하고 우클릭 › 빠른 동작 › **한글 이름 NFC로 바꾸기**를 누르면 바로 바꿉니다. 폴더를 선택하면 안의 파일과 하위 폴더도 함께 바꿉니다.
- **자동 변환:** 바탕화면, 다운로드, 문서 폴더에 새로 생기는 파일과 폴더의 이름을 자동으로 바꿉니다. 바탕화면과 다운로드 폴더 바로 아래에 생긴 파일은 몇 초 안에 바꾸고, 그 밖의 폴더와 하위 폴더는 2분마다 확인합니다.

파일 내용은 건드리지 않고 이름만 바꿉니다. 맥의 파일 시스템(APFS)은 두 형식을 같은 이름으로 보므로, 바꾼 뒤에도 앱과 바로가기가 예전처럼 파일을 엽니다.

## 설치

터미널에서 아래 명령을 실행합니다.

```sh
curl -fsSL https://raw.githubusercontent.com/whaile/hangul-nfc/main/install.sh | bash
```

Xcode 명령행 도구가 필요합니다. 이름을 바꾸는 스크립트는 시스템 python3로 실행하고, 자동 변환 실행기는 설치할 때 컴파일합니다. 없으면 설치 스크립트가 안내하며, `xcode-select --install`로 설치할 수 있습니다. 자동 변환 없이 우클릭 메뉴만 쓰려면 아래처럼 설치합니다.

```sh
curl -fsSL https://raw.githubusercontent.com/whaile/hangul-nfc/main/install.sh | bash -s -- --no-watch
```

### 마지막 단계: 전체 디스크 접근 권한

바탕화면, 다운로드, 문서 폴더를 자동으로 바꾸려면 macOS의 「전체 디스크 접근 권한」이 필요합니다. 이 권한은 macOS가 스크립트로 줄 수 없게 막아 두어서 한 번만 직접 켜야 합니다. 설치가 끝나면 시스템 설정과 Finder 창이 열립니다.

1. Finder에 선택된 `hangul-nfc-run`을 시스템 설정의 「전체 디스크 접근 권한」 목록으로 끌어다 놓습니다. 끌어다 놓기가 안 되면 목록 아래 **+** 를 누르고, Cmd+Shift+G를 누르고 `~/.local/libexec/hangul-nfc-run`을 입력해 선택합니다.
2. 추가된 `hangul-nfc-run`의 스위치가 켜져 있는지 확인합니다.

권한은 이 기능만 실행하는 작은 실행 파일(`hangul-nfc-run`)에 줍니다. 시스템의 python3에 주면 python3로 실행되는 다른 스크립트도 모두 같은 권한을 얻게 되기 때문입니다.

우클릭 메뉴에 **한글 이름 NFC로 바꾸기**가 보이지 않으면 Finder를 다시 실행합니다(Option을 누른 채 Dock의 Finder를 우클릭 › 다시 실행). 그래도 안 보이면 우클릭 › 빠른 동작 › 사용자화...에서 스위치를 켭니다.

## 설정

자동으로 바꿀 폴더(감시 폴더)는 `~/.config/hangul-nfc/folders`에 한 줄에 하나씩 적습니다. 하위 폴더도 함께 봅니다. 기본값은 바탕화면, 다운로드, 문서이고, 예를 들어 `~/Projects`를 더하면 아래처럼 됩니다.

```
~/Desktop
~/Downloads
~/Documents
~/Projects
```

- 설치하기 전부터 있던 파일은 자동으로 바꾸지 않습니다. 이미 있는 파일은 우클릭으로 바꾸거나, 터미널에서 `~/.local/bin/hangul-nfc --all`을 실행하면 감시 폴더 전체를 한 번에 바꿉니다. 바뀔 항목만 먼저 보려면 `--all --dry-run`을 붙입니다.
- `.git`, `node_modules`, `.venv`, `venv`, `__pycache__`, `.Trash` 폴더 안은 건드리지 않습니다.
- 바꾼 기록은 `~/Library/Logs/hangul-nfc.log`에 남습니다.
- Google Drive, Dropbox처럼 다른 사람과 같이 쓰는 폴더를 감시 폴더에 넣으면 같은 폴더를 쓰는 다른 사람에게도 바뀐 이름이 보입니다.

## 제거

```sh
curl -fsSL https://raw.githubusercontent.com/whaile/hangul-nfc/main/uninstall.sh | bash
```

이미 바꾼 파일 이름은 그대로 둡니다. 감시 폴더 목록(`~/.config/hangul-nfc/folders`)은 함께 지워지고, 기록 파일(`~/Library/Logs/hangul-nfc.log`)은 남습니다. 「전체 디스크 접근 권한」 목록에 남은 `hangul-nfc-run`은 시스템 설정에서 직접 지웁니다.

## 설치되는 파일

| 위치 | 하는 일 |
|---|---|
| `~/.local/bin/hangul-nfc` | 이름을 바꾸는 스크립트(시스템 python3로 실행) |
| `~/.local/libexec/hangul-nfc-run` | 자동 변환 실행기. 전체 디스크 접근 권한을 이 파일에 줍니다 |
| `~/Library/Services/한글 이름 NFC로 바꾸기.workflow` | Finder 빠른 동작 |
| `~/Library/LaunchAgents/io.github.whaile.hangul-nfc.plist` | 자동 변환 작업(launchd) |
| `~/.config/hangul-nfc/folders` | 감시 폴더 목록 |

---

## English

hangul-nfc fixes Korean file names created on a Mac that show up as decomposed jamo (`ㅎㅏㄴㄱㅡㄹ`) on Windows and on the web. macOS often stores Korean names in NFD, while Windows and most web services expect NFC. hangul-nfc renames files to NFC.

- **Finder Quick Action:** right-click files or folders › Quick Actions › **한글 이름 NFC로 바꾸기**. Folders are converted recursively.
- **Automatic conversion:** new files and folders in Desktop, Downloads and Documents are renamed automatically (within seconds for Desktop and Downloads, every 2 minutes elsewhere).

Only names change, never contents. APFS treats both forms as the same name, so existing paths keep working.

### Install

```sh
curl -fsSL https://raw.githubusercontent.com/whaile/hangul-nfc/main/install.sh | bash
```

Requires the Xcode Command Line Tools (`xcode-select --install`) for the system python3 and to build a small launcher. Use `bash -s -- --no-watch` to install only the Quick Action.

macOS does not let scripts grant Full Disk Access, so grant it once yourself: drag `~/.local/libexec/hangul-nfc-run` into System Settings › Privacy & Security › Full Disk Access and turn it on. The permission goes to this small launcher only, not to the system python3.

Watched folders are listed in `~/.config/hangul-nfc/folders`, one per line. Files that existed before installation are left alone; run `~/.local/bin/hangul-nfc --all` (add `--dry-run` to preview) to convert them. Log: `~/Library/Logs/hangul-nfc.log`.

### Uninstall

```sh
curl -fsSL https://raw.githubusercontent.com/whaile/hangul-nfc/main/uninstall.sh | bash
```

## License

MIT
