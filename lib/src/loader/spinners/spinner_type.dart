/// All 109 built-in animated spinners.
///
/// ```dart
/// LoaderSource.spinner(SpinnerType.ringComet, color: Colors.orange)
/// SpinnerLoader(type: SpinnerType.dotsOrbit)
/// ```
///
/// Use `SpinnerGallery` to preview every one of them.
enum SpinnerType {
  // ── Dots ──────────────────────────────────────────────────────────────
  dotsBounce,
  dotsWave,
  dotsOrbit,
  dotsRingPulse,
  dotsTriangle,
  dotsSwap,
  dotsGrid,
  dotsSpiral,
  dotsSizedRing,
  dotsFade,
  dotsScale,
  dotsDiagonal,
  dotsStretch,
  dotsSlide,
  dotsArc,
  dotsTail,
  dotsCluster,
  dotPulse,
  dotsBlink,
  dotsGridFade,
  dotsPendulum,
  circlesRingFade,
  circlesTriad,
  gooeyPair,
  gooeyOrbit,

  // ── Rings and arcs ────────────────────────────────────────────────────
  ringArc,
  ringDual,
  ringTriple,
  ringSweep,
  ringRipple,
  ringBreath,
  ringDash,
  ringComet,
  ringHalo,
  arcThin,
  arcThick,
  ringTrack,
  ringOpen,
  ringHalf,
  ringFade,
  ringDot,
  arcsTwin,
  spiralArcs,
  ringsConcentric,
  target,
  ringGlow,
  ringOutline,
  barcodeRing,
  ringDashArc,
  ringWobble,

  // ── Bars ──────────────────────────────────────────────────────────────
  barsEqualizer,
  barsFade,
  barsWave,
  barsMiddle,
  barsProgress,
  barsStagger,
  barsGrow,
  barsThin,
  barsRects,
  barsAudio,
  barsJump,
  barsSlide,
  spokesThick,
  lineGrow,
  dashesBlink,

  // ── Shapes ────────────────────────────────────────────────────────────
  squareFlip,
  blocksShuffle,
  blocksWave,
  squareMorph,
  hexagonTrace,
  triangleTrace,
  infinityTrace,
  blocks2x2,
  blocksPair,
  blocksTriple,
  blocksStairs,
  blocksGridPulse,
  squareSpin,
  diamondSpin,
  pinwheel,
  squareTrace,
  squareBounce,
  plusSpin,

  // ── Gears ─────────────────────────────────────────────────────────────
  gearDouble,
  gearFineRing,
  gearFineHub,
  gearFineSpokes,
  gearFineTarget,
  gearFineMesh,
  gearBoldHole,
  gearBoldDot,
  gearBoldRing,
  gearBoldSolid,
  gearStar,
  gearOutline,
  gearOutlineHub,

  // ── Special ───────────────────────────────────────────────────────────
  heartBeat,
  heartsRow,
  wifiFade,
  wifiSolid,
  ecgPulse,
  ecgSoft,
  clockTick,
  clockSimple,
  atomOrbit,
  radar,

  // ── Fun ───────────────────────────────────────────────────────────────
  ballBounce,
  pacman,
  petals,
}

extension SpinnerTypeInfo on SpinnerType {
  /// Group name used by the gallery.
  String get family {
    final n = name;
    if (n.startsWith('dots') ||
        n.startsWith('circles') ||
        n.startsWith('gooey') ||
        n == 'dotPulse') {
      return 'Dots';
    }
    if (n.startsWith('ring') ||
        n.startsWith('arc') ||
        n.startsWith('spiral') ||
        n == 'target' ||
        n == 'barcodeRing') {
      return 'Rings';
    }
    if (n.startsWith('bars') ||
        n.startsWith('spokes') ||
        n.startsWith('line') ||
        n.startsWith('dashes')) {
      return 'Bars';
    }
    if (n.startsWith('gear')) return 'Gears';
    if (n.startsWith('square') ||
        n.startsWith('blocks') ||
        n.startsWith('hexagon') ||
        n.startsWith('triangle') ||
        n.startsWith('infinity') ||
        n.startsWith('diamond') ||
        n == 'pinwheel' ||
        n == 'plusSpin') {
      return 'Shapes';
    }
    if (n == 'ballBounce' || n == 'pacman' || n == 'petals') return 'Fun';
    return 'Special';
  }
}
