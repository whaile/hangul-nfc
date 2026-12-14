# hangul-nfc

맥에서 만든 한글 파일 이름이 윈도우나 웹에서 `ㅎㅏㄴㄱㅡㄹ`처럼 자모가 풀려 보이는 문제를 고칩니다.

![맥에서 보낸 한글 파일 이름이 윈도우와 웹에서 자모로 풀려 보이고, hangul-nfc로 바꾸면 정상으로 보이는 예시](docs/before-after.png)

맥은 한글 이름을 자모가 나뉜 형식(NFD)으로 저장하는 일이 많고, 윈도우와 대부분의 웹 서비스는 완성형(NFC)을 씁니다. hangul-nfc는 Finder 우클릭 메뉴에 **한글 이름 NFC로 바꾸기**를 넣어, 보내기 전에 파일 이름을 NFC로 바꿀 수 있게 합니다.

- 파일이나 폴더를 선택하고 우클릭 › 빠른 동작 › **한글 이름 NFC로 바꾸기**를 누릅니다.
- 폴더를 선택하면 안의 파일과 하위 폴더 이름도 함께 바꿉니다. `.git`, `node_modules`, `.venv`, `venv`, `__pycache__`, `.Trash` 폴더 안은 건드리지 않습니다.
- 다 바꾸면 바꾼 개수를 알림으로 알려 주고, 바꿀 이름이 없으면 그렇게 알려 줍니다.

![Finder에서 파일을 우클릭하고 빠른 동작 › 한글 이름 NFC로 바꾸기를 선택하는 화면](docs/quick-action.png)

파일 내용은 건드리지 않고 이름만 바꿉니다. 맥의 파일 시스템(APFS)은 두 형식을 같은 이름으로 보므로, 바꾼 뒤에도 앱과 바로가기가 예전처럼 파일을 엽니다.

## 설치

터미널을 열고(Spotlight에서 "터미널" 검색) 아래 명령을 붙여 넣은 뒤 Return을 누릅니다. macOS에 기본으로 들어 있는 도구만 쓰므로 따로 설치할 것이 없습니다.

```sh
curl -fsSL https://raw.githubusercontent.com/whaile/hangul-nfc/main/install.sh | bash
```

우클릭 메뉴에 **한글 이름 NFC로 바꾸기**가 보이지 않으면 Finder를 다시 실행합니다(Option을 누른 채 Dock의 Finder를 우클릭 › 다시 실행). 그래도 안 보이면 우클릭 › 빠른 동작 › 사용자화...에서 스위치를 켭니다.

터미널에서도 쓸 수 있습니다.

```sh
~/.local/bin/hangul-nfc ~/Downloads/보낼파일.zip ~/Desktop/보낼폴더
```

## 제거

```sh
curl -fsSL https://raw.githubusercontent.com/whaile/hangul-nfc/main/uninstall.sh | bash
```

이미 바꾼 파일 이름은 그대로 둡니다.

## 설치되는 파일

| 위치 | 하는 일 |
|---|---|
| `~/Library/Services/한글 이름 NFC로 바꾸기.workflow` | Finder 빠른 동작 |
| `~/.local/bin/hangul-nfc` | 이름을 바꾸는 스크립트(macOS 기본 osascript로 실행) |

---

## English

hangul-nfc fixes Korean file names created on a Mac that show up as decomposed jamo (`ㅎㅏㄴㄱㅡㄹ`) on Windows and on the web. macOS often stores Korean names in NFD, while Windows and most web services expect NFC. hangul-nfc adds a Finder Quick Action that renames the selected files and folders (recursively) to NFC.

Right-click files or folders › Quick Actions › **한글 이름 NFC로 바꾸기**.

![Right-click a file in Finder, then choose Quick Actions › 한글 이름 NFC로 바꾸기](docs/quick-action.png)

Only names change, never contents. APFS treats both forms as the same name, so existing paths keep working. It uses only tools built into macOS (osascript), so there is nothing else to install.

```sh
# install
curl -fsSL https://raw.githubusercontent.com/whaile/hangul-nfc/main/install.sh | bash
# uninstall
curl -fsSL https://raw.githubusercontent.com/whaile/hangul-nfc/main/uninstall.sh | bash
```

## License

MIT
