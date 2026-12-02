import '../level.dart';

/// Fluffy cloud floor along the bottom (top edge at y = 600).
const _floor = BlockDef(180, 630, 420, 60);

const kCloudLevels = <LevelDef>[
  // 1 — Balloon: pop it, the donut drops.
  LevelDef(
    snack: Snack.donut,
    start: V(180, 380),
    friend: V(180, 553),
    balloons: [BalloonDef(length: 80)],
    blocks: [
      _floor,
      BlockDef(180, 200, 220, 22, kind: BlockKind.rock),
    ],
    stars: [V(180, 385), V(180, 440), V(180, 495)],
    solution: [Move(1.5, Act.pop, 0)],
    hint: Hint(Act.pop, 0),
  ),
  // 2 — Let it float over the cloud tower, pop it above the friend.
  LevelDef(
    snack: Snack.candy,
    start: V(60, 560),
    friend: V(300, 393),
    ropes: [RopeDef(V(60, 600), 50)],
    balloons: [BalloonDef(length: 75)],
    blocks: [
      _floor,
      BlockDef(180, 170, 420, 22, angle: -0.42, kind: BlockKind.rock),
      BlockDef(170, 480, 60, 240),
      BlockDef(300, 462, 120, 22),
    ],
    stars: [V(60, 435), V(82, 323), V(201, 284)],
    solution: [Move(0.5, Act.cut, 0), Move(5.0, Act.pop, 0)],
  ),
  // 3 — Pop, swing, snip.
  LevelDef(
    snack: Snack.lollipop,
    start: V(90, 250),
    friend: V(295, 553),
    ropes: [RopeDef(V(190, 300), 130)],
    balloons: [BalloonDef(length: 70)],
    blocks: [
      _floor,
      BlockDef(180, 150, 420, 22, angle: 0.3, kind: BlockKind.rock),
      BlockDef(372, 520, 24, 200, kind: BlockKind.rock),
    ],
    stars: [V(85, 343), V(173, 429), V(306, 411)],
    solution: [Move(1.0, Act.pop, 0), Move(2.0, Act.cut, 0)],
  ),
  // 4 — Lift the lid, float up the roof, pop.
  LevelDef(
    snack: Snack.cupcake,
    start: V(300, 560),
    friend: V(80, 300),
    balloons: [BalloonDef(length: 60)],
    blocks: [
      _floor,
      BlockDef(300, 440, 90, 16, kind: BlockKind.wood, removable: true),
      BlockDef(180, 130, 420, 22, angle: 0.4, kind: BlockKind.rock),
      BlockDef(80, 370, 130, 22),
      BlockDef(230, 400, 22, 200, kind: BlockKind.rock),
    ],
    stars: [V(300, 422), V(300, 274), V(169, 221)],
    solution: [Move(0.5, Act.remove, 1), Move(6.8, Act.pop, 0)],
  ),
  // 5 — See-saw: drop the stone, up goes the cookie.
  LevelDef(
    snack: Snack.cookie,
    start: V(242, 495),
    settle: true,
    friend: V(40, 553),
    ropes: [RopeDef(V(124, 180), 110, holds: 0)],
    stones: [StoneDef(124, 290, mass: 3.5)],
    seesaws: [SeesawDef(160, 500, offset: 30, tilt: 0.42, maxTilt: 0.42)],
    blocks: [_floor],
    stars: [V(241, 383), V(174, 252), V(102, 379)],
    solution: [Move(0.5, Act.cut, 0)],
    hint: Hint(Act.cut, 0),
  ),
  // 6 — The stone waits on a plank.
  LevelDef(
    snack: Snack.strawberry,
    start: V(118, 495),
    settle: true,
    friend: V(330, 285),
    stones: [StoneDef(236, 260, mass: 3.5)],
    seesaws: [SeesawDef(200, 500, offset: -30, tilt: -0.42, maxTilt: 0.42)],
    blocks: [
      _floor,
      BlockDef(236, 290, 70, 16, kind: BlockKind.wood, removable: true),
    ],
    stars: [V(116, 424), V(156, 330), V(214, 248)],
    solution: [Move(0.5, Act.remove, 1)],
  ),
  // 7 — A balloon holds the stone up.
  LevelDef(
    snack: Snack.banana,
    start: V(242, 495),
    settle: true,
    friend: V(35, 330),
    stones: [StoneDef(124, 300, mass: 3.5)],
    balloons: [BalloonDef(length: 80, holds: 0)],
    seesaws: [SeesawDef(160, 500, offset: 30, tilt: 0.42, maxTilt: 0.42)],
    blocks: [
      _floor,
      BlockDef(124, 150, 120, 22, kind: BlockKind.rock),
    ],
    stars: [V(246, 410), V(207, 295), V(121, 252)],
    solution: [Move(1.0, Act.pop, 0)],
  ),
  // 8 — Over the cloud tower.
  LevelDef(
    snack: Snack.grapes,
    start: V(118, 495),
    settle: true,
    friend: V(325, 553),
    ropes: [RopeDef(V(236, 150), 110, holds: 0)],
    stones: [StoneDef(236, 260, mass: 3.5)],
    seesaws: [SeesawDef(200, 500, offset: -30, tilt: -0.42, maxTilt: 0.42)],
    blocks: [
      _floor,
      BlockDef(372, 420, 24, 360, kind: BlockKind.rock),
      BlockDef(280, 520, 40, 160),
    ],
    stars: [V(137, 371), V(238, 233), V(334, 343)],
    solution: [Move(0.5, Act.cut, 0)],
  ),
  // 9 — The stone floats over; pop it at the right time.
  LevelDef(
    snack: Snack.pear,
    start: V(242, 495),
    settle: true,
    friend: V(45, 553),
    stones: [StoneDef(300, 330, mass: 3.5)],
    balloons: [BalloonDef(length: 70, holds: 0)],
    seesaws: [SeesawDef(160, 500, offset: 30, tilt: 0.42, maxTilt: 0.42)],
    blocks: [
      _floor,
      BlockDef(200, 150, 420, 22, angle: 0.3, kind: BlockKind.rock),
      BlockDef(-6, 450, 24, 300, kind: BlockKind.rock),
    ],
    stars: [V(240, 354), V(180, 176), V(87, 334)],
    solution: [Move(4.25, Act.pop, 0)],
  ),
  // 10 — Pop above the slide.
  LevelDef(
    snack: Snack.peach,
    start: V(300, 300),
    friend: V(60, 553),
    balloons: [BalloonDef(length: 70)],
    blocks: [
      _floor,
      BlockDef(180, 120, 420, 22, angle: 0.3, kind: BlockKind.rock),
      BlockDef(190, 440, 240, 16, angle: -0.3, kind: BlockKind.wood),
      BlockDef(150, 410, 16, 70, kind: BlockKind.wood, removable: true),
    ],
    stars: [V(172, 222), V(59, 228), V(46, 374)],
    solution: [Move(1.0, Act.remove, 3), Move(6.5, Act.pop, 0)],
  ),
  // 11 — Float, pop, bounce.
  LevelDef(
    snack: Snack.candy,
    start: V(300, 560),
    friend: V(70, 290),
    ropes: [RopeDef(V(300, 600), 50)],
    balloons: [BalloonDef(length: 70)],
    mushrooms: [MushroomDef(180, 560)],
    blocks: [
      _floor,
      BlockDef(180, 120, 420, 22, angle: 0.35, kind: BlockKind.rock),
      BlockDef(70, 360, 120, 22),
    ],
    stars: [V(300, 426), V(300, 280), V(183, 226)],
    solution: [Move(0.5, Act.cut, 0), Move(7.2, Act.pop, 0)],
  ),
  // 12 — Finale: pop the stone's balloon, clear the wall in time.
  LevelDef(
    snack: Snack.cupcake,
    start: V(242, 495),
    settle: true,
    friend: V(45, 553),
    stones: [StoneDef(124, 300, mass: 3.5)],
    balloons: [BalloonDef(length: 80, holds: 0)],
    seesaws: [SeesawDef(160, 500, offset: 30, tilt: 0.42, maxTilt: 0.42)],
    blocks: [
      _floor,
      BlockDef(124, 150, 120, 22, kind: BlockKind.rock),
      BlockDef(75, 440, 16, 140, kind: BlockKind.wood, removable: true),
    ],
    stars: [V(236, 376), V(160, 235), V(71, 363)],
    solution: [Move(1.0, Act.pop, 0), Move(1.6, Act.remove, 2)],
  ),
];
