# 📊 Invest Journal

**원칙 기반 투자를 위한 스마트 주식투자 노트 앱**

주식 투자에서 가장 중요한 것은 자신만의 원칙을 세우고 그 원칙을 지키는 것입니다. Invest Journal은 규율 있는 투자 습관 형성과 즐거운 투자 여정을 돕는 동반자입니다.

---

## ✨ 주요 기능

### 📜 투자 원칙 관리
- 투자 철학, 매수/매도 원칙, 리스크 관리 전략 수립
- 카테고리별 원칙 분류 및 관리
- 원칙 수정 및 업데이트 히스토리

### 📖 투자 일지
- 모든 매수/매도 거래 기록
- 감정 상태 추적 (😊 냉정함, 😄 흥분됨, 😰 불안함, 🤑 탐욕스러움)
- 원칙 준수 여부 체크
- 매매 이유 및 메모 작성

### 📈 분석 및 통계
- 원칙 준수율 분석 (파이 차트)
- 감정 상태별 거래 비율
- 투자 성과 추적

### 🎮 게이미피케이션
- 연속 원칙 준수 스트릭 카운터 🔥
- 레벨 시스템 (Lv.1 초보 투자자 → Lv.10 마스터 투자자)
- 성취감 있는 투자 습관 형성

### 💼 포트폴리오 관리
- 보유 종목 현황
- 실시간 평가 손익
- 수익률 추적

---

## 🎨 디자인

**프로페셔널 게이미피케이션 하이브리드 테마**
- 다크 네이비 블루 (#1a237e) - 신뢰감 있는 메인 컬러
- 골드 (#ffd700) - 성취감을 주는 액센트
- 민트 그린 (#00e676) - 부드러운 수익 표현
- 코랄 레드 (#ff5252) - 부드러운 손실 표현
- Material Design 3 기반

---

## 🛠️ 기술 스택

- **Flutter 3.35.4** - 크로스 플랫폼 UI 프레임워크
- **Dart 3.9.2** - 프로그래밍 언어
- **Hive 2.2.3** - 로컬 NoSQL 데이터베이스
- **fl_chart 0.69.0** - 차트 시각화
- **Provider 6.1.5** - 상태 관리
- **Material Design 3** - 디자인 시스템

---

## 🚀 시작하기

### 필수 요구사항
- Flutter 3.35.4 이상
- Dart 3.9.2 이상
- Android Studio / VS Code
- Android SDK (Android API 35)

### 설치 및 실행

```bash
# 저장소 클론
git clone https://github.com/YOUR_USERNAME/invest-journal.git
cd invest-journal

# 의존성 설치
flutter pub get

# 앱 실행
flutter run

# 웹 빌드
flutter build web --release

# Android APK 빌드
flutter build apk --release

# Android App Bundle 빌드 (Play Store용)
flutter build appbundle --release
```

---

## 📦 프로젝트 구조

```
lib/
├── main.dart                 # 앱 진입점
├── models/                   # 데이터 모델
│   ├── investment_principle.dart
│   ├── trade.dart
│   ├── holding.dart
│   └── user_stats.dart
├── screens/                  # 화면 UI
│   ├── home_screen.dart
│   ├── principles_screen.dart
│   ├── journal_screen.dart
│   └── analytics_screen.dart
├── services/                 # 비즈니스 로직
│   └── database_service.dart
└── theme/                    # 테마 설정
    └── app_theme.dart
```

---

## 🔐 보안 주의사항

**⚠️ 중요: 다음 파일들은 절대 Git에 커밋하지 마세요!**

- `android/release-key.jks` - 앱 서명 키
- `android/key.properties` - 서명 키 정보
- `google-services.json` - Firebase 설정 (사용 시)

이 파일들은 `.gitignore`에 등록되어 있습니다.

---

## 🏗️ 빌드 설정

### Android 릴리스 빌드

1. **서명 키 생성** (최초 1회):
```bash
cd android
keytool -genkey -v -keystore release-key.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias invest-journal
```

2. **key.properties 파일 생성** (`android/key.properties`):
```properties
storePassword=YOUR_KEYSTORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=invest-journal
storeFile=../release-key.jks
```

3. **APK 빌드**:
```bash
flutter build apk --release
```

빌드된 APK: `build/app/outputs/flutter-apk/app-release.apk`

---

## 📱 배포

### Google Play Store
1. `flutter build appbundle --release` 실행
2. Google Play Console에서 새 릴리스 생성
3. `build/app/outputs/bundle/release/app-release.aab` 업로드
4. 스토어 등록 정보 작성 및 검토 제출

### 직접 배포
1. `flutter build apk --release` 실행
2. APK 파일을 사용자에게 직접 전달
3. 설치 시 "알 수 없는 출처" 허용 필요

---

## 🎯 주요 사용 시나리오

### 1. 투자 원칙 세우기
- "원칙" 탭에서 나만의 투자 원칙 작성
- 매수 조건, 매도 조건, 리스크 관리 규칙 정의

### 2. 거래 기록하기
- "일지" 탭에서 매수/매도 기록
- 감정 상태 선택 및 원칙 준수 여부 체크
- 매매 이유 상세 작성

### 3. 성과 분석하기
- "분석" 탭에서 원칙 준수율 확인
- 감정 상태별 투자 성과 비교
- 개선 포인트 파악

### 4. 습관 형성하기
- 홈 화면에서 스트릭 유지
- 레벨 업을 통한 성취감
- 규율 있는 투자 습관 완성

---

## 🌟 특징

- ✅ **오프라인 작동** - 모든 데이터 로컬 저장
- ✅ **개인정보 보호** - 서버 전송 없음
- ✅ **빠른 성능** - Hive 기반 빠른 데이터 처리
- ✅ **직관적 UI** - Material Design 3
- ✅ **게이미피케이션** - 재미있는 투자 습관 형성

---

## 📄 라이선스

이 프로젝트는 MIT 라이선스를 따릅니다.

---

## 🤝 기여

버그 리포트, 기능 제안, Pull Request를 환영합니다!

---

## 📞 문의

프로젝트 관련 문의사항은 GitHub Issues를 이용해주세요.

---

**💡 투자의 원칙을 지키는 것이 성공 투자의 시작입니다!**
