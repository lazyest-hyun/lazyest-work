# Lazyest Work

Mac 메뉴 막대에서 Google 캘린더의 다음 회의를 확인하고, 수락한 시간 지정 일정에 맞춰 Microsoft Teams 상태를 바쁨으로 바꿀 수 있습니다.

**[Work 0.4.6 공개판 · PKG](https://github.com/lazyest-hyun/lazyest-work/releases/tag/v0.4.6)**　macOS 14+ · Apple Silicon

릴리스의 **Assets**에서 `LazyestWork-0.4.6-macOS.pkg`를 선택하세요. 일정 확인과 Teams 상태 변경에는 각각 계정 연결과 동의가 필요합니다. 회사 계정이라면 조직의 승인 조건도 확인하세요.

[설치 전 확인](https://lazyest.com/work#public-pkg) · [받은 PKG 대조하기](https://lazyest.com/mac-tools#verify) · [Google 데이터 사용 안내](https://lazyest.com/google-data-use)

**아래 화면은 소스 0.4.8의 예시입니다.** 설정 탭 4개와 편집기·확인창의 위치를 통일하고 합성 화면 212개와 배치 8,960건을 확인했습니다. 0.4.8은 release 빌드와 Developer ID 서명까지 마쳤습니다. 기존 공증 프로필에 접근하지 못해 공증과 설치는 완료하지 못했습니다. 로컬에서 검증한 DMG는 0.4.7이며 GitHub의 공개 PKG는 0.4.6입니다. [화면 점검 기록](docs/ui-layout-audit.md)

![캘린더 설정 개선 예시](docs/screenshots/work-calendar.png)

![Lazyest Work의 워크스페이스 바로가기와 Google 로그인](docs/screenshots/work-overview.png)

## 시작하기

macOS 14 이상이 필요합니다. 2026년 9월 6일 기준 **0.4.7 Apple Silicon DMG**를 로컬에서 준비하고 앱·DMG의 Developer ID 서명, Apple 공증, 스테이플과 Gatekeeper 검증을 완료했습니다. 이 새 버전은 아직 공개 GitHub Release에 게시하지 않았습니다. 공개 페이지에 남아 있는 PKG는 이전 버전이며 이번 DMG와 다릅니다.

공개 PKG를 쓰는 분은 소스를 별도로 빌드할 필요가 없습니다. 개발용 설치 방법은 아래 `소스에서 빌드` 항목을 참고하세요.

1. 앱을 열고 메뉴 막대의 가방 아이콘을 누릅니다.
2. **Google로 로그인**을 눌러 캘린더와 Gmail 안 읽은 개수 접근을 허용합니다.
3. 설정에서 필요한 기능만 켭니다. 변경은 바로 저장됩니다.

Google 기능을 제공하는 배포본에는 공개 OAuth 설정이 포함됩니다. 사용자가 Client ID나 비밀 키를 입력할 필요는 없습니다. 로그인은 Keychain에 보관되어 다음 실행에도 이어집니다.

## 사용할 수 있는 기능

- **바로가기**: Gmail, Calendar, Meet, Chat, Drive, Docs, Sheets, Slides와 직접 추가한 웹 서비스를 엽니다. 워크스페이스 옆 조절 버튼에서 순서와 표시 여부를 바꿉니다.
- **캘린더**: 앞으로 7일의 일정을 읽고 현재 또는 다음 회의를 메뉴 막대에 표시합니다.
- **회의 알림**: 설정한 시간 전에 macOS 알림을 표시합니다.
- **회의 중 방해금지**: 수락한 회의에 참석자가 있거나 회의 링크가 있을 때 켭니다. 사용자가 이미 켜 둔 방해금지는 종료하지 않습니다.
- **Gmail 배지**: 받은편지함의 안 읽은 개수만 표시합니다. 메일 내용은 읽지 않습니다. 100개 이상은 `99+`로 표시합니다.
- **Teams 통화 보호**: 지원되는 발신 버튼을 누르기 전에 확인하고, Teams 창 안의 Control+스크롤 확대를 차단합니다.
- **Teams 상태**: 선택적으로 Microsoft를 연결하면 수락한 일정 동안 다른 용무 중으로 표시합니다.

앱은 기본적으로 macOS의 밝은/어두운 화면 모드를 따릅니다. 설정에서 개별 변경할 수 있습니다. 일반적인 설명은 컨트롤 위에 포인터를 올리면 볼 수 있습니다.

## Teams 연결

![Lazyest Work의 Teams 설정 예시](docs/screenshots/work-teams.png)

**통화 전 확인과 Control+스크롤 차단은 Microsoft 로그인 없이 사용할 수 있습니다.** 기능을 켤 때 macOS 손쉬운 사용 권한이 필요하면 해당 설정으로 안내합니다. Teams가 접근성 이름을 제공하는 버튼만 보호하며, 이름이 없는 버튼의 위치를 추측하여 차단하지 않습니다.

Teams 상태 자동 변경은 회사 또는 학교 계정이 필요합니다. 개인 Microsoft 계정은 Graph 상태 API에서 지원하지 않습니다.

1. 설정의 **Teams**에서 Microsoft 로그인 도구가 표시되면 설치합니다. Node.js가 없으면 [Node.js LTS](https://nodejs.org/)를 먼저 설치합니다.
2. **로그인**을 누르고 브라우저에서 연결을 완료합니다.
3. Google 캘린더를 연결한 뒤 **회의 중 다른 용무 중**을 켭니다.

로그인 도구는 사용자 폴더에 설치되어 macOS 관리자 권한을 요구하지 않습니다. 이미 앱에 Microsoft 연결 설정이 포함되어 있으면 도구 설치 없이 바로 브라우저로 로그인합니다.

Microsoft의 위임 권한 `User.Read`와 `Presence.ReadWrite` 자체는 관리자 동의를 필수로 요구하지 않습니다. 다만 조직의 앱 등록, 사용자 동의, 조건부 접근 정책에 따라 승인이 필요할 수 있습니다. 앱은 이 정책을 우회하지 않습니다. 브라우저 쿠키를 복사하거나 Teams의 비공개 API에 의존하지 않습니다. [Microsoft 권한 문서](https://learn.microsoft.com/en-us/graph/permissions-reference#presencereadwrite)

처음 연결할 때는 사용자가 소유하는 Microsoft 앱을 만들 수 있습니다. 이후에는 브라우저 OAuth와 PKCE로 직접 로그인합니다. 자세한 구성과 배포 조건은 [배포 문서](docs/distribution.md#microsoft-graph)를 참고하세요.

## 권한과 개인정보

| 기능 | 사용하는 정보 또는 권한 |
| --- | --- |
| 캘린더 | 기본 캘린더의 일정 읽기 전용 `calendar.events.readonly` |
| Gmail 배지 | `gmail.labels`로 받은편지함의 `messagesUnread` 값만 조회 |
| Teams 상태 | 본인 프로필과 상태의 위임 권한, 로그인 자격 증명은 Keychain 보관 |
| Teams 통화 보호 | macOS 손쉬운 사용 및 이벤트 모니터링 |
| 회의 알림 | 사용자가 켤 때 macOS 알림 권한 요청 |
| 방해금지 | 사용자가 켤 때 macOS 단축어 승인 |

`gmail.labels`는 Google에서 라벨 수정도 허용하는 권한이지만 앱은 안 읽은 개수 조회만 수행합니다. 발신자, 제목, 본문, 첨부 파일, 메시지 ID는 요청하지 않습니다. [Google 권한 안내](docs/google-login.md)

Google 제품 아이콘은 기본 패키지에 포함하지 않습니다. 설정의 **일반 → Google 제품 아이콘**에서 선택적으로 내려받으며, 다운로드 전에는 SF Symbols가 표시됩니다. 위 이미지는 개인 계정 없이 앱의 실제 뷰를 렌더링한 예시이며 Google 제품 아이콘이 설치된 상태입니다.

## 문제가 있을 때

- **Google 연결 불가**: Google 구성이 포함된 배포본을 설치하거나 개발 빌드에 공개 Google OAuth 설정을 추가합니다.
- **회의 알림이 안 보임**: 시스템 설정의 알림에서 Lazyest Work를 허용합니다.
- **방해금지 승인 필요**: 설정에서 승인 후 macOS 단축어 추가를 완료합니다.
- **Teams에 조직 승인 필요**: 조직의 정책을 확인합니다. 로컬 통화 보호는 계속 사용할 수 있습니다.
- **Teams 상태가 늦게 바뀜**: Graph가 수락한 결과가 Teams 화면에 반영되기까지 시간이 걸릴 수 있습니다.
- **Microsoft 앱이 삭제됨**: Teams 설정에서 **다시 설정**한 뒤 로그인합니다.
- **업데이트 후 예전 동작이 보임**: 설치를 완료한 후 `/Applications/Lazyest Work.app`을 엽니다. `dist` 안의 앱을 실행하지 않습니다.

## 소스에서 빌드

Xcode Command Line Tools 또는 Xcode의 Swift 6 이상이 필요합니다. Rust는 별도의 Rust CLI를 개발할 때만 필요합니다.

```bash
swift build --package-path macos/LazyestWork -j 4
scripts/test-lazyest-work-core.sh
scripts/install-macos-app.sh --system --no-open
open "/Applications/Lazyest Work.app"
```

새 체크아웃은 개인 경로나 비밀 키 없이 컴파일됩니다. 공개 OAuth 설정이 없는 개발 빌드에서는 Google 기능이 비활성화됩니다. 본인 소유 Apple 네이티브 OAuth 클라이언트를 사용하는 개발자는 다음과 같이 빌드할 수 있습니다.

```bash
GWS_GOOGLE_CLIENT_ID="<public-client-id>.apps.googleusercontent.com" \
  scripts/install-macos-app.sh --system --no-open
```

`GWS_*` 환경 변수와 일부 저장 키는 기존 설치와의 호환을 위해 유지됩니다. 앱 이름과 배포 대상은 Lazyest Work입니다. 로컬 설치에는 서명 인증서가 없으면 ad-hoc 서명을 사용하므로 공식 배포본의 Apple 공증 상태를 의미하지 않습니다.

문서 이미지는 계정 연결이나 메시지 전송 없이 다시 만들 수 있습니다.

```bash
scripts/render-doc-screenshots.sh
```

Rust CLI의 개발 검사:

```bash
cargo test
cargo fmt --check
cargo clippy --all-targets -- -D warnings
```

## 배포

개발자가 새 DMG를 만들 때는 Google OAuth 구성, Developer ID Application 인증서와 Apple 공증이 필요합니다. 별도 PKG를 만들 때만 Developer ID Installer 인증서가 추가로 필요합니다. [배포 절차](docs/distribution.md)를 따르세요. 빌드나 소스 푸시는 GitHub Release 게시를 수행하지 않습니다.

### DMG 패키지

개발자가 새 배포본을 만들 때 쓰는 형식은 DMG입니다. Developer ID Application으로 서명한 앱을 준비하면 Installer 인증서 없이 패키징할 수 있습니다. 이 명령은 앱과 DMG를 각각 Apple에 공증하고 Gatekeeper 검사를 통과한 파일 및 상대 경로 SHA-256 체크섬을 남깁니다. 공개 업로드는 수행하지 않습니다.

```sh
LAZYEST_CODESIGN_IDENTITY="Developer ID Application: <publisher> (<team-id>)" \
LAZYEST_NOTARY_PROFILE="lazyest-notary" \
scripts/package-dmg.sh "$PWD/dist/Lazyest Work.app" "$PWD/dist/Lazyest-Work-macOS.dmg"
```

DMG를 열고 앱을 Applications로 옮긴 뒤 `/Applications`의 앱을 실행합니다. 현재 검증한 0.4.7 DMG는 Apple Silicon용입니다. 다른 CPU용 배포를 추가하려면 해당 빌드와 실행을 별도로 검증해야 합니다. 소스 변경 후에는 앱을 다시 빌드하고 서명해야 합니다.
