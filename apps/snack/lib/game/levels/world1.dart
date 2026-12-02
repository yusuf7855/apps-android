import '../level.dart';

/// Grassy ground along the bottom (top edge at y = 600).
const _ground = BlockDef(180, 630, 420, 60);

const kMeadowLevels = <LevelDef>[
  // 1 — First snip: cut the vine, the apple drops straight in.
  LevelDef(
    snack: Snack.apple,
    start: V(180, 200),
    friend: V(180, 553),
    ropes: [RopeDef(V(180, 60), 140)],
    blocks: [_ground],
    stars: [V(180, 290), V(180, 370), V(180, 450)],
    solution: [Move(0.5, Act.cut, 0)],
    hint: Hint(Act.cut, 0),
  ),
  // 2 — Two vines: cut one, the strawberry swings over; cut the other.
  LevelDef(
    snack: Snack.strawberry,
    start: V(180, 175),
    friend: V(100, 553),
    ropes: [RopeDef(V(100, 70), 150), RopeDef(V(260, 70), 150)],
    blocks: [
      _ground,
      BlockDef(195, 592, 110, 24, angle: -0.18),
      BlockDef(5, 592, 110, 24, angle: 0.18),
    ],
    stars: [V(140, 214), V(50, 210), V(100, 400)],
    solution: [Move(0.6, Act.cut, 1), Move(2.2, Act.cut, 0)],
    hint: Hint(Act.cut, 1),
  ),
  // 3 — Swing: let go at the right moment, the hill does the rest.
  LevelDef(
    snack: Snack.banana,
    start: V(250, 130),
    friend: V(285, 553),
    ropes: [RopeDef(V(110, 90), 160)],
    blocks: [
      _ground,
      BlockDef(175, 585, 170, 24, angle: 0.22),
      BlockDef(372, 520, 24, 200, kind: BlockKind.rock),
    ],
    stars: [V(142, 285), V(198, 376), V(234, 462)],
    solution: [Move(2.0, Act.cut, 0)],
  ),
  // 4 — Over the wall.
  LevelDef(
    snack: Snack.cherries,
    start: V(40, 200),
    friend: V(295, 553),
    ropes: [RopeDef(V(130, 90), 150)],
    blocks: [
      _ground,
      BlockDef(185, 545, 26, 110, kind: BlockKind.rock),
      BlockDef(372, 520, 24, 200, kind: BlockKind.rock),
    ],
    stars: [V(218, 277), V(241, 371), V(257, 460)],
    solution: [Move(1.0, Act.cut, 0)],
  ),
  // 5 — Planks: tap the plank, the cookie drops.
  LevelDef(
    snack: Snack.cookie,
    start: V(180, 300),
    settle: true,
    friend: V(180, 553),
    blocks: [
      _ground,
      BlockDef(180, 330, 110, 16, kind: BlockKind.wood, removable: true),
    ],
    stars: [V(180, 390), V(180, 440), V(180, 490)],
    solution: [Move(0.6, Act.remove, 1)],
    hint: Hint(Act.remove, 1),
  ),
  // 6 — Plank and vine: take the plank away, swing, let go.
  LevelDef(
    snack: Snack.peach,
    start: V(80, 250),
    settle: true,
    friend: V(290, 553),
    ropes: [RopeDef(V(170, 130), 150)],
    blocks: [
      _ground,
      BlockDef(80, 280, 90, 16, kind: BlockKind.wood, removable: true),
      BlockDef(210, 590, 150, 24, angle: 0.2),
      BlockDef(372, 520, 24, 200, kind: BlockKind.rock),
    ],
    stars: [V(160, 280), V(241, 337), V(274, 439)],
    solution: [Move(0.5, Act.remove, 1), Move(1.3, Act.cut, 0)],
  ),
  // 7 — Down the slide.
  LevelDef(
    snack: Snack.grapes,
    start: V(70, 170),
    settle: true,
    friend: V(300, 553),
    blocks: [
      _ground,
      BlockDef(70, 200, 80, 16, kind: BlockKind.wood, removable: true),
      BlockDef(150, 470, 240, 18, angle: 0.35, kind: BlockKind.wood),
      BlockDef(362, 520, 24, 200, kind: BlockKind.rock),
    ],
    stars: [V(70, 282), V(100, 403), V(235, 470)],
    solution: [Move(0.5, Act.remove, 1)],
  ),
  // 8 — Marble run: two stoppers, one after the other.
  LevelDef(
    snack: Snack.tangerine,
    start: V(300, 120),
    settle: true,
    friend: V(85, 553),
    blocks: [
      _ground,
      BlockDef(220, 170, 220, 16, angle: -0.22, kind: BlockKind.wood),
      BlockDef(196, 132, 14, 56, kind: BlockKind.wood, removable: true),
      BlockDef(12, 360, 24, 480, kind: BlockKind.rock),
      BlockDef(150, 300, 270, 16, angle: 0.22, kind: BlockKind.wood),
      BlockDef(220, 270, 14, 56, kind: BlockKind.wood, removable: true),
      BlockDef(367, 380, 24, 260, kind: BlockKind.rock),
      BlockDef(225, 445, 230, 16, angle: -0.22, kind: BlockKind.wood),
    ],
    stars: [V(69, 196), V(270, 298), V(195, 423)],
    solution: [Move(0.5, Act.remove, 2), Move(2.5, Act.remove, 5)],
  ),
  // 9 — Mushroom: bounce over the wall.
  LevelDef(
    snack: Snack.pear,
    start: V(96, 184),
    friend: V(300, 553),
    ropes: [RopeDef(V(96, 80), 104)],
    mushrooms: [MushroomDef(90, 560)],
    blocks: [
      _ground,
      BlockDef(195, 510, 26, 180, kind: BlockKind.rock),
    ],
    stars: [V(96, 300), V(170, 245), V(258, 345)],
    solution: [Move(0.5, Act.cut, 0)],
  ),
  // 10 — Mushroom shoulder: a long hop over the wall.
  LevelDef(
    snack: Snack.kiwi,
    start: V(52, 250),
    friend: V(250, 553),
    ropes: [RopeDef(V(52, 120), 130)],
    mushrooms: [MushroomDef(40, 560)],
    blocks: [
      _ground,
      BlockDef(357, 400, 24, 440, kind: BlockKind.rock),
      BlockDef(160, 520, 26, 160, kind: BlockKind.rock),
    ],
    stars: [V(52, 436), V(153, 351), V(301, 323)],
    solution: [Move(0.5, Act.cut, 0)],
  ),
  // 11 — Two planks above the mushroom.
  LevelDef(
    snack: Snack.watermelon,
    start: V(69, 200),
    settle: true,
    friend: V(305, 345),
    blocks: [
      _ground,
      BlockDef(69, 230, 90, 16, kind: BlockKind.wood, removable: true),
      BlockDef(69, 400, 90, 16, kind: BlockKind.wood, removable: true),
      BlockDef(300, 415, 120, 20, kind: BlockKind.rock),
    ],
    mushrooms: [MushroomDef(60, 560)],
    stars: [V(69, 359), V(82, 465), V(163, 270)],
    solution: [Move(0.5, Act.remove, 1), Move(1.5, Act.remove, 2)],
  ),
  // 12 — Finale: snip, clear the way twice, bounce up to the friend.
  LevelDef(
    snack: Snack.cupcake,
    start: V(291, 190),
    friend: V(55, 345),
    ropes: [RopeDef(V(291, 70), 120)],
    mushrooms: [MushroomDef(300, 560)],
    blocks: [
      _ground,
      BlockDef(291, 330, 90, 16, kind: BlockKind.wood, removable: true),
      BlockDef(150, 230, 16, 170, kind: BlockKind.wood, removable: true),
      BlockDef(60, 415, 120, 20, kind: BlockKind.rock),
    ],
    stars: [V(291, 250), V(250, 395), V(150, 245)],
    solution: [
      Move(0.5, Act.cut, 0),
      Move(1.2, Act.remove, 1),
      Move(2.0, Act.remove, 2),
    ],
  ),
];
