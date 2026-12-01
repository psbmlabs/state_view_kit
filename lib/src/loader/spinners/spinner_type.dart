/// The 40 built-in animated spinners.
///
/// ```dart
/// LoaderSource.spinner(SpinnerType.ringComet, color: Colors.orange)
/// SpinnerLoader(type: SpinnerType.dotsOrbit)
/// ```
enum SpinnerType {
  // Dots (8)
  dotsBounce,
  dotsWave,
  dotsOrbit,
  dotsRingPulse,
  dotsTriangle,
  dotsSwap,
  dotsGrid,
  dotsSpiral,

  // Rings (9)
  ringArc,
  ringDual,
  ringTriple,
  ringSweep,
  ringRipple,
  ringBreath,
  ringDash,
  ringComet,
  ringHalo,

  // Bars (6)
  barsEqualizer,
  barsFade,
  barsWave,
  barsMiddle,
  barsProgress,
  barsStagger,

  // Shapes (7)
  squareFlip,
  blocksShuffle,
  blocksWave,
  squareMorph,
  hexagonTrace,
  triangleTrace,
  infinityTrace,

  // Special (7)
  heartBeat,
  wifiFade,
  ecgPulse,
  gearDouble,
  clockTick,
  atomOrbit,
  radar,

  // Fun (3)
  ballBounce,
  pacman,
  petals,
}

extension SpinnerTypeInfo on SpinnerType {
  /// Group name used by the gallery.
  String get family {
    final n = name;
    if (n.startsWith('dots')) return 'Dots';
    if (n.startsWith('ring')) return 'Rings';
    if (n.startsWith('bars')) return 'Bars';
    if (n.startsWith('square') ||
        n.startsWith('blocks') ||
        n.startsWith('hexagon') ||
        n.startsWith('triangle') ||
        n.startsWith('infinity')) {
      return 'Shapes';
    }
    if (n == 'ballBounce' || n == 'pacman' || n == 'petals') return 'Fun';
    return 'Special';
  }
}
