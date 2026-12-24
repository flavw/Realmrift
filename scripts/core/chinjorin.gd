extends RefCounted

const ROUNDS := 3
const ITEM_PRICE := 5
enum Bet { ALL_IN, SINGLE, ITEM }
enum ResultSound { NONE, GOOD, BAD }

static func result_sound(dice: Array) -> ResultSound:
 if dice.count(1)==3:return ResultSound.BAD
 if dice.count(6)==3 or (4 in dice and 5 in dice and 6 in dice):return ResultSound.GOOD
 return ResultSound.NONE

static func score(dice: Array) -> int:
 var faces := dice.duplicate()
 faces.sort()
 var low: int=faces[0]
 var middle: int=faces[1]
 var high: int=faces[2]
 if low==high:
  if low==1:return -5
  if low==6:return 8
  return low
 if low==middle:return high
 if middle==high:return low
 if faces==[1,2,3]:return 3
 if faces==[4,5,6]:return 5
 return 0

static func roll(rng: RandomNumberGenerator) -> Array:
 return [rng.randi_range(1,6),rng.randi_range(1,6),rng.randi_range(1,6)]
