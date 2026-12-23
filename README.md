# 사가 스칼렛 그레이스 야망 한글패치

SaGa SCARLET GRACE: AMBITIONS 비공식 한글패치입니다.

**대상:** Steam판 SaGa SCARLET GRACE: AMBITIONS (빌드 4780673)

대사·이벤트 64,815개와 메뉴·아이템·설명 12,565개 문구, 그림 속 글자 168장을 한국어로 바꾸고, 오프닝 영상에 한글 자막 28개를 넣습니다. 인물·지명·용어는 공식 한국어판 게임 화면에 나오는 표기를 기준으로 했고, 일부는 다르게 정했습니다.

## 받기

- [SaGa-SCARLET-GRACE-Korean-Patch-v1.00.zip](https://github.com/m4k2g1p9-coder/saga-scarlet-grace-korean-patch/releases/download/v1.00/SaGa-SCARLET-GRACE-Korean-Patch-v1.00.zip)

[Releases](https://github.com/m4k2g1p9-coder/saga-scarlet-grace-korean-patch/releases)에서도 받을 수 있습니다.

## 설치

1. 게임을 완전히 종료합니다.
2. ZIP을 새 폴더에 모두 풉니다. 안에 든 `patch` 폴더는 그대로 둡니다.
3. `설치.cmd`를 실행하면 "한글패치 설치" 창이 열리고, Steam 라이브러리에서 찾은 게임 폴더가 "게임 설치 폴더" 칸에 채워집니다. 찾지 못했거나 다른 곳에 설치했다면 **[찾아보기...]**로 폴더를 고르거나, 경로를 붙여 넣거나, 게임 폴더를 창 또는 `설치.cmd` 위에 끌어다 놓습니다. 폴더를 확인하고 **[설치]**를 누릅니다.
4. Steam 라이브러리에서 게임 우클릭 > 속성 > 언어를 일본어로 바꾸고, 다운로드가 끝난 뒤 설치하세요. 한국어는 일본어판 파일 자리에 들어갑니다.

게임 폴더가 있는 드라이브에 약 3GB의 여유 공간이 필요합니다. 오프닝 영상(약 500MB)을 다시 만들기 때문에 설치에 몇 분 걸릴 수 있습니다.

되돌리려면 `원상복구.cmd`를 실행해 창의 **[원상복구]**를 누릅니다. 설치 상태는 `상태확인.cmd`를 실행해 **[상태 확인]**을 눌러 볼 수 있습니다. Steam 업데이트 전에는 먼저 원상복구하세요. 게임 버전이 달라 설치가 멈추면 패치도 새 버전이 필요합니다.

## 알려진 제한

- 붉은 붓글씨와 영문 제목·제작사 로고, 영문 그림, 작곡가 서명, 영문 크레딧은 원본 그대로입니다.
- 창 제목은 시작할 때 원제가 잠시 보일 수 있습니다.
- 빈 저장 칸의 한글은 글자가 매우 작아 받침이 잘 보이지 않을 수 있습니다.
- 게임을 처음부터 끝까지 플레이하며 확인하지는 못했습니다. 글자가 깨지거나 잘린 화면이 있으면 Issues로 알려 주세요.

## 설치기 구조

ZIP에 게임 본체나 원본 파일은 들어 있지 않습니다. 바뀌는 부분만 담은 차분이라 정품 게임이 있어야 설치됩니다.

- `patch/`와 `files.json`: 바뀌는 파일마다 원본 대비 차분과 SHA-256 목록입니다. 일반 파일은 Windows 기본 차분(msdelta), 오프닝 영상은 원본과의 XOR 차분이라 내 PC의 원본이 있어야만 복원됩니다.
- `patch.ps1 -Mode Install`: 원본 SHA-256을 확인하고 임시 파일로 한글 파일을 만든 뒤, 해시가 맞을 때만 원본을 `_ko_patch_backup`에 보관하고 교체합니다. 버전이 다른 파일이 하나라도 있으면 아무것도 바꾸지 않습니다.
- `patch.ps1 -Mode Restore`: 백업을 되돌립니다.
- `patch.ps1 -Mode Check`: 상태만 보여 줍니다.

설치기는 Windows 기본 PowerShell 5.1만 사용합니다.

## 라이선스

한글 글꼴은 고운돋움(Gowun Dodum), Noto Sans KR, Noto Serif KR(SIL Open Font License 1.1)을 씁니다. 비공식 팬 번역이며, 원작의 모든 권리는 원 저작권자에게 있습니다.

오류는 [Issues](https://github.com/m4k2g1p9-coder/saga-scarlet-grace-korean-patch/issues)로 알려 주세요.
