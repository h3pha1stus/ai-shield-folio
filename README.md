# AI Shield-Folio · GitHub 배포용 프로토타입

한국어 반응형 모의투자 웹 앱입니다. 한국 주식, 미국 주식, Upbit 원화마켓을 탐색하고, 프로필 범위에 맞춘 가상 운용자금으로 매수·매도, 포트폴리오 평가, 거래 기록, 학습 퀴즈와 투자 일지를 사용할 수 있습니다.

## 먼저 알아둘 점

- 페이지는 실제 증권사나 코인 거래소로 주문을 보내지 않습니다.
- 10만 원 보호 한도는 첫 투자 한 번에 연결되는 **교육용 모의 손실보전 계산**입니다. 실제 계약, 회사의 법적 보전 의무, 현금 지급을 만들지 않습니다.
- 시세 API는 기본적으로 꺼져 있습니다. 별도 API 설정 없이도 예시 가격으로 모의투자, 포트폴리오, 거래 기록, 학습 기능을 사용할 수 있습니다. 화면에는 예시 가격과 환율임을 표시합니다.
- 실제 시세를 공개 사이트에 표시하기 전에는 공급자의 이용 약관, 외부 표시 권한, 거래소 라이선스, API 호출 제한을 확인해야 합니다. 공급자를 정한 뒤 서버 설정에서 시장별로 활성화할 수 있습니다.
- API가 연결되기 전 화면의 예시 가격과 1달러당 1,400원 환율은 실제 시세가 아닙니다. 예시 가격으로도 매매 연습을 할 수 있지만, 화면에 예시 가격으로 구분합니다.
- 게스트 연습 데이터는 사용하는 브라우저에 저장됩니다. Supabase 이메일 계정으로 로그인하면 사용자별 상태를 저장해 다른 기기에서도 이어갈 수 있습니다. `config.js`에는 이 프로젝트의 Supabase Project URL과 브라우저용 publishable key가 설정되어 있습니다.

## GitHub Pages에 올리기

1. 이 폴더의 파일을 새 GitHub 저장소의 루트에 업로드합니다.
2. 저장소의 Settings → Pages에서 배포 브랜치와 루트 폴더를 지정합니다.
3. Supabase SQL Editor에서 `supabase/schema.sql`을 한 번 실행해 사용자별 저장 테이블과 접근 정책을 만듭니다.
4. Supabase Auth의 URL Configuration에서 Site URL과 허용 Redirect URL에 실제 GitHub Pages 주소를 등록합니다.
5. 회원가입 후 이메일 인증을 완료하고 로그인합니다. 비밀 키나 service-role key는 절대 `config.js`나 GitHub에 넣지 않습니다.

프로필 범위를 선택하고 시작하면 추가 시작 화면에 막히지 않고 대시보드로 이동합니다. 대시보드의 첫 투자 안내에서 보호 종목을 확인할 수 있습니다.

정적 HTML은 빌드 도구 없이 배포할 수 있습니다. 시세 API는 비활성화된 상태로 유지되며, Supabase 로그인과 사용자별 저장은 위 데이터베이스 및 Auth 설정을 마친 뒤 사용할 수 있습니다.

## Supabase 연결

이메일 로그인과 계정 동기화에는 Edge Function 배포가 필요하지 않습니다. Supabase CLI를 사용하는 경우 저장소 루트에서 다음 명령으로 데이터베이스 스키마를 배포할 수 있습니다.

    supabase login
    supabase link --project-ref YOUR_PROJECT_REF
    supabase db push

실시간 시세 API를 나중에 연결할 때만 `market-data` Edge Function을 배포하고 해당 공급자의 secrets를 설정합니다.

시세 API는 현재 비활성화 상태입니다. Supabase 연결 후에도 API를 켜기 전까지 화면은 예시 가격으로 동작합니다. 나중에 공급자를 정하면 먼저 시장별 공급자와 시세 표시 권한을 확인한 다음, `supabase/.env.example`의 설정을 Supabase Secrets에 등록합니다. 비밀 파일은 Git에 올리지 않습니다.

기본 설정은 다음과 같습니다.

    MARKET_DATA_ENABLED=false
    KR_QUOTE_PROVIDER=none
    US_QUOTE_PROVIDER=none
    CRYPTO_QUOTE_PROVIDER=none
    FX_PROVIDER=none
    US_SEARCH_PROVIDER=none

시세 API를 나중에 연결할 때 `MARKET_DATA_ENABLED=true`로 켜고, 해당 공급자만 시장별 변수에 설정합니다. 현재 코드에는 한국·미국 주식용 KIS 어댑터, Upbit 원화 코인 시세 어댑터, Twelve Data 환율 및 미국 종목 검색 어댑터가 준비되어 있습니다. 새 미국 주식 공급자는 선택 후 별도 어댑터로 추가합니다.

| 데이터 | 설정 변수 | 기본값 | 현재 준비된 공급자 |
| --- | --- | --- | --- |
| 한국 주식 | `KR_QUOTE_PROVIDER` | `none` | `KIS` |
| 미국 주식 | `US_QUOTE_PROVIDER` | `none` | `KIS` 또는 나중에 선택할 공급자 어댑터 |
| 코인 | `CRYPTO_QUOTE_PROVIDER` | `none` | `UPBIT` |
| USD/KRW 환율 | `FX_PROVIDER` | `none` | `TWELVEDATA` |
| 미국 종목 검색 | `US_SEARCH_PROVIDER` | `none` | `TWELVEDATA` |

예를 들어 API 연결을 시작할 때 원하는 마켓만 켤 수 있습니다. 이때 `config.js`의 `marketDataEnabled`도 `true`로 바꿔야 브라우저가 시세 함수를 호출합니다. 공개 화면에 실제 시세를 표시할 권한과 공급자 설정을 확인한 뒤 실행하세요.

    supabase secrets set MARKET_DATA_ENABLED=true CRYPTO_QUOTE_PROVIDER=UPBIT

    supabase secrets set OPENAI_API_KEY=YOUR_OPENAI_KEY OPENAI_MODEL=gpt-6.2-sol

선택적으로 APP_ALLOWED_ORIGIN을 실제 사이트 주소로 설정해 Edge Function의 CORS 출처를 제한할 수 있습니다. 공개 배포 전에는 시세 프록시에 캐시와 요청량 제한을 추가하세요.

config.js 설정 예시:

    window.APP_CONFIG = {
      supabaseUrl: "https://YOUR_PROJECT_REF.supabase.co",
      supabaseAnonKey: "YOUR_SUPABASE_PUBLISHABLE_OR_ANON_KEY",
      marketFunctionUrl: "",
      marketDataEnabled: false,
      demoQuotes: true
    };

실제 시세를 연결한 뒤에는 `marketDataEnabled`를 true로 바꾸고, 실제 공급자 시세가 없는 종목에는 예시 가격이 섞이지 않도록 `demoQuotes`를 false로 바꾸세요. `marketFunctionUrl`을 비워두면 Supabase 프로젝트 주소에서 `/functions/v1/market-data`를 자동으로 사용합니다. 브라우저 설정에는 공개 가능한 Supabase publishable/anon key만 둡니다. 공급자 키, OpenAI 키와 Supabase service-role key는 서버 secrets에만 저장합니다.

## 이메일 계정 연결

가입과 로그인은 Supabase Auth의 이메일·비밀번호 방식입니다. 회원가입 이메일 확인이 켜져 있다면 인증 메일을 확인한 다음 로그인하세요. GitHub Pages의 정확한 사이트 주소를 Supabase URL Configuration의 Site URL과 Redirect URL 허용 목록에 등록해야 이메일 인증 후 돌아올 수 있습니다. [Supabase Redirect URLs 안내](https://supabase.com/docs/guides/auth/redirect-urls)

## 관리자 계정

1. Supabase Auth에서 관리자 계정을 생성합니다.
2. Supabase Dashboard의 사용자 편집 화면에서 해당 사용자의 app_metadata에 {"role":"admin"}을 설정합니다.
3. 그 계정으로 사이트에 로그인하고 관리자 모드를 엽니다.

SQL은 일반 사용자가 자기 user_states 행만 읽고 쓸 수 있게 제한합니다. 관리자 RPC는 프로필 범위, 거래 횟수, 모의 보호 정산 누계만 반환합니다. 이메일이나 계좌정보는 관리자 목록에 노출하지 않습니다. 로컬 게스트 관리자 화면의 수정 내용은 해당 브라우저에만 적용됩니다.

## 현재 기능

- 한국·미국 주식 및 Upbit KRW 코인 시세 조회, 검색·시장별 탐색
- 프로필 범위별 모의 시작자금, 가상 금액 매수·매도, 수수료, 평가손익
- 첫 거래에 한 번 연결하는 관리자 지정 주식 보호와 최대 한도 자동 모의 정산
- AI 연결 시 프로필 범위와 포트폴리오 요약 기반 학습 피드백; 연결 전 규칙 기반 피드백
- 학습 카드, 개념 퀴즈, 투자 일지, JSON 내보내기
- Supabase Auth, 사용자별 저장, 관리자 보호종목·보호한도 편집, 관리자 집계 화면
- 휴대전화 화면용 반응형 레이아웃과 상단의 자동·모바일·태블릿·데스크톱 폭 미리보기
- 이메일 회원가입·로그인과 계정별 진행상태 자동 저장 (Supabase 설정 후 활성화)

시장 데이터 공급자의 사용 약관, 시세 표시 권한, 호출량 제한을 확인한 뒤 공개 사이트에 연결하세요. 환율·시세는 모의 평가용이며 체결 가격을 보장하지 않습니다. 실제 금융상품 제공이나 손실 보전 기능은 구현되어 있지 않습니다.
