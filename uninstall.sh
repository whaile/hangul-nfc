#!/bin/bash
# hangul-nfc 제거: 설치한 파일과 자동 변환 작업, 빠른 동작을 지운다. 이미 바꾼 파일 이름은 그대로 둔다.
#   curl -fsSL https://raw.githubusercontent.com/whaile/hangul-nfc/main/uninstall.sh | bash
set -uo pipefail

LABEL="io.github.whaile.hangul-nfc"
NAME="한글 이름 NFC로 바꾸기"

launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
rm -f "$HOME/Library/LaunchAgents/$LABEL.plist"
rm -rf "$HOME/Library/Services/$NAME.workflow"
rm -f "$HOME/.local/bin/hangul-nfc" "$HOME/.local/libexec/hangul-nfc-run"
rm -rf "$HOME/.local/state/hangul-nfc" "$HOME/.config/hangul-nfc"

/usr/bin/python3 -I - "$NAME" <<'PY'
import plistlib, subprocess, sys
key = f"(null) - {sys.argv[1]} - runWorkflowAsService"
r = subprocess.run(["defaults", "export", "pbs", "-"], capture_output=True)
prefs = plistlib.loads(r.stdout) if r.returncode == 0 and r.stdout else {}
status = prefs.get("NSServicesStatus", {})
if key in status:
    del status[key]
    subprocess.run(["defaults", "write", "pbs", "NSServicesStatus", plistlib.dumps(status).decode()], check=True)
PY
/System/Library/CoreServices/pbs -update >/dev/null 2>&1 || true

echo "hangul-nfc를 제거했습니다. 기록 파일(~/Library/Logs/hangul-nfc.log)은 남겨 두었습니다."
echo "시스템 설정 › 개인정보 보호 및 보안 › 전체 디스크 접근 권한 목록에 남은 hangul-nfc-run 항목은 선택한 뒤 빼기(−) 버튼으로 지우세요."
