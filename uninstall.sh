#!/bin/bash
# hangul-nfc 제거: 빠른 동작과 변환 스크립트를 지운다. 이미 바꾼 파일 이름은 그대로 둔다.
#   curl -fsSL https://raw.githubusercontent.com/whaile/hangul-nfc/main/uninstall.sh | bash
set -uo pipefail

NAMES=("한글 이름 NFC로 바꾸기" "윈도우용으로 압축하기")

for NAME in "${NAMES[@]}"; do rm -rf "$HOME/Library/Services/$NAME.workflow"; done
rm -f "$HOME/.local/bin/hangul-nfc"

# 자동 변환이 들어 있던 예전 버전을 설치했다면, 그 버전이 넣은 작업과 파일도 지운다.
LABEL="io.github.whaile.hangul-nfc"
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
rm -f "$HOME/Library/LaunchAgents/$LABEL.plist" "$HOME/.local/libexec/hangul-nfc-run"
rm -rf "$HOME/.local/state/hangul-nfc" "$HOME/.config/hangul-nfc"

osascript -l JavaScript - "${NAMES[@]}" >/dev/null <<'JS'
ObjC.import("Foundation");
function run(argv) {
  const prefs = $.NSUserDefaults.alloc.initWithSuiteName("pbs");
  const cur = prefs.dictionaryForKey("NSServicesStatus");
  if (cur.isNil()) return;
  const status = cur.mutableCopy;
  for (const name of argv) status.removeObjectForKey(`(null) - ${name} - runWorkflowAsService`);
  prefs.setObjectForKey(status, "NSServicesStatus");
  prefs.synchronize;
}
JS
/System/Library/CoreServices/pbs -update >/dev/null 2>&1 || true

echo "hangul-nfc를 제거했습니다. 이미 바꾼 파일 이름은 그대로 둡니다."
