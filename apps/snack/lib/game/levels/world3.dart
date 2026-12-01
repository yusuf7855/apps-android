import '../level.dart';

/// Sandy beach along the bottom (top edge at y = 600).
const _sand = BlockDef(180, 630, 420, 60);

const kBeachLevels = <LevelDef>[
  // 1 — Puff cloud: tap it, the breeze rolls the melon to the friend.
  LevelDef(
    snack: Snack.watermelon,
    start: V(100, 578),
    settle: true,
    friend: V(295, 553),
    puffers: [PufferDef(40, 572, 1, 0)],
    blocks: [_sand],
    stars: [V(160, 578), V(210, 578), V(255, 578)],
    solution: [Move(0.5, Act.puff, 0)],
    hint: Hint(Act.puff, 0),
  ),
  // 2 — Puff to swing, snip to fly.
  LevelDef(
    snack: Snack.pineapple,
    start: V(110, 250),
    friend: V(295, 553),
    ropes: [RopeDef(V(110, 90), 160)],
    puffers: [PufferDef(40, 250, 1, 0)],
    blocks: [
      _sand,
      BlockDef(372, 520, 24, 200, kind: BlockKind.rock),
    ],
    stars: [V(208, 237), V(290, 317), V(339, 423)],
    solution: [Move(0.5, Act.puff, 0), Move(0.7, Act.cut, 0)],
  ),
  // 3 — Across the water.
  LevelDef(
    snack: Snack.cherries,
    start: V(70, 378),
    settle: true,
    friend: V(300, 403),
    puffers: [PufferDef(20, 372, 1, 0)],
    blocks: [
      BlockDef(60, 500, 140, 200, kind: BlockKind.rock),
      BlockDef(300, 525, 140, 150, kind: BlockKind.rock),
    ],
    stars: [V(118, 380), V(173, 388), V(221, 417)],
    solution: [Move(0.5, Act.puff, 0)],
  ),
  // 4 — Hop over the rock.
  LevelDef(
    snack: Snack.kiwi,
    start: V(60, 578),
    settle: true,
    friend: V(305, 553),
    puffers: [PufferDef(28, 596, 0.6, -0.8, power: 520)],
    blocks: [
      _sand,
      BlockDef(175, 570, 30, 60, kind: BlockKind.rock),
      BlockDef(372, 520, 24, 200, kind: BlockKind.rock),
    ],
    stars: [V(102, 536), V(164, 513), V(229, 536)],
    solution: [Move(0.5, Act.puff, 0)],
  ),
  // 5 — Puff it in mid-air.
  LevelDef(
    snack: Snack.peach,
    start: V(80, 290),
    friend: V(295, 553),
    ropes: [RopeDef(V(80, 190), 100)],
    puffers: [PufferDef(20, 420, 1, 0, range: 220)],
    blocks: [
      _sand,
      BlockDef(180, 545, 26, 110, kind: BlockKind.rock),
      BlockDef(372, 480, 24, 280, kind: BlockKind.rock),
    ],
    stars: [V(127, 371), V(192, 469), V(299, 489)],
    solution: [Move(0.5, Act.cut, 0), Move(0.75, Act.puff, 0)],
  ),
  // 6 — Bubble: pop it, the snack drops.
  LevelDef(
    snack: Snack.blueberries,
    start: V(180, 300),
    friend: V(180, 553),
    bubbles: [BubbleDef(180, 300)],
    blocks: [
      _sand,
      BlockDef(180, 160, 200, 22, kind: BlockKind.rock),
    ],
    stars: [V(180, 330), V(180, 410), V(180, 480)],
    solution: [Move(2.0, Act.burst, 0)],
    hint: Hint(Act.burst, 0),
  ),
  // 7 — Catch: drop into the bubble, float, pop above the friend.
  LevelDef(
    snack: Snack.strawberry,
    start: V(120, 230),
    settle: true,
    friend: V(250, 403),
    bubbles: [BubbleDef(120, 470)],
    blocks: [
      _sand,
      BlockDef(120, 260, 80, 16, kind: BlockKind.wood, removable: true),
      BlockDef(210, 140, 380, 22, angle: -0.45, kind: BlockKind.rock),
      BlockDef(260, 472, 120, 22, kind: BlockKind.rock),
    ],
    stars: [V(120, 398), V(120, 325), V(209, 188)],
    solution: [Move(0.5, Act.remove, 1), Move(6.0, Act.burst, 0)],
  ),
  // 8 — Breeze the bubble out from under the rock.
  LevelDef(
    snack: Snack.cheese,
    start: V(80, 560),
    friend: V(300, 403),
    bubbles: [BubbleDef(80, 560)],
    puffers: [PufferDef(20, 480, 1, 0)],
    blocks: [
      _sand,
      BlockDef(80, 420, 150, 22, kind: BlockKind.rock),
      BlockDef(230, 150, 300, 22, angle: -0.37, kind: BlockKind.rock),
      BlockDef(300, 472, 120, 22, kind: BlockKind.rock),
    ],
    stars: [V(209, 441), V(236, 285), V(280, 209)],
    solution: [Move(2.0, Act.puff, 0), Move(6.0, Act.burst, 0)],
  ),
  // 9 — Roll into the bubble.
  LevelDef(
    snack: Snack.tangerine,
    start: V(60, 278),
    settle: true,
    friend: V(200, 130),
    puffers: [PufferDef(15, 272, 1, 0)],
    bubbles: [BubbleDef(300, 405)],
    blocks: [
      _sand,
      BlockDef(70, 305, 140, 18, kind: BlockKind.rock),
      BlockDef(200, 199, 110, 22, kind: BlockKind.rock),
      BlockDef(260, 60, 300, 22, angle: 0.45, kind: BlockKind.rock),
    ],
    stars: [V(207, 296), V(335, 352), V(343, 174)],
    solution: [Move(0.5, Act.puff, 0), Move(6.8, Act.burst, 0)],
  ),
  // 10 — Breeze the balloon over.
  LevelDef(
    snack: Snack.lollipop,
    start: V(80, 320),
    friend: V(290, 553),
    balloons: [BalloonDef(length: 70)],
    puffers: [PufferDef(20, 200, 1, 0, range: 200)],
    blocks: [
      _sand,
      BlockDef(180, 130, 380, 22, kind: BlockKind.rock),
      BlockDef(190, 520, 26, 160, kind: BlockKind.rock),
    ],
    stars: [V(179, 222), V(223, 295), V(221, 418)],
    solution: [Move(1.5, Act.puff, 0), Move(2.6, Act.pop, 0)],
  ),
  // 11 — Launch into the bubble.
  LevelDef(
    snack: Snack.cupcake,
    start: V(242, 495),
    settle: true,
    friend: V(80, 160),
    ropes: [RopeDef(V(124, 180), 110, holds: 0)],
    stones: [StoneDef(124, 290, mass: 3.5)],
    seesaws: [SeesawDef(160, 500, offset: 30, tilt: 0.42, maxTilt: 0.42)],
    bubbles: [BubbleDef(168, 255)],
    blocks: [
      _sand,
      BlockDef(80, 229, 120, 22, kind: BlockKind.rock),
      BlockDef(180, 60, 420, 22, angle: 0.3, kind: BlockKind.rock),
    ],
    stars: [V(244, 396), V(193, 266), V(177, 126)],
    solution: [Move(0.5, Act.cut, 0), Move(5.5, Act.burst, 0)],
  ),
  // 12 — Finale: snip, puff it into the bubble, float, pop.
  LevelDef(
    snack: Snack.donut,
    start: V(280, 260),
    friend: V(60, 553),
    ropes: [RopeDef(V(280, 195), 65)],
    puffers: [PufferDef(350, 430, -1, 0, range: 200)],
    bubbles: [BubbleDef(212, 455)],
    blocks: [
      _sand,
      BlockDef(180, 140, 420, 22, angle: 0.27, kind: BlockKind.rock),
      BlockDef(160, 560, 26, 120, kind: BlockKind.rock),
    ],
    stars: [V(212, 439), V(179, 221), V(94, 291)],
    solution: [
      Move(0.5, Act.cut, 0),
      Move(0.9, Act.puff, 0),
      Move(6.5, Act.burst, 0),
    ],
  ),
];
