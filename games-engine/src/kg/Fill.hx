package kg;
/** lists of zeros, for the fields of a class (the JVM compiler makes a mistake with loops there) */
class Fill { public static function nil(n:Int):Array<Float> { var o:Array<Float> = []; for (i in 0...n) o.push(0.0); return o; } public static function no(n:Int):Array<Bool> { var o:Array<Bool> = []; for (i in 0...n) o.push(false); return o; } public static function nul(n:Int):Array<Int> { var o:Array<Int> = []; for (i in 0...n) o.push(0); return o; } }
