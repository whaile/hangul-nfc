# hangul-nfc

맥에서 만든 한글 파일 이름이 윈도우나 웹에서 `ㅎㅏㄴㄱㅡㄹ`처럼 자모가 풀려 보이는 문제를 고칩니다.

![맥에서 보낸 한글 파일 이름이 윈도우와 웹에서 자모로 풀려 보이고, hangul-nfc로 바꾸면 정상으로 보이는 예시](docs/before-after.png)

맥은 한글 이름을 자모가 나뉜 형식(NFD)으로 저장하는 일이 많고, 윈도우와 대부분의 웹 서비스는 완성형(NFC)을 씁니다. hangul-nfc는 Finder 우클릭 메뉴에 **한글 이름 NFC로 바꾸기**를 넣어, 보내기 전에 파일 이름을 NFC로 바꿀 수 있게 합니다.

- 파일이나 폴더를 선택하고 우클릭 › 빠른 동작 › **한글 이름 NFC로 바꾸기**를 누릅니다.
- 폴더를 선택하면 안의 파일과 하위 폴더 이름도 함께 바꿉니다. `.git`, `node_modules`, `.venv`, `venv`, `__pycache__`, `.Trash` 폴더 안은 건드리지 않습니다.
- 다 바꾸면 바꾼 개수를 알림으로 알려 주고, 바꿀 이름이 없으면 그렇게 알려 줍니다.

![Finder에서 파일을 우클릭하고 빠른 동작 › 한글 이름 NFC로 바꾸기를 선택하는 화면](docs/quick-action.png)

파일 내용은 건드리지 않고 이름만 바꿉니다. 맥의 파일 시스템(APFS)은 두 형식을 같은 이름으로 보므로, 바꾼 뒤에도 앱과 바로가기가 예전처럼 파일을 엽니다.

## 윈도우용으로 압축하기

맥의 「압축」으로 만든 zip은 윈도우에서 풀면 한글 이름이 깨지고, `__MACOSX` 폴더와 `.DS_Store` 파일까지 같이 나옵니다. zip 안의 이름에 UTF-8이라는 표시가 없어서 윈도우가 다른 인코딩으로 읽기 때문입니다.

파일이나 폴더를 선택하고 우클릭 › 빠른 동작 › **윈도우용으로 압축하기**를 누르면 같은 폴더에 zip을 만듭니다.

- zip 안의 이름을 NFC로 넣고 UTF-8 표시를 붙여, 윈도우 탐색기에서 풀어도 한글 이름이 그대로 보입니다.
- `__MACOSX`, `.DS_Store`, `._`로 시작하는 파일처럼 맥에서만 쓰는 파일은 넣지 않습니다.
- 원본 파일의 이름은 바꾸지 않습니다. 하나를 선택하면 확장자를 뗀 `이름.zip`, 여러 개를 선택하면 `압축 파일.zip`을 만들고, 같은 이름이 있으면 `이름 2.zip`처럼 뒤에 번호를 붙입니다.
- zip이 4GB를 넘거나 파일이 6만 5천 개 이상이면 UTF-8 표시를 붙이지 못하고, 그때는 알림으로 알려 줍니다.

## 설치

터미널을 열고(Spotlight에서 "터미널" 검색) 아래 명령을 붙여 넣은 뒤 Return을 누릅니다. macOS에 기본으로 들어 있는 도구만 쓰므로 따로 설치할 것이 없습니다.

```sh
curl -fsSL https://raw.githubusercontent.com/whaile/hangul-nfc/main/install.sh | bash
```

우클릭 메뉴에 두 빠른 동작이 보이지 않으면 Finder를 다시 실행합니다(Option을 누른 채 Dock의 Finder를 우클릭 › 다시 실행). 그래도 안 보이면 우클릭 › 빠른 동작 › 사용자화...에서 스위치를 켭니다.

터미널에서도 쓸 수 있습니다.

```sh
~/.local/bin/hangul-nfc ~/Downloads/보낼파일.zip ~/Desktop/보낼폴더   # 이름을 NFC로 바꾸기
~/.local/bin/hangul-nfc --zip ~/Desktop/보낼폴더                      # 윈도우용으로 압축하기
```

## 제거

```sh
curl -fsSL https://raw.githubusercontent.com/whaile/hangul-nfc/main/uninstall.sh | bash
```

이미 바꾼 파일 이름은 그대로 둡니다.

## 설치되는 파일

| 위치 | 하는 일 |
|---|---|
| `~/Library/Services/한글 이름 NFC로 바꾸기.workflow` | Finder 빠른 동작(이름 바꾸기) |
| `~/Library/Services/윈도우용으로 압축하기.workflow` | Finder 빠른 동작(압축하기) |
| `~/.local/bin/hangul-nfc` | 두 빠른 동작이 부르는 스크립트(macOS 기본 osascript로 실행) |

---

## English

hangul-nfc fixes Korean file names created on a Mac that show up as decomposed jamo (`ㅎㅏㄴㄱㅡㄹ`) on Windows and on the web. macOS often stores Korean names in NFD, while Windows and most web services expect NFC. hangul-nfc adds a Finder Quick Action that renames the selected files and folders (recursively) to NFC.

Right-click files or folders › Quick Actions › **한글 이름 NFC로 바꾸기**.

![Right-click a file in Finder, then choose Quick Actions › 한글 이름 NFC로 바꾸기](docs/quick-action.png)

A second Quick Action, **윈도우용으로 압축하기** ("zip for Windows"), creates a zip next to the selection with NFC names and the UTF-8 name flag set, and leaves out `__MACOSX`, `.DS_Store` and `._*` files, so Korean names survive extraction in Windows Explorer. It does not rename the originals.

Only names change, never contents. APFS treats both forms as the same name, so existing paths keep working. It uses only tools built into macOS (osascript), so there is nothing else to install.

```sh
# install
curl -fsSL https://raw.githubusercontent.com/whaile/hangul-nfc/main/install.sh | bash
# uninstall
curl -fsSL https://raw.githubusercontent.com/whaile/hangul-nfc/main/uninstall.sh | bash
```

## License

MIT
