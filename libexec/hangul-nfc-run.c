// hangul-nfc-run: launchd가 부르는 hangul-nfc 실행기.
// 바탕화면, 다운로드, 문서 폴더를 읽으려면 「전체 디스크 접근 권한」이 필요하다.
// 시스템 python3에 권한을 주면 python3로 도는 다른 스크립트도 같은 권한을 얻으므로, 이 작은 파일에만 권한을 주도록 따로 둔다.
// macOS는 이 프로세스를 기준으로 권한을 판단하므로, python3를 자식 프로세스로 띄우고(exec로 바꾸지 않는다) 끝날 때까지 기다린다.
#include <spawn.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/wait.h>

extern char **environ;

int main(void) {
  const char *home = getenv("HOME");
  if (!home) return 1;
  char script[1024];
  snprintf(script, sizeof script, "%s/.local/bin/hangul-nfc", home);
  char *argv[] = {"/usr/bin/python3", "-I", script, NULL};
  pid_t pid;
  if (posix_spawn(&pid, argv[0], NULL, NULL, argv, environ) != 0) return 1;
  int st;
  if (waitpid(pid, &st, 0) < 0) return 1;
  return WIFEXITED(st) ? WEXITSTATUS(st) : 1;
}
