#!/bin/bash
# hangul-nfc 설치: Finder 빠른 동작 「한글 이름 NFC로 바꾸기」를 설치한다.
#   ./install.sh
# 저장소를 받지 않고 설치할 때:
#   curl -fsSL https://raw.githubusercontent.com/whaile/hangul-nfc/main/install.sh | bash
set -euo pipefail

REPO="whaile/hangul-nfc"
NAME="한글 이름 NFC로 바꾸기"

[ "$(uname)" = Darwin ] || { echo "macOS에서만 설치할 수 있습니다." >&2; exit 1; }

# 저장소 안에서 실행하지 않았으면(curl | bash) 최신 소스를 임시 폴더로 받는다.
SRC="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || true)"
if [ -z "$SRC" ] || [ ! -f "$SRC/bin/hangul-nfc" ]; then
  TMP="$(mktemp -d)"
  trap 'rm -rf "$TMP"' EXIT
  curl -fsSL "https://github.com/$REPO/archive/refs/heads/main.tar.gz" | tar -xz -C "$TMP" --strip-components 1
  SRC="$TMP"
fi

# 1. 변환 스크립트(macOS 기본 osascript로 실행하므로 따로 설치할 것이 없다)
mkdir -p "$HOME/.local/bin"
install -m 755 "$SRC/bin/hangul-nfc" "$HOME/.local/bin/hangul-nfc"

# 2. Finder 빠른 동작
SERVICES="$HOME/Library/Services"
mkdir -p "$SERVICES"
rm -rf "$SERVICES/$NAME.workflow"
cp -R "$SRC/Quick Action/$NAME.workflow" "$SERVICES/"

# 3. 새로 넣은 빠른 동작은 꺼진 채로 등록되므로 켜 둔다(시스템 설정의 Finder 확장 프로그램 스위치와 같은 값).
osascript -l JavaScript - "$NAME" >/dev/null <<'JS'
ObjC.import("Foundation");
function run(argv) {
  const key = `(null) - ${argv[0]} - runWorkflowAsService`;
  const prefs = $.NSUserDefaults.alloc.initWithSuiteName("pbs");
  const cur = prefs.dictionaryForKey("NSServicesStatus");
  const status = cur.isNil() ? $.NSMutableDictionary.dictionary : cur.mutableCopy;
  const entry = $.NSMutableDictionary.dictionary;
  entry.setObjectForKey($(true), "enabled_context_menu");
  entry.setObjectForKey($(true), "enabled_services_menu");
  const modes = $.NSMutableDictionary.dictionary;
  for (const m of ["ContextMenu", "ServicesMenu", "FinderPreview", "TouchBar"]) modes.setObjectForKey($(true), m);
  entry.setObjectForKey(modes, "presentation_modes");
  status.setObjectForKey(entry, key);
  prefs.setObjectForKey(status, "NSServicesStatus");
  prefs.synchronize;
}
JS
/System/Library/CoreServices/pbs -update >/dev/null 2>&1 || true

cat <<MSG
설치했습니다.
파일이나 폴더를 선택하고 우클릭 › 빠른 동작 › 「$NAME」를 누르면 이름을 NFC로 바꿉니다.
메뉴에 보이지 않으면 Finder를 다시 실행하세요(Option을 누른 채 Dock의 Finder를 우클릭 › 다시 실행).
MSG
