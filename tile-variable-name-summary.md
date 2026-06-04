# Tile 변수명 정리

## `feature/ingame` 기준

**Tiles 관련 변수명 요약**

`initialTiles`

GatherUpActivity.swift, LobbyViewModel.swift, GameViewModel.swift

SharePlay 패킷에 담기는 초기 타일 배열. host가 만든 배열이나 다시하기 배열을 다른 기기로 보낼 때 사용.

`sharedTiles`

LobbyViewModel.swift, LobbyView.swift

로비에서 생성/수신한 타일 배열을 인트로로 넘기기 위해 들고 있는 값.

`predefinedTiles`

IntroView.swift, GameView.swift, GameViewModel.swift

이미 만들어진 타일 배열을 다음 화면으로 전달할 때 쓰는 이름. “새로 만들지 말고 이 배열로 시작해”에 가까움.

`generatedTiles`

IntroViewModel.swift, IntroView.swift

인트로에서 생성하거나 전달받은 타일 배열. 카운트다운 중 미리보기로 보여주고, 이후 `GameView`로 넘김.

`tiles`

GameViewModel.swift, GameView.swift

실제 인게임에서 렌더링되고 뒤집히는 현재 타일 배열. 점수 계산도 이 배열 기준.

`restartRequestedWithTiles`

GameViewModel.swift, GameView.swift

다시하기 메시지로 받은 새 타일 배열을 감지해 인트로로 되돌리는 트리거.

`flippedTileID`

GatherUpActivity.swift, GameViewModel.swift

방금 뒤집힌 타일 하나의 ID를 SharePlay로 공유하는 단발성 이벤트 값.

`visibleTileCount`

IntroViewModel.swift

인트로 카운트다운에서 몇 개의 타일을 보여줄지 제어하는 개수.

**[정리]**

`feature/ingame`에서는 같은 타일 배열이 흐름에 따라 `sharedTiles → predefinedTiles → generatedTiles → tiles`로 이름이 바뀌며 전달되고 있어. SharePlay 패킷에서는 `initialTiles`, 실제 인게임 상태는 `tiles`가 핵심 이름이야.

---

## 브랜치 `refactor/messenger` 기준

`initialTiles`

GatherUpState, SharePlayManager에서 사용.

SharePlay로 공유되는 “초기 타일 배열 원본”이라는 의미. host가 만든 배열을 패킷에 담아 보내고, manager가 받은 값을 보관함.

`gameTiles`

IntroViewModel, IntroView, GameView, GameViewModel.startGame에서 사용.

화면/게임 진입에 사용할 타일 배열. `initialTiles`를 수신한 뒤 실제 View 계층에서 넘겨 쓰는 이름.

`tiles`

GameViewModel의 실제 인게임 상태 배열.

게임 중 색이 뒤집히는 현재 타일 상태. 점수 계산도 이 배열 기준.

`flippedTileID`

GatherUpState, SharePlayManager, GameViewModel에서 사용.

방금 뒤집힌 타일 하나의 ID를 SharePlay로 공유하는 이벤트 값.

`restartRequestedWithTiles`

GameViewModel, GameView에서 사용.

다시하기 때 새로 생성된 타일 배열을 감지해서 인트로로 돌려보내는 트리거 상태.

`visibleTileCount`

IntroViewModel, IntroView에서 사용.

인트로 카운트다운 중 타일이 하나씩 보이도록 제어하는 개수.

`newTiles`, `sharedNewTiles`, `tile`

각 함수/클로저 안에서만 쓰는 지역 변수.

`newTiles`는 다시하기용 새 배열, `sharedNewTiles`는 상위 뷰로 전달받은 새 배열, `tile`은 `ForEach`에서 타일 하나를 가리키는 이름.

**feature/ingame 대비 정리**

원래 `feature/ingame`에서는 인트로 쪽 배열 이름이 주로 `generatedTiles`, 전달용 이름이 `predefinedTiles`였어. `GameViewModel`의 실제 인게임 배열은 그때도 `tiles`였고, 다시하기는 `restartRequestedWithTiles`를 썼어.

지금 `refactor/messenger`에서는 `generatedTiles`가 `gameTiles`로 정리됐고, `predefinedTiles`도 현재 흐름에서는 `gameTiles`로 바뀐 상태야. 대신 SharePlay 패킷/Manager 쪽 공유 원본은 `initialTiles`라는 이름으로 남겨서, “통신용 초기 배열”과 “화면에서 쓰는 배열”을 구분하고 있어.

---

*위 요약은 인간 검수자가 직접 확인한 내용입니다.*

## 추가 변경 사항

GameViewModel에서 다시하기 flow에서 새로 생성된 타일 배열을 restartRequestedWithTiles이라는 이름으로 사용 중. 가독성을 위해 restartTiles로 변경. 지역변수로 사용되는 sharedNewTiles도 새로 만들어진 타일이라는 의미에서 restartTiles로 변경. 타일 배열 생성하는 함수 makeInitialTiles에 사용되는 지역 변수명을 newTiles에서 initialTiles로 변경.
