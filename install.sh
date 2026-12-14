#!/bin/bash
# hangul-nfc 설치: Finder 빠른 동작과 새 파일 자동 변환을 설치한다.
#   ./install.sh              빠른 동작과 자동 변환을 모두 설치한다
#   ./install.sh --no-watch   Finder 빠른 동작만 설치한다(자동 변환 없음)
# 저장소를 받지 않고 설치할 때:
#   curl -fsSL https://raw.githubusercontent.com/whaile/hangul-nfc/main/install.sh | bash
set -euo pipefail

REPO="whaile/hangul-nfc"
LABEL="io.github.whaile.hangul-nfc"
NAME="한글 이름 NFC로 바꾸기"
WATCH=1
for a in "$@"; do
  case "$a" in
    --no-watch) WATCH=0 ;;
    *) echo "알 수 없는 옵션: $a" >&2; exit 2 ;;
  esac
done

[ "$(uname)" = Darwin ] || { echo "macOS에서만 설치할 수 있습니다." >&2; exit 1; }

# 저장소 안에서 실행하지 않았으면(curl | bash) 최신 소스를 임시 폴더로 받는다.
SRC="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || true)"
TMP=""
if [ -z "$SRC" ] || [ ! -f "$SRC/bin/hangul-nfc" ]; then
  TMP="$(mktemp -d)"
  trap 'rm -rf "$TMP"' EXIT
  curl -fsSL "https://github.com/$REPO/archive/refs/heads/main.tar.gz" | tar -xz -C "$TMP" --strip-components 1
  SRC="$TMP"
fi

# 변환 스크립트가 쓰는 시스템 python3와 실행기 컴파일에 Xcode 명령행 도구가 필요하다.
if ! xcode-select -p >/dev/null 2>&1; then
  echo "Xcode 명령행 도구가 필요합니다. 아래 명령으로 설치한 뒤 다시 실행하세요."
  echo "  xcode-select --install"
  exit 1
fi

# 1. 변환 스크립트
mkdir -p "$HOME/.local/bin"
install -m 755 "$SRC/bin/hangul-nfc" "$HOME/.local/bin/hangul-nfc"
echo "변환 스크립트를 설치했습니다: ~/.local/bin/hangul-nfc"

# 2. Finder 빠른 동작
SERVICES="$HOME/Library/Services"
mkdir -p "$SERVICES"
rm -rf "$SERVICES/$NAME.workflow"
cp -R "$SRC/Quick Action/$NAME.workflow" "$SERVICES/"
# 새로 넣은 빠른 동작은 꺼진 채로 등록되므로 켜 둔다(시스템 설정의 Finder 확장 프로그램 스위치와 같은 값).
/usr/bin/python3 -I - "$NAME" <<'PY'
import plistlib, subprocess, sys
key = f"(null) - {sys.argv[1]} - runWorkflowAsService"
r = subprocess.run(["defaults", "export", "pbs", "-"], capture_output=True)
prefs = plistlib.loads(r.stdout) if r.returncode == 0 and r.stdout else {}
status = prefs.get("NSServicesStatus", {})
status[key] = {
    "enabled_context_menu": True,
    "enabled_services_menu": True,
    "presentation_modes": {"ContextMenu": True, "ServicesMenu": True, "FinderPreview": True, "TouchBar": True},
}
subprocess.run(["defaults", "write", "pbs", "NSServicesStatus", plistlib.dumps(status).decode()], check=True)
PY
/System/Library/CoreServices/pbs -update >/dev/null 2>&1 || true
echo "Finder 빠른 동작을 설치했습니다: 파일을 우클릭하고 빠른 동작 › $NAME"

if [ "$WATCH" = 0 ]; then
  echo "자동 변환은 설치하지 않았습니다(--no-watch)."
  exit 0
fi

# 3. 자동 변환 실행기(전체 디스크 접근 권한을 이 파일에만 준다)
mkdir -p "$HOME/.local/libexec"
RUN="$HOME/.local/libexec/hangul-nfc-run"
built=0
# 명령행 도구의 기본 SDK로 링크가 안 될 때가 있어, 실패하면 설치된 다른 SDK로 다시 컴파일해 본다.
for sdk in "" $(ls -d /Library/Developer/CommandLineTools/SDKs/MacOSX[0-9]*.sdk 2>/dev/null | sort -rV); do
  if clang -O2 ${sdk:+-isysroot "$sdk"} -o "$RUN" "$SRC/libexec/hangul-nfc-run.c" 2>/dev/null; then built=1; break; fi
done
[ "$built" = 1 ] || { echo "실행기를 컴파일하지 못했습니다. Xcode 명령행 도구를 다시 설치한 뒤 실행하세요(xcode-select --install)." >&2; exit 1; }
codesign -s - -f "$RUN" >/dev/null 2>&1 || true

# 4. 감시 폴더(이미 있으면 그대로 둔다)
CONF="$HOME/.config/hangul-nfc/folders"
if [ ! -f "$CONF" ]; then
  mkdir -p "$(dirname "$CONF")"
  printf '# 새로 생기는 파일의 한글 이름을 NFC로 바꿀 폴더(한 줄에 하나, 하위 폴더 포함)\n~/Desktop\n~/Downloads\n~/Documents\n' > "$CONF"
fi

# 5. 이미 있던 파일은 두고 지금부터 생기는 항목만 바꾸도록 기준 시각을 적는다.
mkdir -p "$HOME/.local/state/hangul-nfc"
[ -f "$HOME/.local/state/hangul-nfc/last" ] || /usr/bin/python3 -c 'import time; print(time.time())' > "$HOME/.local/state/hangul-nfc/last"

# 6. launchd 작업: 2분마다, 그리고 바탕화면과 다운로드에 파일이 생길 때 바로 실행한다.
PL="$HOME/Library/LaunchAgents/$LABEL.plist"
mkdir -p "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"
cat > "$PL" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key><array><string>$RUN</string></array>
  <key>StartInterval</key><integer>120</integer>
  <key>WatchPaths</key><array><string>$HOME/Desktop</string><string>$HOME/Downloads</string></array>
  <key>ThrottleInterval</key><integer>10</integer>
  <key>StandardErrorPath</key><string>$HOME/Library/Logs/hangul-nfc.log</string>
</dict></plist>
PL
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$PL"
echo "자동 변환을 켰습니다. 감시 폴더 목록: ~/.config/hangul-nfc/folders"

# 7. 전체 디스크 접근 권한은 macOS가 스크립트로 줄 수 없게 막아 두어 사용자가 직접 켠다.
cat <<MSG

마지막 단계: 전체 디스크 접근 권한 켜기
  바탕화면, 다운로드, 문서 폴더를 자동으로 바꾸려면 이 권한이 필요합니다.
  지금 시스템 설정과 Finder 창을 엽니다.
  1. Finder에 선택된 hangul-nfc-run을 「전체 디스크 접근 권한」 목록으로 끌어다 놓습니다.
     (끌어다 놓기가 안 되면 목록 아래 + 를 누르고 Cmd+Shift+G를 누르고 ~/.local/libexec/hangul-nfc-run을 입력해 선택합니다.)
  2. 추가된 hangul-nfc-run의 스위치가 켜져 있는지 확인합니다.
  빠른 동작이 우클릭 메뉴에 보이지 않으면 Finder를 다시 실행하세요(Option을 누른 채 Dock의 Finder를 우클릭 › 다시 실행).
MSG
open "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Privacy_AllFiles" || true
open -R "$RUN" || true
