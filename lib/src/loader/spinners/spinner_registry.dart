import 'bar_painters.dart';
import 'dots_painters.dart';
import 'ring_painters.dart';
import 'shape_painters.dart';
import 'special_painters.dart';
import 'spinner_type.dart';
import 'spinner_utils.dart';

final Map<SpinnerType, SpinnerDraw> kSpinnerDraws = {
  SpinnerType.dotsBounce: dotsBounce,
  SpinnerType.dotsWave: dotsWave,
  SpinnerType.dotsOrbit: dotsOrbit,
  SpinnerType.dotsRingPulse: dotsRingPulse,
  SpinnerType.dotsTriangle: dotsTriangle,
  SpinnerType.dotsSwap: dotsSwap,
  SpinnerType.dotsGrid: dotsGrid,
  SpinnerType.dotsSpiral: dotsSpiral,
  SpinnerType.ringArc: ringArc,
  SpinnerType.ringDual: ringDual,
  SpinnerType.ringTriple: ringTriple,
  SpinnerType.ringSweep: ringSweep,
  SpinnerType.ringRipple: ringRipple,
  SpinnerType.ringBreath: ringBreath,
  SpinnerType.ringDash: ringDash,
  SpinnerType.ringComet: ringComet,
  SpinnerType.ringHalo: ringHalo,
  SpinnerType.barsEqualizer: barsEqualizer,
  SpinnerType.barsFade: barsFade,
  SpinnerType.barsWave: barsWave,
  SpinnerType.barsMiddle: barsMiddle,
  SpinnerType.barsProgress: barsProgress,
  SpinnerType.barsStagger: barsStagger,
  SpinnerType.squareFlip: squareFlip,
  SpinnerType.blocksShuffle: blocksShuffle,
  SpinnerType.blocksWave: blocksWave,
  SpinnerType.squareMorph: squareMorph,
  SpinnerType.hexagonTrace: hexagonTrace,
  SpinnerType.triangleTrace: triangleTrace,
  SpinnerType.infinityTrace: infinityTrace,
  SpinnerType.heartBeat: heartBeat,
  SpinnerType.wifiFade: wifiFade,
  SpinnerType.ecgPulse: ecgPulse,
  SpinnerType.gearDouble: gearDouble,
  SpinnerType.clockTick: clockTick,
  SpinnerType.atomOrbit: atomOrbit,
  SpinnerType.radar: radar,
  SpinnerType.ballBounce: ballBounce,
  SpinnerType.pacman: pacman,
  SpinnerType.petals: petals,
};

const Map<SpinnerType, int> _ms = {
  SpinnerType.dotsBounce: 1200,
  SpinnerType.dotsSpiral: 2400,
  SpinnerType.ringComet: 1600,
  SpinnerType.ringBreath: 2000,
  SpinnerType.ringRipple: 2000,
  SpinnerType.barsProgress: 1600,
  SpinnerType.squareFlip: 1800,
  SpinnerType.blocksShuffle: 1600,
  SpinnerType.hexagonTrace: 1800,
  SpinnerType.triangleTrace: 1800,
  SpinnerType.infinityTrace: 1800,
  SpinnerType.heartBeat: 1300,
  SpinnerType.ecgPulse: 1800,
  SpinnerType.gearDouble: 3200,
  SpinnerType.clockTick: 2400,
  SpinnerType.atomOrbit: 2400,
  SpinnerType.radar: 2000,
  SpinnerType.ballBounce: 1100,
  SpinnerType.pacman: 1600,
};

Duration spinnerDuration(SpinnerType t) =>
    Duration(milliseconds: _ms[t] ?? 1400);
