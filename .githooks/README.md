# Git hooks (Edenhall)

이 저장소는 **버전에 포함된** `.githooks/` 를 Git이 사용하도록 연결합니다.

## 한 번만 설정 (각 클론마다)

저장소 루트에서:

```bash
git config core.hooksPath .githooks
```

Windows PowerShell에서도 동일합니다. (이 설정은 **이 로컬 저장소에만** 적용됩니다.)

## post-commit 이 하는 일

커밋이 **성공한 직후**, `docs/daily/YYYY-MM-DD.md` 파일 끝에 다음을 자동 추가합니다.

- 시각, 짧은 커밋 해시, 제목
- 커밋 본문이 있으면 한 줄로 합친 요약(없으면 안내 문구)
- 변경된 파일 목록
- 경로 기준으로 추정한 제품 태그 (`[앱]` 등)

## 잠깐 끄기

- 환경 변수: `SKIP_WORKLOG=1 git commit ...`
- 또는 커밋 **제목**에 `[no-worklog]` 포함

## 실행 권한 (Linux / macOS)

훅이 실행되지 않으면:

```bash
chmod +x .githooks/post-commit
```

Windows(Git for Windows)는 보통 추가 권한 없이 동작합니다.

## 참고

- 훅은 **Cursor와 무관**하게 동작합니다. 터미널·다른 GUI에서 커밋해도 같은 파일이 갱신됩니다.
- Cursor 룰(`.cursor/rules/edenhall-worklog-on-commit.mdc`)과 겹치지 않도록, 훅이 이미 기록한 커밋에 대해 에이전트가 **같은 내용을 두 번 붙이지 않도록** 룰에 정리해 두었습니다.
- 커밋에 포함된 파일이 **`docs/daily/` 아래만**이면 훅은 **아무 것도 append 하지 않습니다**. (일일 보고만 맞춰 커밋할 때 중복·빈 커밋 루프를 막기 위함입니다.)
