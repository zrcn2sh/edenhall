# 🧚 Edenhall (이덴홀) — 개발 계획서 v1.0

> Cursor 개발 기준 문서 (Master Reference)  
> 최종 수정: 2026-05-12  
> 스택: Flutter (멀티 플랫폼 단일 레포)

---

## 목차

1. [프로젝트 개요](#1-프로젝트-개요)
2. [기술 스택 및 환경 설정](#2-기술-스택-및-환경-설정)
3. [폴더 구조](#3-폴더-구조)
4. [데이터 모델 (Entities)](#4-데이터-모델-entities)
5. [API / 백엔드 설계](#5-api--백엔드-설계)
6. [핵심 기능 명세](#6-핵심-기능-명세)
7. [화면 설계 (Screen Flow)](#7-화면-설계-screen-flow)
8. [마나(Mana) 경제 시스템 구현 규칙](#8-마나mana-경제-시스템-구현-규칙)
9. [AI 요정 생성 파이프라인](#9-ai-요정-생성-파이프라인)
10. [오프라인 퓨전 프로토콜](#10-오프라인-퓨전-프로토콜)
11. [갤러리 웹 (gallery.edenhall.com)](#11-갤러리-웹-galleryedenhallcom)
12. [어드민 패널](#12-어드민-패널)
13. [보안 및 규칙 (Rules)](#13-보안-및-규칙-rules)
14. [단계별 로드맵 및 마일스톤](#14-단계별-로드맵-및-마일스톤)
15. [Cursor AI Agent 협업 가이드](#15-cursor-ai-agent-협업-가이드)

---

## 1. 프로젝트 개요

| 항목 | 내용 |
|---|---|
| 서비스명 | 이덴홀 (Edenhall) |
| 슬로건 | 무채색 일상 속에서 발견하는 당신만의 신비로운 요정 |
| 핵심 개념 | 카메라로 사물을 찍으면 AI가 요정 카드를 생성. 오프라인에서 다른 유저와 퓨전하여 희귀 요정을 만드는 수집형 감성 앱 |
| 타겟 플랫폼 | iOS (MVP), 추후 Android 확장 |
| 부가 플랫폼 | 갤러리 웹, 어드민 웹 |

---

## 2. 기술 스택 및 환경 설정

### 2.1 프론트엔드 (Flutter)

```yaml
# pubspec.yaml 핵심 의존성
dependencies:
  flutter:
    sdk: flutter
  # 상태관리
  flutter_riverpod: ^2.x
  # 라우팅
  go_router: ^13.x
  # 백엔드
  supabase_flutter: ^2.x
  # 카메라 & 이미지
  camera: ^0.10.x
  image_picker: ^1.x
  # QR코드 (퓨전용)
  qr_flutter: ^4.x
  mobile_scanner: ^5.x
  # 애니메이션
  lottie: ^3.x
  # 로컬 스토리지
  hive_flutter: ^1.x
  # 유틸
  intl: ^0.19.x
  uuid: ^4.x
  freezed_annotation: ^2.x
  json_annotation: ^4.x

dev_dependencies:
  build_runner: ^2.x
  freezed: ^2.x
  json_serializable: ^6.x
  flutter_gen_runner: ^5.x
```

### 2.2 백엔드 (Supabase 권장)

- **Database**: PostgreSQL (Supabase)
- **Auth**: Supabase Auth (Apple Sign-in 필수, Google 옵션)
- **Storage**: Supabase Storage (요정 이미지 저장)
- **Edge Functions**: Deno (마나 회복 스케줄러, AI 요정 생성 프록시)
- **Realtime**: Supabase Realtime (갤러리 하트 실시간 반영)

### 2.3 AI 엔진

- **사물 인식**: Google ML Kit (온디바이스, 무료) → 라벨 추출
- **요정 이미지 생성**: Replicate API 또는 OpenAI DALL-E 3 (서버사이드 Edge Function에서 호출)
- **요정 이름/속성 생성**: OpenAI GPT-4o-mini (프롬프트 기반, Edge Function)

### 2.4 멀티 플랫폼 진입점

```
flutter run -t lib/main_app.dart        # iOS 앱
flutter run -t lib/main_gallery.dart    # 갤러리 웹
flutter run -t lib/main_admin.dart      # 어드민 웹
```

---

## 3. 폴더 구조

```
edenhall/
├── lib/
│   ├── main_app.dart           # iOS 앱 진입점
│   ├── main_gallery.dart       # 갤러리 웹 진입점
│   ├── main_admin.dart         # 어드민 웹 진입점
│   │
│   ├── common/
│   │   ├── models/             # 공유 데이터 모델 (Freezed)
│   │   │   ├── user_model.dart
│   │   │   ├── fairy_model.dart
│   │   │   ├── card_model.dart
│   │   │   ├── fusion_model.dart
│   │   │   └── gallery_model.dart
│   │   ├── constants/
│   │   │   ├── mana_constants.dart   # 마나 기본값
│   │   │   ├── phase_constants.dart  # 위상 정의
│   │   │   └── seal_constants.dart   # 인장 아이콘 목록
│   │   ├── utils/
│   │   │   ├── serial_number_util.dart
│   │   │   └── phase_calculator.dart
│   │   └── theme/
│   │       └── app_theme.dart
│   │
│   ├── app/                    # iOS 앱 전용
│   │   ├── router/
│   │   │   └── app_router.dart
│   │   ├── features/
│   │   │   ├── auth/
│   │   │   │   ├── screens/
│   │   │   │   ├── providers/
│   │   │   │   └── repositories/
│   │   │   ├── home/           # 메인 화면 (마나 표시, 네비게이션)
│   │   │   ├── observation/    # 요정 관측 (카메라)
│   │   │   ├── pokedex/        # 도감
│   │   │   ├── fusion/         # 퓨전
│   │   │   └── profile/        # 프로필 / 인장 선택
│   │   └── widgets/
│   │       ├── fairy_card_widget.dart
│   │       ├── mana_bar_widget.dart
│   │       └── phase_badge_widget.dart
│   │
│   ├── gallery/                # 갤러리 웹 전용
│   │   ├── router/
│   │   ├── screens/
│   │   │   ├── gallery_home_screen.dart
│   │   │   └── fairy_detail_screen.dart
│   │   └── widgets/
│   │
│   └── admin/                  # 어드민 웹 전용
│       ├── router/
│       └── screens/
│           ├── balance_screen.dart
│           ├── content_screen.dart
│           └── analytics_screen.dart
│
├── supabase/
│   ├── migrations/             # DB 마이그레이션 SQL
│   └── functions/
│       ├── generate-fairy/     # AI 요정 생성 Edge Function
│       ├── mana-recovery/      # 마나 회복 스케줄러 (Cron)
│       └── heart-update/       # 갤러리 하트 처리
│
├── assets/
│   ├── seals/                  # 인장 아이콘 SVG (8~12종)
│   ├── phases/                 # 위상별 프레임 이미지
│   └── animations/             # Lottie 파일
│
└── test/
    ├── unit/
    ├── widget/
    └── integration/
```

---

## 4. 데이터 모델 (Entities)

### 4.1 UserModel

```dart
@freezed
class UserModel with _$UserModel {
  const factory UserModel({
    required String id,                 // Supabase Auth UUID
    required String nickname,           // 유니크 닉네임
    required String sealType,           // 인장 타입 (droplet, leaf, star, ...)
    required int sealNumber,            // 고유 번호 #No.
    required int level,                 // 레벨
    required int experience,            // 경험치
    required double currentMana,        // 현재 마나 (소수점 허용)
    required double maxMana,            // 최대 마나 (기본 10, 레벨 보너스 포함)
    required DateTime lastManaRecovery, // 마지막 마나 회복 시각
    required DateTime createdAt,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);
}
```

**인장(Seal) 타입 목록** (8~12종, `seal_constants.dart`에 정의):
`droplet` / `leaf` / `star` / `flame` / `moon` / `crystal` / `feather` / `petal` / `cloud` / `snowflake`

### 4.2 FairyModel

```dart
@freezed
class FairyModel with _$FairyModel {
  const factory FairyModel({
    required String id,
    required String ownerId,
    required String globalSerialNumber, // 시즌+순번 기반 (예: S01-00042)
    required int localDexNumber,        // 소유자 기준 도감 번호
    required String name,               // AI 생성 이름
    required String imageUrl,           // Supabase Storage URL
    required String phase,              // dawn / noon / dusk / moonlight
    required int starCount,             // ⭐ 개수 (세대)
    required List<String> parentIds,    // 부모 Fairy ID 목록 (퓨전 계보)
    required int heartCount,            // 누적 하트 수
    required String season,             // 생성 시즌 (예: "2026-spring")
    required List<String> tags,         // AI 추출 객체 태그 (예: ["coffee", "cup"])
    required bool isExhibiting,         // 갤러리 전시 중 여부
    required DateTime createdAt,
  }) = _FairyModel;

  factory FairyModel.fromJson(Map<String, dynamic> json) =>
      _$FairyModelFromJson(json);
}
```

### 4.3 FusionSessionModel

```dart
@freezed
class FusionSessionModel with _$FusionSessionModel {
  const factory FusionSessionModel({
    required String id,
    required String initiatorUserId,
    required String initiatorFairyId,
    required String? participantUserId,
    required String? participantFairyId,
    required String? resultFairyId,
    required String status,             // pending / completed / expired
    required String qrPayload,          // QR에 담길 암호화된 페이로드
    required DateTime expiresAt,        // QR 유효시간 (기본 5분)
    required DateTime createdAt,
  }) = _FusionSessionModel;

  factory FusionSessionModel.fromJson(Map<String, dynamic> json) =>
      _$FusionSessionModelFromJson(json);
}
```

### 4.4 GalleryExhibitModel

```dart
@freezed
class GalleryExhibitModel with _$GalleryExhibitModel {
  const factory GalleryExhibitModel({
    required String id,
    required String fairyId,
    required String ownerId,
    required String ownerNickname,
    required String ownerSealType,
    required int heartCount,
    required DateTime exhibitedAt,
  }) = _GalleryExhibitModel;

  factory GalleryExhibitModel.fromJson(Map<String, dynamic> json) =>
      _$GalleryExhibitModelFromJson(json);
}
```

### 4.5 BalanceConfigModel (어드민 제어)

```dart
@freezed
class BalanceConfigModel with _$BalanceConfigModel {
  const factory BalanceConfigModel({
    required double dailyManaRecovery,      // 기본값: 5.0
    required double maxMana,                // 기본값: 10.0
    required double observationManaCost,    // 기본값: 1.0
    required double fusionBaseManaCost,     // 기본값: 2.0
    required double exhibitManaCost,        // 기본값: 1.0
    required int fusionQrExpirySeconds,     // 기본값: 300
    required DateTime updatedAt,
  }) = _BalanceConfigModel;

  factory BalanceConfigModel.fromJson(Map<String, dynamic> json) =>
      _$BalanceConfigModelFromJson(json);
}
```

---

## 5. API / 백엔드 설계

### 5.1 DB 테이블 (PostgreSQL / Supabase)

```sql
-- 유저
CREATE TABLE users (
  id UUID PRIMARY KEY REFERENCES auth.users(id),
  nickname TEXT UNIQUE NOT NULL,
  seal_type TEXT NOT NULL DEFAULT 'star',
  seal_number SERIAL UNIQUE,
  level INT NOT NULL DEFAULT 1,
  experience INT NOT NULL DEFAULT 0,
  current_mana NUMERIC(5,2) NOT NULL DEFAULT 5.0,
  max_mana NUMERIC(5,2) NOT NULL DEFAULT 10.0,
  last_mana_recovery TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 요정
CREATE TABLE fairies (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id UUID NOT NULL REFERENCES users(id),
  global_serial_number TEXT UNIQUE NOT NULL,
  local_dex_number INT NOT NULL,
  name TEXT NOT NULL,
  image_url TEXT NOT NULL,
  phase TEXT NOT NULL,
  star_count INT NOT NULL DEFAULT 1,
  parent_ids TEXT[] DEFAULT '{}',
  heart_count INT NOT NULL DEFAULT 0,
  season TEXT NOT NULL,
  tags TEXT[] DEFAULT '{}',
  is_exhibiting BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 퓨전 세션
CREATE TABLE fusion_sessions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  initiator_user_id UUID NOT NULL REFERENCES users(id),
  initiator_fairy_id UUID NOT NULL REFERENCES fairies(id),
  participant_user_id UUID REFERENCES users(id),
  participant_fairy_id UUID REFERENCES fairies(id),
  result_fairy_id UUID REFERENCES fairies(id),
  status TEXT NOT NULL DEFAULT 'pending', -- pending / completed / expired
  qr_payload TEXT NOT NULL,
  expires_at TIMESTAMPTZ NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 갤러리 전시
CREATE TABLE gallery_exhibits (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  fairy_id UUID NOT NULL REFERENCES fairies(id),
  owner_id UUID NOT NULL REFERENCES users(id),
  heart_count INT NOT NULL DEFAULT 0,
  exhibited_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(owner_id) -- 1인 1 전시 제약
);

-- 밸런스 설정
CREATE TABLE balance_config (
  id INT PRIMARY KEY DEFAULT 1 CHECK (id = 1), -- 단일 row 보장
  daily_mana_recovery NUMERIC(5,2) NOT NULL DEFAULT 5.0,
  max_mana NUMERIC(5,2) NOT NULL DEFAULT 10.0,
  observation_mana_cost NUMERIC(5,2) NOT NULL DEFAULT 1.0,
  fusion_base_mana_cost NUMERIC(5,2) NOT NULL DEFAULT 2.0,
  exhibit_mana_cost NUMERIC(5,2) NOT NULL DEFAULT 1.0,
  fusion_qr_expiry_seconds INT NOT NULL DEFAULT 300,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
```

### 5.2 RLS (Row Level Security) 정책

```sql
-- fairies: 본인 소유 요정만 수정/삭제
ALTER TABLE fairies ENABLE ROW LEVEL SECURITY;
CREATE POLICY "owner_full_access" ON fairies
  USING (auth.uid() = owner_id);
CREATE POLICY "public_read" ON fairies
  FOR SELECT USING (TRUE);

-- gallery_exhibits: 공개 읽기, 본인 수정
ALTER TABLE gallery_exhibits ENABLE ROW LEVEL SECURITY;
CREATE POLICY "public_read" ON gallery_exhibits
  FOR SELECT USING (TRUE);
CREATE POLICY "owner_write" ON gallery_exhibits
  USING (auth.uid() = owner_id);
```

### 5.3 Edge Functions

#### `generate-fairy` (요정 생성)

```
POST /functions/v1/generate-fairy
Authorization: Bearer {supabase_anon_key}

Request Body:
{
  "imageBase64": "...",    // 촬영 이미지 (압축 후)
  "userId": "...",
  "season": "2026-spring",
  "phase": "dawn"          // 현재 위상 (클라이언트에서 계산 후 전송)
}

Response:
{
  "fairyName": "이슬빛 루나",
  "tags": ["coffee", "ceramic", "round"],
  "imageUrl": "https://storage.supabase.../fairy-abc.png",
  "globalSerialNumber": "S01-00042"
}
```

**내부 처리 순서:**
1. ML Kit 또는 Vision API로 객체 라벨 추출
2. 라벨 + 위상 + 시즌 정보를 GPT-4o-mini에 전달 → 이름/특성 생성
3. 이름/특성을 DALL-E 3 / Replicate에 전달 → 요정 이미지 생성
4. 이미지를 Supabase Storage에 저장
5. fairies 테이블에 레코드 생성
6. 응답 반환

#### `mana-recovery` (마나 회복 Cron)

```
스케줄: 매일 04:00 KST (UTC 19:00 전날)
처리: daily_mana_recovery 설정값만큼 모든 유저 마나 보충 (max_mana 초과 불가)

UPDATE users
SET current_mana = LEAST(current_mana + (SELECT daily_mana_recovery FROM balance_config), max_mana),
    last_mana_recovery = NOW()
WHERE current_mana < max_mana;
```

#### `heart-update` (하트 처리)

```
POST /functions/v1/heart-update
Body: { "exhibitId": "..." }

처리:
1. gallery_exhibits.heart_count + 1
2. fairies.heart_count + 1 (영구 기록)
3. 하트 임계값 도달 시 fairy에 effect_level 부여 (100, 500, 1000, 5000)
```

---

## 6. 핵심 기능 명세

### 6.1 요정 관측 (Observation)

| 항목 | 규칙 |
|---|---|
| 마나 소모 | 1 마나 |
| 카메라 진입 | 마나 >= 1 확인 후 진입 가능 |
| 촬영 → 생성 | 촬영 즉시 로딩 화면 표시, Edge Function 호출 |
| 실패 처리 | 생성 실패 시 마나 환불 (트랜잭션 보장) |
| 이미지 압축 | 촬영 후 1080px 이하로 리사이즈 후 전송 |
| 위상 계산 | 로컬 시간 기준 자동 계산 (아래 위상 테이블 참조) |

**위상(Phase) 시간 기준:**

| 위상 | 시간대 |
|---|---|
| 새벽 (dawn) | 04:00 ~ 08:59 |
| 정오 (noon) | 09:00 ~ 15:59 |
| 노을 (dusk) | 16:00 ~ 19:59 |
| 달빛 (moonlight) | 20:00 ~ 03:59 |

### 6.2 오프라인 퓨전 (Fusion)

| 항목 | 규칙 |
|---|---|
| 마나 소모 | 2 (기본) + 내 요정의 ⭐ 개수 |
| 예시 | ⭐ 3개 요정 → 5 마나 소모 |
| QR 유효 시간 | 5분 (300초, 어드민에서 조정 가능) |
| 소유권 | 기존 카드 유지, 새 카드 생성 |
| 별(⭐) 계산 | max(부모A 별, 부모B 별) + 1 |
| 퓨전 계보 | 결과 요정의 parent_ids = [A.id, B.id] |
| 오프라인 강제 | QR은 만료 시간이 있으며, 서버에서 세션 상태를 검증 |

**퓨전 마나 비용 계산 공식:**
```dart
double fusionCost(FairyModel myFairy, BalanceConfigModel config) {
  return config.fusionBaseManaCost + myFairy.starCount;
}
```

### 6.3 갤러리 전시

| 항목 | 규칙 |
|---|---|
| 마나 소모 | 1 마나 |
| 1인 1 전시 | DB UNIQUE 제약 (gallery_exhibits.owner_id) |
| 새 전시 | 기존 전시 레코드 삭제 후 새 레코드 삽입 (트랜잭션) |
| 기존 요정 보존 | fairies 테이블에서 삭제되지 않음, is_exhibiting 플래그만 변경 |

### 6.4 마나 표시 및 부족 처리

```dart
// 마나 부족 시 통일된 처리
void checkAndConsumeMana(double required) {
  if (currentMana < required) {
    // 마나 부족 바텀시트 표시
    // → 다음 충전까지 남은 시간 표시
    // → (미래) 유료 충전 유도 진입점
    throw InsufficientManaException(required: required, current: currentMana);
  }
}
```

---

## 7. 화면 설계 (Screen Flow)

### 앱 전체 라우팅

```
/splash
/onboarding          # 최초 1회: 닉네임 설정, 인장 선택
/home                # 메인 (마나바, 퀵 액션)
  /observation       # 카메라 + 요정 생성
    /result/:id      # 생성된 요정 카드 확인
  /pokedex           # 도감 그리드
    /fairy/:id       # 요정 상세 (앞면/뒷면 카드)
  /fusion
    /select          # 퓨전할 내 요정 선택
    /qr-generate     # QR 표시 (Initiator)
    /qr-scan         # QR 스캔 (Participant)
    /result/:id      # 퓨전 결과
  /gallery-register  # 갤러리 전시 요정 선택
  /profile           # 내 프로필, 레벨, 인장 변경
```

### 요정 카드 UI 규칙

**앞면 (Front)**
- 도감 번호 (로컬 기준, 좌상단)
- 요정 이름 (하단 중앙)
- 위상 아이콘 (우상단)
- 별(⭐) 개수 (하단 우측)
- 요정 이미지 (카드 중앙, 풀 블리드)

**뒷면 (Back)** — 카드 탭 시 플립 애니메이션
- 글로벌 시리얼 번호 (예: S01-00042)
- 시즌 정보
- 퓨전 계보 트리 (부모 카드 미리보기)
- 누적 하트(♥) 수
- 하트 이펙트 레벨 배지

### 마나바 (ManaBar) 위젯 규칙

```dart
// 항상 홈 화면 상단 고정
// 최대값 기준 채워진 비율로 표시
// 마나 회복까지 남은 시간 카운트다운 표시
// 마나 < 3 일 때: 경고 색상(amber)으로 전환
// 마나 == 0 일 때: 비어있음 애니메이션
```

---

## 8. 마나(Mana) 경제 시스템 구현 규칙

### 마나 관련 모든 DB 업데이트는 Supabase RPC(함수)로 처리

클라이언트에서 직접 마나를 차감하지 않는다. 반드시 서버사이드 검증을 통한다.

```sql
-- 마나 차감 RPC (원자적 처리)
CREATE OR REPLACE FUNCTION consume_mana(
  p_user_id UUID,
  p_amount NUMERIC
) RETURNS BOOLEAN AS $$
DECLARE
  v_current_mana NUMERIC;
BEGIN
  SELECT current_mana INTO v_current_mana
  FROM users WHERE id = p_user_id FOR UPDATE;

  IF v_current_mana < p_amount THEN
    RETURN FALSE;
  END IF;

  UPDATE users
  SET current_mana = current_mana - p_amount
  WHERE id = p_user_id;

  RETURN TRUE;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
```

### 마나 소모 순서 (클라이언트)

1. 화면 진입 전 마나 확인 (옵티미스틱 체크)
2. 액션 시 서버 RPC `consume_mana` 호출
3. 서버 응답 TRUE → 액션 진행
4. 서버 응답 FALSE → `InsufficientManaException` 처리

---

## 9. AI 요정 생성 파이프라인

```
[클라이언트 카메라 촬영]
        ↓
[이미지 리사이즈 (1080px, JPEG 0.8)]
        ↓
[Edge Function: generate-fairy 호출]
        ↓
[Step 1: ML Kit 객체 인식 → 상위 5개 라벨 추출]
        ↓
[Step 2: GPT-4o-mini 호출]
  System: "당신은 판타지 세계의 요정 도감 편찬자입니다."
  User: "객체: {tags}, 위상: {phase}, 시즌: {season}
         → 요정 이름(한국어 2~4글자), 성격, 서식지, 특기를 JSON으로 반환"
        ↓
[Step 3: DALL-E 3 / Replicate 호출]
  프롬프트: "A tiny magical fairy spirit inspired by {tags},
             {phase} atmosphere, fantasy illustration,
             Studio Ghibli style, soft watercolor, transparent background"
        ↓
[Step 4: 이미지 → Supabase Storage 저장]
        ↓
[Step 5: fairies 테이블 INSERT]
        ↓
[클라이언트: 요정 카드 결과 화면]
```

### 프롬프트 보안 주의사항
- 사용자 입력이 프롬프트에 직접 삽입되지 않도록 주의
- 클라이언트에서는 이미지만 전송, 모든 프롬프트 조합은 서버에서 처리
- AI 생성 콘텐츠 필터: moderation API 연동 권장

---

## 10. 오프라인 퓨전 프로토콜

### QR 페이로드 구조

```json
{
  "sessionId": "uuid",
  "initiatorUserId": "uuid",
  "initiatorFairyId": "uuid",
  "fairyStarCount": 3,
  "expiresAt": "2026-05-12T10:05:00Z",
  "signature": "hmac-sha256-hash"
}
```

- `signature`: 서버 SECRET KEY로 HMAC-SHA256 서명 (페이로드 위변조 방지)
- 클라이언트는 서명 검증 없이 sessionId만 사용, 검증은 서버에서

### 퓨전 플로우 (상세)

```
[A: 퓨전할 요정 선택]
        ↓
[A: consume_mana(2 + starCount) RPC 호출]
   → 성공 시 계속, 실패 시 마나 부족 안내
        ↓
[A: fusion_sessions INSERT → qr_payload 생성 → QR 표시]
        ↓
[B: QR 스캔 → sessionId 추출]
        ↓
[B: 퓨전에 사용할 자신의 요정 선택]
        ↓
[B: /functions/v1/complete-fusion 호출]
  → 세션 유효성 검증 (status=pending, expires_at 확인)
  → 시그니처 검증
  → 새 요정 생성 (generate-fairy 재활용 또는 별도 로직)
  → fairies INSERT (star_count = max(A.star, B.star) + 1)
  → fusion_sessions UPDATE (status=completed)
        ↓
[A, B: 결과 요정 카드 확인]
```

---

## 11. 갤러리 웹 (gallery.edenhall.com)

### 기술 선택
- Flutter Web (main_gallery.dart 진입점)
- Supabase Realtime으로 하트 실시간 반영
- SEO: Flutter Web은 SEO 취약 → Open Graph meta tag를 서버 렌더링으로 별도 제공 (Supabase Edge Function으로 동적 OG 이미지 생성 권장)

### 화면 구성

```
/                        # 전시 중인 요정 목록 (그리드)
/fairy/:globalSerial     # 요정 상세 + 하트 버튼
```

### 하트 처리 규칙
- 비로그인 웹 방문자도 하트 클릭 가능
- 중복 방지: localStorage + IP 기반 쿨다운 (24시간)
- 하트 이펙트 임계값: 100 / 500 / 1,000 / 5,000

### 하트 이펙트 레벨별 카드 변화

| 하트 수 | 이펙트 |
|---|---|
| 0 ~ 99 | 기본 카드 |
| 100 ~ 499 | 카드 테두리 shimmer 효과 |
| 500 ~ 999 | 배경 파티클 애니메이션 |
| 1,000 ~ 4,999 | 홀로그래픽 포일 효과 |
| 5,000+ | 풀 에픽 이펙트 (특수 애니메이션 + 배지) |

---

## 12. 어드민 패널

### 접근 제어
- Supabase Auth 역할(Role) 기반: `admin` 역할 유저만 접근
- Flutter Web (main_admin.dart) 별도 빌드, 별도 URL

### 기능 목록

#### 밸런스 조정 탭
```
- daily_mana_recovery 수정 (기본: 5.0)
- max_mana 수정 (기본: 10.0)
- observation_mana_cost 수정 (기본: 1.0)
- fusion_base_mana_cost 수정 (기본: 2.0)
- exhibit_mana_cost 수정 (기본: 1.0)
- fusion_qr_expiry_seconds 수정 (기본: 300)
→ "변경 사항 저장" 즉시 반영 (balance_config UPDATE)
```

#### 콘텐츠 관리 탭
```
- 현재 시즌 설정 (예: "2026-spring")
- 위상 수동 오버라이드 (테스트용)
- 갤러리 부적절 게시물 검색 / 강제 내리기
```

#### 데이터 분석 탭
```
- 일별 신규 유저 / 요정 생성 수 차트
- 퓨전 계보 시각화 (D3.js 또는 fl_chart)
- 인기 요정 디자인 TOP 10 (하트 수 기준)
- 시즌별 요정 생성 분포
```

---

## 13. 보안 및 규칙 (Rules)

### 코딩 규칙 (Cursor에 적용)

1. **마나 조작은 반드시 서버 RPC 경유** — 클라이언트에서 `current_mana`를 직접 UPDATE하는 코드 금지.

2. **요정 생성은 Edge Function 경유** — AI API 키는 클라이언트에 노출 금지. 모든 AI 호출은 `supabase/functions/generate-fairy/`에서만.

3. **퓨전 QR 시그니처 검증은 서버에서** — 클라이언트는 QR을 파싱만 하고, 유효성 검증(만료 시간, 시그니처)은 `complete-fusion` Edge Function에서 처리.

4. **Freezed 모델 사용 필수** — `common/models/`의 모든 모델은 Freezed + JsonSerializable로 생성. 직접 `Map<String, dynamic>` 파싱 금지.

5. **Riverpod Provider 분리 원칙**
   - `Repository` (Supabase 직접 호출)
   - `Provider/Notifier` (비즈니스 로직)
   - `Screen/Widget` (UI만)

6. **에러 처리 통일** — 모든 async 함수는 Result 패턴 또는 명시적 try-catch. 에러는 `common/errors/` 하위 커스텀 Exception 클래스로 정의.

7. **1인 1전시 강제** — `gallery_exhibits` 테이블의 `UNIQUE(owner_id)` 제약을 DB 레벨에서 항상 유지. 클라이언트 로직만으로 강제하지 않을 것.

8. **환경변수 관리** — Supabase URL, Anon Key는 `.env` 또는 Flutter `--dart-define`으로 주입. 소스코드에 하드코딩 절대 금지.

---

## 14. 단계별 로드맵 및 마일스톤

### 1단계: MVP (iOS 앱) — 예상 8주

| 주차 | 작업 |
|---|---|
| 1~2주 | 프로젝트 셋업, Supabase 연동, Auth (Apple Sign-in), 유저 온보딩 (닉네임 + 인장 선택) |
| 3~4주 | 마나 시스템, 마나바 UI, 마나 회복 Cron |
| 5~6주 | 요정 관측 (카메라 + AI 파이프라인 + 카드 생성) |
| 7주 | 도감 화면, 카드 앞/뒷면 UI |
| 8주 | QA, TestFlight 배포, 크래시 모니터링 설정 |

**MVP 완료 기준:**
- [ ] Apple Sign-in 로그인/로그아웃
- [ ] 닉네임 + 인장 선택
- [ ] 마나 충전/소모 (서버 검증)
- [ ] 카메라로 요정 생성 (AI 파이프라인)
- [ ] 도감 그리드 + 카드 상세

### 2단계: Social — 예상 6주

| 주차 | 작업 |
|---|---|
| 1~2주 | 오프라인 퓨전 QR 생성/스캔 + 서버 검증 |
| 3~4주 | 퓨전 결과 카드 (⭐ 시스템, 계보 UI) |
| 5주 | 갤러리 웹 (전시, 하트) |
| 6주 | QA, 갤러리 웹 배포 |

### 3단계: Growth — 예상 6주

| 주차 | 작업 |
|---|---|
| 1~2주 | 레벨 시스템 (경험치, 최대 마나 보너스) |
| 3주 | 하트 임계값 이펙트 (shimmer, 파티클, 홀로그래픽) |
| 4~5주 | 어드민 패널 (밸런스, 콘텐츠, 분석) |
| 6주 | 시즌 시스템 고도화, Android 빌드 검토 |

---

## 15. Cursor AI Agent 협업 가이드

Cursor에서 AI Agent (Composer / Chat)를 사용할 때 아래 규칙을 프롬프트에 포함하거나 `.cursorrules` 파일에 등록하세요.

### `.cursorrules` 권장 내용

```
# Edenhall 프로젝트 Cursor Rules

## 언어 및 프레임워크
- Flutter/Dart 사용. 최신 Dart null safety 적용.
- 상태관리: Riverpod (flutter_riverpod). Provider/Notifier 패턴.
- 라우팅: go_router.
- 모델: Freezed + JsonSerializable. 직접 Map 파싱 금지.

## 아키텍처 원칙
- Repository → Provider/Notifier → Widget 계층 엄수.
- 마나 관련 로직은 반드시 Supabase RPC 경유.
- AI 관련 API 호출은 supabase/functions/ Edge Function 경유.
- 공통 모델은 lib/common/models/ 에서만 정의.

## 코드 품질
- 모든 async 함수는 try-catch 또는 Result 패턴.
- 하드코딩 금지 (마나 비용, 위상 시간 등은 constants/ 파일 참조).
- 주석은 한국어 허용.
- 파일당 단일 책임 원칙.

## 금지 사항
- 클라이언트에서 직접 current_mana UPDATE 금지.
- AI API 키 클라이언트 노출 금지.
- gallery_exhibits.owner_id UNIQUE 제약 우회 로직 작성 금지.
```

### Agent에게 작업 요청 시 권장 패턴

```
# 새 기능 요청 예시
"이덴홀 마스터 플랜 기준으로,
 [observation 기능]의 [카메라 화면 UI]를 구현해줘.
 - lib/app/features/observation/screens/camera_screen.dart 생성
 - 마나 1 소모 (consume_mana RPC 호출)
 - 촬영 후 generate-fairy Edge Function 호출
 - 로딩 중 Lottie 애니메이션 표시"
```

---

*이 문서는 프로젝트 진행에 따라 지속 업데이트 됩니다.*  
*변경 시 상단 날짜 및 버전을 반드시 업데이트하세요.*
